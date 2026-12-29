local _, A = ...
if A.traceLoad then A.traceLoad("module.begin", "Activities.lua") end
local groupLifetime = 30 * 60
A.groupLifetime = groupLifetime
A.eventRoleOrder = {"T", "H", "D"}
A.eventRoles = {T = "Tanque", H = "Sanador", D = "DPS"}

local integer; integer = A.traceCallback("Activities.lua:7:integer", function(value, min, max)
    local number = tonumber(value)
    if number and number % 1 == 0 and number >= min and number <= max then return number end
end)

A.eventCaps = A.traceCallback("Activities.lua:12:A.eventCaps", function(tanks, healers, damage)
    local t, h, d = integer(tanks, 0, 40), integer(healers, 0, 40), integer(damage, 0, 40)
    if t and h and d and t + h + d > 0 and t + h + d <= 40 then return {t, h, d} end
end)

A.eventAttendance = A.traceCallback("Activities.lua:17:A.eventAttendance", function(event)
    local entries, counts, status = {}, {}, {}
    for id, signup in pairs(A.db.signups[event.id] or {}) do
        if signup.joined and A.members[id] then entries[#entries + 1] = {id = id, signup = signup} end
    end
    table.sort(entries, A.traceCallback("Activities.lua:22:callback", function(left, right)
        if left.signup.rev ~= right.signup.rev then return left.signup.rev < right.signup.rev end
        return left.id < right.id
    end))
    if event.caps then
        for index, role in ipairs(A.eventRoleOrder) do
            counts[role] = 0
            local capacity = event.caps[index]
            for _, entry in ipairs(entries) do
                if entry.signup.role == role then
                    counts[role] = counts[role] + 1
                    status[entry.id] = counts[role] <= capacity and "Confirmado" or "Suplente"
                end
            end
        end
    end
    return entries, counts, status
end)

A.resetActivities = A.traceCallback("Activities.lua:41:A.resetActivities", function()
    A.groups, A.closedCalls, A.callRequests = {}, {}, {}
    local saved = A.db and A.db.ownGroups and A.db.ownGroups[A.self]
    if type(saved) ~= "table" or saved.owner ~= A.self or saved.version ~= 1
        or not integer(saved.when, GetServerTime() - groupLifetime + 1, GetServerTime() + 5)
        or not A.can(A.me, "group") then return end
    A.groups[A.self] = saved
    A.replayActivities()
end)

A.receiveActivity = A.traceCallback("Activities.lua:45:A.receiveActivity", function(action, member, a, b, c, d, e, f, g)
    local now = GetServerTime()
    if action == "GR" then
        local when = integer(a, now - groupLifetime + 1, now + 5)
        local version = integer(b, 1, 2)
        local edit = g and integer(g, 0, 2147483647) or 0
        local old = A.groups[member.id]
        if not when or not version or version == 1 and not A.can(member, "group")
            or old and (old.when > when or old.when == when and (old.version > version or old.version == version and (old.edit or 0) >= edit))
            or not c or c == "" or not d or d == "" or not e or e == "" then return end
        local slots
        if f and f ~= "" then
            local max, t, h, damage = f:match("^(%d+):(%d+):(%d+):(%d+)$")
            local roles = max and A.eventCaps(t, h, damage)
            max = integer(max, 1, 40)
            if not max or not roles or roles[1] + roles[2] + roles[3] > max then return end
            slots = {maximum = max, roles = roles}
        end
        local group = old and old.when == when and old or {}
        group.owner, group.when, group.version, group.edit, group.slots = member.id, when, version, edit, slots
        group.activity, group.location, group.needs = A.clean(c), A.clean(d), A.clean(e)
        A.groups[member.id] = group
        if A.groupsChanged then A.groupsChanged() end
    elseif action == "CTX" then
        local when = integer(a, now - 299, now + 5)
        if not when then return end
        A.closedCalls[member.id] = math.max(A.closedCalls[member.id] or 0, when)
        local call = A.calls[member.id]
        if call and call.when <= when then
            A.calls[member.id] = nil
            A.invalidateMap()
        end
    elseif action == "CTJ" then
        local call = A.calls[A.self]
        if not call or call.expires <= now or a ~= A.self or tonumber(b) ~= call.when then return end
        A.callRequests[member.id] = true
    end
    A.invalidate(action == "GR" and "groups" or "map")
end)

A.publishGroup = A.traceCallback("Activities.lua:85:A.publishGroup", function(activity, location, needs, slots, editing)
    if not A.can(A.me, "group") then return nil, "Tu rango no puede publicar búsquedas de grupo." end
    activity, location, needs = A.clean(activity), A.clean(location), A.clean(needs)
    if activity == "" or location == "" or needs == "" then return nil, "Completá la actividad, el lugar y los roles." end
    local when = GetServerTime()
    local previous = A.groups[A.self]
    local edit = 0
    if editing then
        if previous ~= editing or editing.owner ~= A.self or editing.version ~= 1 or editing.when + groupLifetime <= when then
            return nil, "La búsqueda ya no está activa."
        end
        when, edit = editing.when, (editing.edit or 0) + 1
        if editing.slots then
            local occupied = A.groupAttendance(editing)
            for index, role in ipairs(A.eventRoleOrder) do
                if occupied[role] > 0 and (activity ~= editing.activity or not slots or slots.roles[index] < occupied[role]) then
                    return nil, "El cambio debe respetar la actividad y los cupos de los jugadores anotados."
                end
            end
        end
    elseif previous and previous.when >= when then return nil, "Esperá un segundo y volvé a intentar." end
    local extra = slots and (slots.maximum .. ":" .. table.concat(slots.roles, ":")) or ""
    if not A.send("GR", when, 1, activity, location, needs, extra, edit) then return nil, "Acortá los textos o volvé a intentar." end
    A.receiveActivity("GR", A.me, tostring(when), "1", activity, location, needs, extra, edit)
    local group = A.groups[A.self]
    if not group or group.when ~= when or group.edit ~= edit then return nil, "No se pudo guardar la búsqueda." end
    A.db.ownGroups = A.db.ownGroups or {}
    A.db.ownGroups[A.self] = group
    return group
end)

A.groupRemainingNeeds = A.traceCallback("Activities.lua:112:A.groupRemainingNeeds", function(group, counts)
    if not group.slots then return group.needs end
    counts = counts or A.groupAttendance(group)
    local needs = {}
    for index, role in ipairs(A.eventRoleOrder) do
        local missing = math.max(0, group.slots.roles[index] - counts[role])
        if missing > 0 then needs[#needs + 1] = missing .. " " .. A.eventRoles[role] end
    end
    return table.concat(needs, ", ")
end)

A.groupAnnouncementNeeds = A.traceCallback("Activities.lua:123:A.groupAnnouncementNeeds", function(group)
    if not A.db or not group or group.owner ~= A.self or A.groups[A.self] ~= group
        or group.version ~= 1 or group.when + groupLifetime <= GetServerTime()
        or not A.can(A.me, "group") then
        return nil, "La búsqueda ya no está activa o no tenés permiso para publicarla."
    end
    local needs = A.groupRemainingNeeds(group)
    if needs == "" then return nil, "Los cupos de esta búsqueda ya están completos." end
    return needs
end)

A.closeGroup = A.traceCallback("Activities.lua:134:A.closeGroup", function(group)
    if not A.db or A.groups[A.self] ~= group or group.version ~= 1 then return end
    if A.send("GR", group.when, 2, group.activity, group.location, group.needs) then
        A.receiveActivity("GR", A.me, tostring(group.when), "2", group.activity, group.location, group.needs)
        if A.db.ownGroups then A.db.ownGroups[A.self] = nil end
    end
end)

A.closeCall = A.traceCallback("Activities.lua:141:A.closeCall", function(call)
    if not A.db or A.calls[A.self] ~= call or call.expires <= GetServerTime() then return end
    if A.send("CTX", call.when) then A.receiveActivity("CTX", A.me, tostring(call.when)) end
end)

A.replayActivities = A.traceCallback("Activities.lua:146:A.replayActivities", function()
    local group = A.groups[A.self]
    if group and group.when + groupLifetime > GetServerTime() and (group.version == 2 or A.can(A.me, "group")) then
        local extra = group.slots and (group.slots.maximum .. ":" .. table.concat(group.slots.roles, ":")) or ""
        A.send("GR", group.when, group.version, group.activity, group.location, group.needs, extra, group.edit or 0)
        if group.slots then
            A.shareGroupAttendance(group)
        end
    end
    local closed = A.closedCalls[A.self]
    if closed and closed + 300 > GetServerTime() then A.send("CTX", closed) end
end)

if A.traceLoad then A.traceLoad("module.end", "Activities.lua") end
