local _, A = ...
if A.traceLoad then A.traceLoad("module.begin", "Core.lua") end
local prefix = "TARTARO01"
local queue, queued = {}, {}
local queueHead, queueSize = 1, 0
local replayQueue, replayCursor
local pendingLocation, retryLocationAt
local lastLocationPacket
local locationHeartbeat = 8
local syncInterval, presenceLifetime = 60, 150
local sessionSeen = {}
A.members, A.ranks, A.positions = {}, {}, {}
A.calls = {}
local memberAliases = {}

local readable; readable = A.traceCallback("Core.lua:16:readable", function(value)
    return not issecretvalue or not issecretvalue(value)
end)

local key; key = A.traceCallback("Core.lua:20:key", function(name)
    if not readable(name) or type(name) ~= "string" then return end
    return name:lower():gsub("%s+", "-")
end)
A.key = key

local regionalName; regionalName = A.traceCallback("Core.lua:26:regionalName", function(id)
    return id:match("^([^-]+%-[^-]+)")
end)

A.member = A.traceCallback("Core.lua:30:A.member", function(name)
    local id = key(name)
    if not id then return end
    if A.members[id] then return A.members[id] end
    for candidate, member in pairs(A.members) do
        if id == candidate .. "-" .. A.realm or candidate == id .. "-" .. A.realm then
            return member
        end
    end
    return memberAliases[regionalName(id)] or nil
end)

A.canManagePermissions = A.traceCallback("Core.lua:42:A.canManagePermissions", function(member)
    return A.db ~= nil and member ~= nil and
        (member.rank == 0 or member.rank == 1 or member.rank == 8 and member.rankName == "Dev")
end)

A.eventOwner = A.traceCallback("Core.lua:47:A.eventOwner", function(event)
    local id = type(event) == "table" and event.id or event
    return type(id) == "string" and id:match("^(.+):%d+$") or nil
end)

A.canEditEvent = A.traceCallback("Core.lua:52:A.canEditEvent", function(member, event)
    return A.db ~= nil and member ~= nil and
        (member.rank == 0 or member.rank == 1 or A.eventOwner(event) == member.id) or false
end)

A.can = A.traceCallback("Core.lua:57:A.can", function(member, permission)
    if not member or not A.db then return false end
    if member.rank == 0 then return true end
    local grant = A.db.grants[member.rank]
    if permission == "group" then
        return not grant or grant.name ~= member.rankName or grant.group ~= false
    end
    if not grant then return permission ~= "call" and member.rank == 1 end
    return grant and grant.name == member.rankName and grant[permission] or false
end)

local rosterMember; rosterMember = A.traceCallback("Core.rosterMember", function(old,id,name,rank,rankName,online,class,level)
    if old and old.id == id and old.name == name and old.rank == rank and old.rankName == rankName
        and old.online == online and old.class == class and old.level == level then return old end
    return {id=id,name=name,rank=rank,rankName=rankName,online=online,class=class,level=level}
end)

local roster; roster = A.traceCallback("Core.lua:74:roster", function()
    local guild, rankName, rank, realm = GetGuildInfo("player")
    local pending = not readable(guild) or not readable(rank) or not readable(rankName) or not readable(realm)
        or IsInGuild() and not guild
    A.guildStatus = pending and "pending" or guild == "Tartaro" and "allowed" or "denied"
    if pending or guild ~= "Tartaro" then
        A.guild, A.db, A.me = nil, nil, nil
        A.members, A.ranks, memberAliases = {}, {}, {}
        return
    end
    local me, playerRealm = UnitFullName("player")
    if not readable(me) or not readable(playerRealm) or not me then
        A.guildStatus = "pending"
        A.guild, A.db, A.me = nil, nil, nil
        A.members, A.ranks, memberAliases = {}, {}, {}
        return
    end
    A.realm = key(realm or playerRealm or GetNormalizedRealmName()) or ""
    local fullName = playerRealm and playerRealm ~= "" and me .. "-" .. playerRealm or me
    A.self = key(fullName)
    local previousMembers = A.guild == (guild .. "-" .. A.realm) and A.members or {}
    A.guild = guild and (guild .. "-" .. A.realm)
    A.db = nil
    A.me = nil
    A.ranks, A.members = {}, {}
    memberAliases = {}
    if not guild then return end
    TartaroDB.guilds[A.guild] = TartaroDB.guilds[A.guild] or {
        notices = {}, events = {}, signups = {}, grants = {},
    }
    A.db = TartaroDB.guilds[A.guild]
    A.db.addonSeen = A.db.addonSeen or {}
    A.db.deletedEvents = A.db.deletedEvents or {}
    A.db.eventReminders = A.db.eventReminders or {}
    A.db.professions = A.db.professions or {}
    A.db.honor = A.db.honor or {}
    A.db.honorWeekly = A.db.honorWeekly or {}
    A.db.roles = A.db.roles or {}
    for index = 1, GetNumGuildMembers() do
        local name, title, order, level, _, _, _, _, online, _, class = GetGuildRosterInfo(index)
        local id = key(name)
        if id and readable(title) and readable(order) and type(order) == "number" then
            if not readable(online) then online = nil end
            if not readable(class) then class = nil end
            if not readable(level) or type(level) ~= "number" or level <= 0 then level = nil end
            A.members[id] = rosterMember(previousMembers[id],id,name,order,title,online,class,level)
            A.ranks[order] = title
            local alias = regionalName(id)
            if alias then
                if memberAliases[alias] == nil then
                    memberAliases[alias] = A.members[id]
                else
                    memberAliases[alias] = false
                end
            end
        end
    end
    local current = A.member(fullName)
    if current then A.self = current.id end
    local ownLevel = UnitLevel("player")
    if not readable(ownLevel) or type(ownLevel) ~= "number" or ownLevel <= 0 then ownLevel = current and current.level end
    A.me = rosterMember(previousMembers[A.self] or current,A.self,current and current.name or fullName,
        current and current.rank or rank,current and current.rankName or rankName,true,current and current.class,ownLevel)
    if current or type(rank) == "number" then A.members[A.self] = A.me end
    local ownAlias = regionalName(A.self)
    if current and ownAlias and memberAliases[ownAlias] == current then memberAliases[ownAlias] = A.me end
    A.db.addonSeen[A.self] = GetServerTime()
    local rankCount = GuildControlGetNumRanks and GuildControlGetNumRanks()
    if readable(rankCount) and type(rankCount) == "number" and GuildControlGetRankName then
        for index = 1, rankCount do
            local title = GuildControlGetRankName(index)
            if readable(title) and title then A.ranks[index - 1] = title end
        end
    end
end)

local clean; clean = A.traceCallback("Core.lua:150:clean", function(value)
    return tostring(value or ""):gsub("[%c|]", " "):match("^%s*(.-)%s*$")
end)
A.clean = clean

local maxPacketBytes=250
local packetFits; packetFits = A.traceCallback("Core.lua:156:packetFits", function(packet) return #packet <= maxPacketBytes end)

local enqueue; enqueue = A.traceCallback("Core.enqueue", function(packet)
    if not packetFits(packet) or not A.guild then return false end
    if packet == "X" or packet:sub(1, 2) == "P\t" then
        if packet == lastLocationPacket and A.locationSent and GetTime() - A.locationSent < locationHeartbeat then
            pendingLocation = nil
            return true
        end
        pendingLocation = packet
        return true
    end
    if queueSize >= 160 then return false end
    if not queued[packet] then
        queue[(queueHead + queueSize - 1) % 160 + 1] = packet
        queueSize = queueSize + 1
        queued[packet] = true
    end
    return true
end)

A.send = A.traceCallback("Core.send", function(...)
    return enqueue(table.concat({...}, "\t"))
end)

A.clearPendingPosition = A.traceCallback("Core.lua:181:A.clearPendingPosition", function()
    pendingLocation = nil
end)

A.sendProfessionPart = A.traceCallback("Core.lua:185:A.sendProfessionPart", function(...)
    return queueSize < 8 and A.send(...)
end)

local pumpReplay; pumpReplay = A.traceCallback("Core.lua:189:pumpReplay", function()
    if not replayQueue or queueSize >= 8 then return end
    while replayQueue[replayCursor] do
        local packet = replayQueue[replayCursor]
        -- Oversized records from older versions cannot be sent over this channel.
        local serialized = table.concat(packet, "\t")
        if packetFits(serialized) then
            if enqueue(serialized) then
                replayQueue[replayCursor] = nil
                replayCursor = replayCursor + 1
            end
            return
        end
        replayQueue[replayCursor] = nil
        replayCursor = replayCursor + 1
    end
    replayQueue, replayCursor = nil, nil
end)

local flush; flush = A.traceCallback("Core.lua:208:flush", function()
    if not A.guild then return end
    pumpReplay()
    local now = GetTime()
    local location = pendingLocation and (not retryLocationAt or now >= retryLocationAt)
    local packet = location and pendingLocation or queue[queueHead]
    if not packet then return end
    if C_ChatInfo.InChatMessagingLockdown and C_ChatInfo.InChatMessagingLockdown() then
        A.debugLog("transport.blocked","Core.flush","chat.lockdown",packet)
        return
    end
    local enum = Enum and Enum.SendAddonMessageResult
    local send; send = A.traceCallback("Core.lua:220:send", function()
        return select(-1, C_ChatInfo.SendAddonMessage(prefix, packet, "GUILD"))
    end)
    local ok, result = A.debugPcall("Core.lua:223:pcall", send)
    A.debugLog("transport.result","Core.flush",packet,ok,result)
    if not ok or (result ~= true and result ~= (enum and enum.Success or 0)) then
        if location then retryLocationAt = now + 2 end
        return
    end
    if location then
        pendingLocation, retryLocationAt = nil, nil
        if packet == "X" then
            lastLocationPacket, A.locationSent = nil, nil
        else
            lastLocationPacket, A.locationSent = packet, now
        end
    else
        queue[queueHead] = nil
        queueHead, queueSize = queueHead % 160 + 1, queueSize - 1
        if queueSize == 0 then queueHead = 1 end
        queued[packet] = nil
    end
end)

local eventPacket; eventPacket = A.traceCallback("Core.lua:244:eventPacket", function(event, isNew)
    local flag = isNew and "NEW" or ""
    if event.caps then flag = flag .. ":" .. table.concat(event.caps, ":") end
    local packet = {"E", event.id, event.rev, event.when, event.kind, event.title, event.detail}
    if flag ~= "" then packet[8] = flag end
    return packet
end)

local ownId; ownId = A.traceCallback("Core.lua:252:ownId", function(id, author)
    return id and id:sub(1, #author + 1) == author .. ":"
end)

local validEventTime; validEventTime = A.traceCallback("Core.lua:256:validEventTime", function(value)
    return type(value) == "number" and value > 0 and value % 1 == 0
        and value < GetServerTime() + 370 * 86400
end)

local validRevision; validRevision = A.traceCallback("Core.lua:261:validRevision", function(value)
    return type(value) == "number" and value > 0 and value % 1 == 0
        and math.floor(value / 100) <= GetServerTime() + 60
end)

local nextRevision; nextRevision = A.traceCallback("Core.lua:266:nextRevision", function()
    local previous = A.db.clock
    return math.max(validRevision(previous) and previous + 1 or 0, GetServerTime() * 100)
end)

local revision; revision = A.traceCallback("Core.lua:271:revision", function()
    A.db.clock = nextRevision()
    return A.db.clock
end)

local newId; newId = A.traceCallback("Core.lua:276:newId", function(rev)
    return A.self .. ":" .. rev
end)

local publicationPacket; publicationPacket = A.traceCallback("Core.lua:280:publicationPacket", function(rev, text, daily, when)
    if daily then return {"D", rev, text} end
    return {"N", newId(rev), when, text}
end)

A.editorMessageFits = A.traceCallback("Core.lua:285:A.editorMessageFits", function(mode, id, when, kind, title, detail, caps)
    if not A.db or not A.self then return false end
    local rev = nextRevision()
    local packet
    if mode == "event" then
        packet = eventPacket({id = id or newId(rev), rev = rev, when = when or GetServerTime(),
            kind = kind or "BG", title = clean(title), detail = clean(detail), caps = caps}, id == nil)
    else
        packet = publicationPacket(rev, clean(detail), mode == "daily", GetServerTime())
    end
    return packetFits(table.concat(packet, "\t"))
end)

local historyDays = 30 * 86400
local addonActions = {Q = true, H = true, V = true, P = true, X = true, CL = true, R = true, N = true, D = true, E = true, S = true, K = true,
    F = true, FQ = true, FM = true, FR = true, HP = true, CTA = true,
    CTX = true, CTJ = true, GR = true, OR = true, OF = true, OC = true, AQ = true,
    GJ = true, GA = true, DQ = true, DN = true, DC = true, RP = true, OX = true}

A.hasUsedAddon = A.traceCallback("Core.lua:304:A.hasUsedAddon", function(member)
    return A.db and A.db.addonSeen[member.id] ~= nil
end)

A.addonPresence = A.traceCallback("Core.addonPresence", function(member, confirmedAt)
    if not A.db or not member then return "undetected" end
    local lastSeen = A.db.addonSeen[member.id]
    if member.online == true then
        local seen = confirmedAt or sessionSeen[member.id]
        local elapsed = seen and GetTime() - seen
        if member.id == A.self or elapsed and elapsed >= 0 and elapsed < presenceLifetime then
            return "active", lastSeen
        end
        if lastSeen ~= nil then return "unconfirmed", lastSeen end
    end
    return lastSeen ~= nil and "historical" or "undetected", lastSeen
end)

function A.canEditCallLimit(member)
    return A.db and member and (member.rank == 0 or member.rank == 1)
end

function A.callLimit(member)
    local limits = A.db and A.db.callLimits
    local entry = limits and member and limits[member.rank]
    return entry and entry.name == member.rankName and entry.limit or 0
end

local function validLimit(limit)
    return type(limit) == "number" and limit >= 0 and limit <= 999 and limit % 1 == 0
end

local function limitPacket(order, entry)
    return {"CL", entry.rev, order, entry.name, entry.limit, entry.editor}
end

function A.setCallLimit(order, limit)
    if not A.canEditCallLimit(A.me) or not validLimit(limit) then return end
    local name = A.ranks[order]
    if not name or not A.can({rank=order, rankName=name}, "call") then return end
    local entry = {rev=revision(), editor=A.self, name=name, limit=limit}
    if not A.send(unpack(limitPacket(order, entry))) then return end
    A.db.callLimits = A.db.callLimits or {}
    A.db.callLimits[order] = entry
    A.invalidate("permissions")
    return true
end

local grantPacket; grantPacket = A.traceCallback("Core.lua:322:grantPacket", function(order, grant)
    return {"R", grant.rev, order, grant.notice and 1 or 0, grant.event and 1 or 0, grant.name,
        grant.call and 1 or 0, grant.editor or "", grant.group ~= false and 1 or 0}
end)

local replay; replay = A.traceCallback("Core.lua:327:replay", function()
    if not A.db or replayQueue then return end
    A.broadcastPosition()
    A.shareRole(true)
    A.shareVersion()
    A.shareHonor()
    A.replayActivities()
    local packets = {}
    if A.canEditCallLimit(A.me) then
        for order, entry in pairs(A.db.callLimits or {}) do
            if validRevision(entry.rev) then packets[#packets + 1] = limitPacket(order, entry) end
        end
    end
    if A.canManagePermissions(A.me) then
        for order, grant in pairs(A.db.grants) do
            if validRevision(grant.rev) then packets[#packets + 1] = grantPacket(order, grant) end
        end
    end
    do
        for id, deletion in pairs(A.db.deletedEvents) do
            if deletion.author == A.self and validRevision(deletion.rev) then
                packets[#packets + 1] = {"K", id, deletion.rev, deletion.when}
            end
        end
        for _, event in pairs(A.db.events) do
            if not event.shared and event.editor == A.self and validRevision(event.rev) then packets[#packets + 1] = eventPacket(event) end
        end
    end
    for id in pairs(A.db.events) do
        local signup = A.db.signups[id] and A.db.signups[id][A.self]
        if signup and not signup.shared and validRevision(signup.rev) then
            packets[#packets + 1] = {"S", id, signup.rev, signup.joined and 1 or 0, signup.role or ""}
        end
    end
    if A.can(A.me, "notice") then
        local daily = A.db.daily
        if daily and daily.author == A.self and validRevision(daily.rev) then packets[#packets + 1] = {"D", daily.rev, daily.text} end
        for id, notice in pairs(A.db.notices) do
            if notice.author == A.self then packets[#packets + 1] = {"N", id, notice.when, notice.text} end
        end
    end
    if A.addSharedReplay then A.addSharedReplay(packets, eventPacket) end
    if #packets > 0 then replayQueue, replayCursor = packets, 1 end
end)

local trim; trim = A.traceCallback("Core.lua:367:trim", function()
    if not A.db then return end
    local cutoff = GetServerTime() - historyDays
    for id, item in pairs(A.db.notices) do
        if item.when < cutoff then A.db.notices[id] = nil end
    end
    for id, item in pairs(A.db.events) do
        if item.when < cutoff then A.db.events[id], A.db.signups[id], A.db.eventReminders[id] = nil, nil, nil end
    end
    for id, deletion in pairs(A.db.deletedEvents) do
        if math.max(deletion.when, math.floor(deletion.rev / 100)) < cutoff then A.db.deletedEvents[id] = nil end
    end
end)

local newer; newer = A.traceCallback("Core.lua:381:newer", function(old, rev, author, ownerField)
    return not old or not validRevision(old.rev) or rev > old.rev or (rev == old.rev and author > old[ownerField])
end)

local observeRevision; observeRevision = A.traceCallback("Core.lua:385:observeRevision", function(rev)
    local previous = A.db.clock
    A.db.clock = math.max(validRevision(previous) and previous or 0, rev)
end)

local recordDeletion; recordDeletion = A.traceCallback("Core.lua:390:recordDeletion", function(id, rev, when, author)
    A.db.deletedEvents[id] = {rev = rev, when = when, author = author}
    A.db.events[id], A.db.signups[id], A.db.eventReminders[id] = nil, nil, nil
    A.invalidateEventNotices()
    observeRevision(rev)
end)

local receive; receive = A.traceCallback("Core.lua:397:receive", function(message, sender)
    if not A.db or not readable(message) then return end
    local member = A.member(sender)
    if not member or member.id == A.self then return end
    local action, a, b, c, d, e, f, g, h = strsplit("\t", message)
    A.debugLog("transport.receive","Core.receive",sender,action,#message)
    local author = member.id
    if not addonActions[action] then return end
    local previousPresence = A.addonPresence(member)
    A.db.addonSeen[author] = GetServerTime()
    sessionSeen[author] = GetTime()
    local presence = A.addonPresence(member)
    if previousPresence ~= presence then
        A.debugLog("presence.changed", "Core.receive", author, previousPresence, presence)
        if A.refreshMembers then A.refreshMembers() end
    end
    local rev = tonumber(a)
    local validRev = validRevision(rev)
    if action == "Q" then
        if not A.replayAfter or GetTime() >= A.replayAfter then
            A.replayAfter = GetTime() + 10
            local guild = A.guild
            C_Timer.After(math.random(1, 4), A.traceCallback("Core.lua:419:callback", function()
                if A.guild == guild then replay() end
            end))
        end
        return
    elseif action == "RP" then
        if A.receiveSharedPart then A.receiveSharedPart(member, a, b, c, d) end
        return
    elseif action == "FQ" then
        A.shareProfessions()
        return
    elseif action == "F" then
        A.receiveProfessions(author, tonumber(a), tonumber(b), tonumber(c), d)
        return
    elseif action == "FM" then
        A.shareRecipeMaterials(tonumber(a))
        return
    elseif action == "FR" then
        A.receiveRecipeMaterials(author, tonumber(a), b)
        return
    elseif action == "HP" then
        A.receiveHonor(author, tonumber(a), tonumber(b), tonumber(c))
        return
    elseif action == "H" then
        A.receiveRole(author, a, b)
        return
    elseif action == "V" then
        A.receiveVersion(a, author, b, c)
        return
    elseif action == "P" then
        A.receivePosition(member, tonumber(a), tonumber(b), tonumber(c))
        return
    elseif action == "X" then
        A.positions[author] = nil
        A.invalidateMap()
        return
    elseif action == "CL" then
        local order, limit = tonumber(b), tonumber(d)
        if not A.canEditCallLimit(member) or not validRev or not validLimit(limit)
            or not order or order < 0 or order >= 10 or order % 1 ~= 0
            or not c or c == "" or not e or e == "" then return end
        local limits = A.db.callLimits or {}
        if newer(limits[order], rev, e, "editor") then
            limits[order] = {rev=rev, editor=e, name=c, limit=limit}
            A.db.callLimits = limits
            observeRevision(rev)
            A.invalidate("permissions")
        end
        return
    elseif action == "R" and A.canManagePermissions(member) and validRev then
        local order = tonumber(b)
        if not order or order < 1 or order % 1 ~= 0 or not e then return end
        local grant = A.db.grants[order]
        local editor = g and g ~= "" and g or author
        local previousRev = grant and validRevision(grant.rev) and grant.rev or 0
        local group
        if h == "0" or h == "1" then group = h == "1" end
        if previousRev > rev or previousRev == rev and (grant.editor or "") >= editor then
            if previousRev == rev and grant.name == e and grant.group == nil and group ~= nil then
                grant.group = group
                A.invalidate("permissions")
            end
            return
        end
        if group == nil and grant and grant.name == e then group = grant.group end
        A.db.grants[order] = { name = e, notice = c == "1", event = d == "1", call = f == "1",
            group = group, rev = rev, editor = editor }
        observeRevision(rev)
    elseif action == "CTA" and A.can(member, "call") then
        A.receiveCall(member, tonumber(a), tonumber(b), tonumber(c), tonumber(d))
        return
    elseif action == "AQ" then
        A.syncOrders()
        return
    elseif action == "DQ" then
        A.syncDonations()
        return
    elseif action == "DN" or action == "DC" then
        A.receiveDonation(member, a, b, c, d, action == "DC")
        return
    elseif action == "OR" or action == "OF" or action == "OC" or action == "OX" then
        A.receiveOrder(action, member, a, b, c, d, e, f, g, h)
        return
    elseif action == "CTX" or action == "CTJ" or action == "GR" then
        A.receiveActivity(action, member, a, b, c, d, e, f, g)
        return
    elseif action == "GJ" or action == "GA" then
        A.receiveGroupAttendance(action, member, a, b, c, d, e)
        return
    elseif action == "N" and A.can(member, "notice") then
        local when = tonumber(b)
        local now = GetServerTime()
        if not ownId(a, author) or not when or when % 1 ~= 0 or when < now - historyDays or when > now + 60
            or not c or c == "" or A.db.notices[a] then return end
        A.db.notices[a] = { author = author, name = member.name, when = when, text = clean(c) }
    elseif action == "D" and validRev and b and A.can(member, "notice") then
        if not newer(A.db.daily, rev, author, "author") then return end
        A.db.daily = { author = author, rev = rev, text = clean(b) }
        observeRevision(rev)
    elseif action == "E" and a and A.canEditEvent(member, a) then
        local eventRev, when = tonumber(b), tonumber(c)
        local old = A.db.events[a]
        local deletion = A.db.deletedEvents[a]
        if not old and member.rank ~= 0 and member.rank ~= 1 and not A.can(member, "event") then return end
        if not validRevision(eventRev) or not validEventTime(when)
            or when < GetServerTime() - historyDays or not A.kinds[d] or not e or e == "" or f == nil
            or deletion and validRevision(deletion.rev) or old and not old.shared and not newer(old, eventRev, author, "editor") then return end
        A.db.deletedEvents[a] = nil
        local flag, tanks, healers, damage = (g or ""):match("^(%u*):(%d+):(%d+):(%d+)$")
        local caps = flag and A.eventCaps(tanks, healers, damage)
        A.db.events[a] = { id = a, rev = eventRev, when = when, kind = d, title = clean(e), detail = clean(f), editor = author, caps = caps }
        observeRevision(eventRev)
        local now = GetServerTime()
        if not old and when > now then
            local isNew = (flag or g) == "NEW" and ownId(a, author) and math.abs(now - math.floor(eventRev / 100)) <= 120
            A.notifyEvent(a, isNew)
        end
    elseif action == "K" and a and A.canEditEvent(member, a) then
        local deleteRev, when = tonumber(b), tonumber(c)
        local deletedAt = deleteRev and math.floor(deleteRev / 100)
        if not validRevision(deleteRev) or not validEventTime(when)
            or math.max(when, deletedAt) < GetServerTime() - historyDays
            or not newer(A.db.deletedEvents[a], deleteRev, author, "author") then return end
        recordDeletion(a, deleteRev, when, author)
    elseif action == "S" and a and (c == "1" or c == "0") then
        local deletion = A.db.deletedEvents[a]
        if deletion and validRevision(deletion.rev) then return end
        local signupRev = tonumber(b)
        local signups = A.db.signups[a] or {}
        local previous = signups[author]
        if not validRevision(signupRev) or previous and not previous.shared and validRevision(previous.rev) and previous.rev >= signupRev then return end
        A.db.signups[a] = signups
        signups[author] = { rev = signupRev, joined = c == "1", name = member.name, role = A.eventRoles[d] and d or nil }
    else
        return
    end
    if action == "R" then A.invalidate("permissions")
    elseif action == "D" then A.invalidate("daily")
    elseif action == "N" then A.invalidate("notices")
    else A.invalidate("events") end
end)

A.kinds = { BG = "Campos de batalla", RAID = "Raid", PVP = "PvP mundial", OTHER = "Otro" }

A.saveEvent = A.traceCallback("Core.lua:550:A.saveEvent", function(id, when, kind, title, detail, caps)
    if not (id and A.canEditEvent(A.me, id) or not id and A.can(A.me, "event")) then
        return nil, "Solo el creador, el líder y los sublíderes pueden editar este evento."
    end
    if id and not A.db.events[id] then return nil, "El evento ya no está disponible." end
    if not validEventTime(when) or when <= GetServerTime() then return nil, "Ingresá una fecha y hora futuras." end
    title, detail = clean(title), clean(detail)
    if title == "" then return nil, "Ingresá un título." end
    local rev = revision()
    local isNew = id == nil
    id = id or newId(rev)
    local event = { id = id, rev = rev, when = when, kind = kind, title = title, detail = detail, editor = A.self, caps = caps }
    if not A.send(unpack(eventPacket(event, isNew))) then return nil, "Acortá el texto o volvé a intentar en unos segundos." end
    A.db.events[id] = event
    A.invalidateEventNotices()
    return id
end)

A.deleteEvent = A.traceCallback("Core.lua:568:A.deleteEvent", function(id)
    if not A.canEditEvent(A.me, id) then return nil, "No tenés permiso para eliminar este evento." end
    local event = A.db.events[id]
    if not event then return nil, "El evento ya no está disponible." end
    local rev = revision()
    if not A.send("K", id, rev, event.when) then return nil, "Volvé a intentar en unos segundos." end
    recordDeletion(id, rev, event.when, A.self)
    return true
end)

A.publish = A.traceCallback("Core.lua:578:A.publish", function(text, daily)
    if not A.can(A.me, "notice") then return nil, "Tu rango no puede publicar avisos." end
    text = clean(text)
    if text == "" and not daily then return nil, "Escribí un aviso." end
    local rev = revision()
    local when = GetServerTime()
    if not A.send(unpack(publicationPacket(rev, text, daily, when))) then
        return nil, "Acortá el texto o volvé a intentar en unos segundos."
    end
    if daily then
        A.db.daily = { author = A.self, rev = rev, text = text }
    else
        local id = newId(rev)
        A.db.notices[id] = { author = A.self, name = A.me.name, when = when, text = text }
    end
    return true
end)

A.signup = A.traceCallback("Core.lua:596:A.signup", function(id, role)
    if not A.db or not A.db.events[id] or A.db.events[id].when <= GetServerTime() then return end
    local signups = A.db.signups[id] or {}
    local old = signups[A.self]
    local joined = role ~= nil or not (old and old.joined)
    local caps = A.db.events[id].caps
    if role and not A.eventRoles[role] or joined and caps and not role then return end
    if caps and role then
        for index, value in ipairs(A.eventRoleOrder) do
            if value == role and caps[index] == 0 then return end
        end
    end
    local rev = revision()
    if not A.send("S", id, rev, joined and 1 or 0, role or "") then return end
    A.db.signups[id] = signups
    signups[A.self] = { rev = rev, joined = joined, name = A.me.name, role = role }
    A.invalidateEventNotices()
end)

A.setGrant = A.traceCallback("Core.lua:615:A.setGrant", function(order, permission, enabled)
    if not A.canManagePermissions(A.me) or not A.ranks[order] or order == 0 then return end
    if permission ~= "notice" and permission ~= "event" and permission ~= "call" and permission ~= "group" then return end
    local name = A.ranks[order]
    local old = A.db.grants[order]
    if old and old.name ~= name then old = nil end
    local grant = { name = name, rev = revision(), editor = A.self }
    if not old and order == 1 then grant.notice, grant.event = true, true end
    if old then grant.notice, grant.event, grant.call, grant.group = old.notice, old.event, old.call, old.group end
    grant[permission] = enabled
    if not A.send(unpack(grantPacket(order, grant))) then return end
    A.db.grants[order] = grant
    A.invalidate("permissions")
end)

local request; request = A.traceCallback("Core.lua:630:request", function()
    if A.guild then A.send("Q"); A.shareVersion() end
end)

local refreshRoster; refreshRoster = A.traceCallback("Core.lua:634:refreshRoster", function()
    local previous = A.guild
    local previousStatus = A.guildStatus
    local members, ranks = A.members, A.ranks
    roster()
    if A.checkLevel60 then A.checkLevel60(previous, members) end
    if A.guild ~= previous or A.guildStatus ~= previousStatus then
        sessionSeen = {}
        queue, queued, A.positions, A.calls = {}, {}, {}, {}
        queueHead, queueSize = 1, 0
        replayQueue, replayCursor, A.replayAfter = nil, nil, nil
        pendingLocation, retryLocationAt, lastLocationPacket = nil, nil, nil
        A.locationSent = nil
        A.resetActivities()
        A.resetOrders()
        A.resetDonations()
        if A.purgeExpired then A.purgeExpired() end
        if A.resetSharedTransfers then A.resetSharedTransfers() end
        A.resetVersionNotice()
        if A.resetGuildWindows then A.resetGuildWindows() end
        trim()
        request()
        A.requestOrders()
        A.shareRole(true)
        A.shareVersion()
        A.queuePendingEvents()
        A.professionGuildChanged()
        A.invalidateMap(true)
        A.invalidate("roster")
        return
    end
    for id in pairs(sessionSeen) do
        local member, old = A.members[id], members[id]
        if not member or member.online ~= true or not old or old.online ~= true then
            sessionSeen[id] = nil
            A.resetMemberAddonReport(id)
        end
    end
    local changed, membershipChanged
    for id, member in pairs(A.members) do
        if member ~= members[id] then changed = true end
        if not members[id] then membershipChanged = true end
    end
    for id in pairs(members) do
        if not A.members[id] then changed, membershipChanged = true, true end
    end
    if not changed then
        for order, name in pairs(A.ranks) do if ranks[order] ~= name then changed = true; break end end
    end
    if not changed then
        for order in pairs(ranks) do if not A.ranks[order] then changed = true; break end end
    end
    if changed then
        if A.invalidateDonations then A.invalidateDonations() end
        if membershipChanged then A.invalidateRecipeCatalog() else A.invalidateRecipeSearch() end
        A.invalidate("roster")
        A.invalidateMap(true)
    else
        A.members, A.ranks = members, ranks
    end
    A.debugLog("roster.refresh","Core.refreshRoster",not not changed,not not membershipChanged)
end)

local requestRoster; requestRoster = A.traceCallback("Core.lua:696:requestRoster", function()
    if C_GuildInfo and C_GuildInfo.GuildRoster then
        C_GuildInfo.GuildRoster()
    elseif GuildRoster then
        GuildRoster()
    end
end)

local frame = CreateFrame("Frame")
for _, event in ipairs({"PLAYER_LOGIN", "PLAYER_GUILD_UPDATE", "GUILD_ROSTER_UPDATE", "CHAT_MSG_ADDON", "GUILD_MOTD"}) do
    frame:RegisterEvent(event)
end
frame:SetScript("OnEvent", A.traceCallback("Core.lua:708:callback", function(_, event, ...)
    if event == "PLAYER_LOGIN" then
        if A.traceLoad then A.traceLoad("core.login.begin", "Core.lua") end
        TartaroDB = TartaroDB or {}
        TartaroDB.guilds = TartaroDB.guilds or {}
        C_ChatInfo.RegisterAddonMessagePrefix(prefix)
        refreshRoster()
        requestRoster()
        C_Timer.After(5, request)
        C_Timer.NewTicker(syncInterval, request)
        C_Timer.NewTicker(0.35, flush)
        C_Timer.NewTicker(2, A.broadcastPosition)
        C_Timer.NewTicker(1, A.updateMap)
        C_Timer.NewTicker(0.25, A.drawMinimapPositions)
        if A.traceLoad then A.traceLoad("core.login.end", "Core.lua") end
    elseif event == "CHAT_MSG_ADDON" then
        local tag, message, channel, sender = ...
        if readable(tag) and readable(channel) and tag == prefix and channel == "GUILD" then receive(message, sender) end
    elseif TartaroDB then
        refreshRoster()
        if event == "GUILD_MOTD" then A.invalidate("daily") end
        if event == "PLAYER_GUILD_UPDATE" then requestRoster() end
    end
end))
if A.traceLoad then A.traceLoad("module.end", "Core.lua") end
