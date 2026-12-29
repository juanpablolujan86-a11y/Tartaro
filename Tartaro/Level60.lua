local _, A = ...
if A.traceLoad then A.traceLoad("module.begin", "Level60.lua") end

local prefix = "TARTARO60"
local milestones = {[40]=true,[50]=true,[60]=true}
local pending, queue = {}, {}
local banner, soundHandle, editor
local classes = {WARRIOR="Guerrero", PALADIN="Paladín", HUNTER="Cazador", ROGUE="Pícaro",
    PRIEST="Sacerdote", SHAMAN="Chamán", MAGE="Mago", WARLOCK="Brujo", DRUID="Druida",
    DEATHKNIGHT="Caballero de la Muerte", MONK="Monje", DEMONHUNTER="Cazador de demonios", EVOKER="Evocador"}

A.level60Volume = function()
    local value = TartaroDB and tonumber(TartaroDB.level60Volume) or 60
    if not value or value ~= value then value = 60 end
    return math.floor(math.max(0, math.min(100, value)) / 20 + 0.5) * 20
end

local function stopSound()
    if soundHandle and StopSound then StopSound(soundHandle) end
    soundHandle = nil
end

local function travel(f)
    local scale=UIParent:GetEffectiveScale()/f:GetEffectiveScale()
    return math.max(0,UIParent:GetWidth()*scale-f:GetWidth()),
           math.max(0,UIParent:GetHeight()*scale-f:GetHeight())
end

function A.levelBannerSize(value)
    if value == nil then value = TartaroDB and TartaroDB.levelBannerSize end
    if type(value) ~= "number" or value ~= value then return 100 end
    return math.floor(math.max(25, math.min(150, value)) / 5 + 0.5) * 5
end

local function place(f)
    local scale = math.min(A.levelBannerSize() / 100, UIParent:GetWidth() / 800, UIParent:GetHeight() / 540)
    f:SetScale(scale)
    if f.controls then
        f.controls:ClearAllPoints()
        f.controls:SetScale(1 / scale)
        if scale < 0.7 then
            f.controls:SetPoint("TOP", f, "BOTTOM", 0, -6)
        else
            f.controls:SetPoint("CENTER", f, "TOP", 0, -108 * scale)
        end
    end
    f:ClearAllPoints()
    local pos=TartaroDB and TartaroDB.levelBannerPosition
    if type(pos)=="table" and type(pos.x)=="number" and type(pos.y)=="number" then
        local w,h=travel(f)
        f:SetPoint("BOTTOMLEFT",UIParent,"BOTTOMLEFT",pos.x*w,pos.y*h)
    else
        f:SetPoint("TOP",UIParent,"TOP",0,-45)
    end
end

function A.setLevelBannerSize(value)
    local percent = A.levelBannerSize(value)
    TartaroDB.levelBannerSize = percent
    if editor then place(editor) end
    if banner then place(banner) end
    return percent
end

local function createBanner()
    local f = CreateFrame("Frame", nil, UIParent)
    f:SetSize(768,327.6)
    f:SetClampedToScreen(true)
    place(f)
    f:SetFrameStrata("DIALOG")
    f:EnableMouse(false)
    -- Layout coordinates refer to the original 1920 x 819 artwork.
    local function panel(layer,x,y,w,h)
        local t=f:CreateTexture(nil,layer)
        t:SetPoint("TOPLEFT",x*.4,-y*.4)
        t:SetSize(w*.4,h*.4)
        return t
    end
    local function art(t,x,y,w,h)
        t:SetTexture("Interface\\AddOns\\Tartaro\\Level60")
        t:SetTexCoord(x/2048,(x+w)/2048,y/1024,(y+h)/1024)
    end
    art(panel("BACKGROUND",0,0,1920,819),0,0,1920,819)
    -- Reuse unlettered cloth from the same banner behind live text.
    art(panel("BORDER",448,279,1024,149),401,281,53,116)
    art(panel("BORDER",672,443,576,60),401,281,53,116)
    panel("BORDER",390,715,1138,30):SetColorTexture(.12,.055,.018,1)
    f.fill=panel("ARTWORK",390,715,1138,30)
    function f:progress(v)
        v=math.max(.001,math.min(1,v))
        self.fill:SetWidth(455.2*v)
        self.fill:SetTexCoord(390/2048,(390+1138*v)/2048,715/1024,745/1024)
    end
    art(f.fill,390,715,1138,30)
    local function title(y,r,g,b)
        local t=f:CreateFontString(nil,"OVERLAY","GameFontNormalLarge")
        t:SetPoint("CENTER",f,"TOP",0,-y*.4)
        t:SetTextColor(r,g,b)
        t:SetShadowColor(.18,.045,0,1)
        t:SetShadowOffset(1,-2)
        return t
    end
    f.character=title(350,1,.83,.21)
    f.class=title(473,1,.92,.74)
    f:Hide()
    return f
end

local function display(f,entry)
    place(f)
    local function fit(t,value,size,width)
        local font=GameFontNormalLarge:GetFont()
        t:SetFont(font,size,"OUTLINE")
        t:SetText(value)
        local w=t:GetStringWidth()
        if w>width then t:SetFont(font,size*width/w,"OUTLINE") end
    end
    fit(f.character,entry.name:match("^[^-]+") or entry.name,55,398)
    local class=(classes[entry.class] or "Héroe"):upper():gsub("í","Í"):gsub("á","Á"):gsub("é","É")
    fit(f.class,class.." · NIVEL "..entry.level,19,224)
    f:progress(1)
end

local function showNext()
    if (editor and editor:IsShown()) or (banner and banner:IsShown()) or #queue == 0 then return end
    banner = banner or createBanner()
    local entry = table.remove(queue, 1)
    display(banner,entry)
    banner.elapsed = 0
    banner:SetAlpha(1)
    banner:Show()
    stopSound()
    local volume = A.level60Volume()
    if volume > 0 then
        local suffix = volume == 100 and "" or tostring(volume)
        local played
        played, soundHandle = PlaySoundFile("Interface\\AddOns\\Tartaro\\Level60" .. suffix .. ".mp3", "SFX")
        if entry.test and not played then print("Tártaro: no se pudo reproducir el sonido. Revisá que SFX esté activado.") end
    end
    banner:SetScript("OnUpdate", function(self, elapsed)
        self.elapsed = self.elapsed + elapsed
        self:progress(1-self.elapsed/6)
        if self.elapsed >= 6 then
            self:Hide()
            self:SetScript("OnUpdate", nil)
            stopSound()
            showNext()
        elseif self.elapsed > 5.5 then
            self:SetAlpha((6 - self.elapsed) / 0.5)
        end
    end)
end

function A.stopLevelCelebrations()
    queue = {}
    if editor and editor:IsShown() then editor:Hide() end
    if banner and banner:IsShown() then
        banner:Hide()
        banner:SetScript("OnUpdate", nil)
        stopSound()
    end
end

local function preview(level)
    local _, class = UnitClass("player")
    if #queue >= 40 then return end
    queue[#queue + 1] = {name=UnitName("player") or "Campeón", class=class, level=level, test=true}
    showNext()
end

A.testLevel60 = function() preview(60) end

function A.resetLevelPosition()
    TartaroDB.levelBannerPosition=nil
    if editor then place(editor) end
    if banner then place(banner) end
end

function A.moveLevelBanner(button)
    if not editor then
        editor=createBanner()
        editor:SetFrameStrata("FULLSCREEN_DIALOG")
        editor:SetMovable(true)
        editor:EnableMouse(true)
        editor:RegisterForDrag("LeftButton")
        editor:SetScript("OnDragStart",function(f) f:StartMoving() end)
        editor:SetScript("OnDragStop",function(f)
            f:StopMovingOrSizing()
            local w,h=travel(f)
            local function fraction(offset,span)
                return math.min(1,math.max(0,offset/math.max(1,span)))
            end
            TartaroDB.levelBannerPosition={x=fraction(f:GetLeft(),w),y=fraction(f:GetBottom(),h)}
            place(f)
        end)
        editor:SetScript("OnHide",function(f)
            f:StopMovingOrSizing()
            showNext()
        end)
        editor.controls = CreateFrame("Frame", nil, editor)
        editor.controls:SetSize(310, 29)
        editor.controls:SetClampedToScreen(true)
        local function action(x,label,primary,fn)
            local b=button(editor.controls)
            b:SetSize(145,29)
            b:SetPoint("CENTER",x,0)
            b:SetText(label)
            b:SetStyle(false,primary)
            b:SetScript("OnClick",fn)
        end
        action(-80,"Posición original",false,A.resetLevelPosition)
        action(80,"Listo",true,function() editor:Hide() end)
    end
    local _,class=UnitClass("player")
    display(editor,{name="Arrastrá el cartel",class=class,level=60})
    editor:Show()
end

local function celebrate(member)
    if not A.db or not member or not milestones[member.level] then return end
    A.db.level60Seen = A.db.level60Seen or {}
    -- Preserve existing level 60 history across upgrades.
    local key = member.level == 60 and member.id or member.id .. ":" .. member.level
    if A.db.level60Seen[key] or #queue >= 40 then return end
    A.db.level60Seen[key] = GetServerTime()
    if TartaroDB.levelCelebrationEnabled == false then return end
    queue[#queue + 1] = {name=member.name, class=member.class, level=member.level}
    showNext()
end

-- Existing level 60 members and new guild recruits do not trigger retroactive
-- announcements. Only observed transitions or a verified self-report count.
A.checkLevel60 = function(previousGuild, previousMembers)
    if A.guild ~= previousGuild then
        pending, queue = {}, {}
        if banner then banner:Hide(); banner:SetScript("OnUpdate", nil) end
        stopSound()
        return
    end
    for id, member in pairs(A.members) do
        local old = previousMembers[id]
        local notice = pending[id]
        if milestones[member.level] and ((old and old.level and old.level > 0 and old.level < member.level)
            or (notice and notice.level == member.level and notice.expires >= GetTime())) then
            celebrate(member)
            pending[id] = nil
        end
    end
    for id, notice in pairs(pending) do
        if notice.expires < GetTime() or not A.members[id] then pending[id] = nil end
    end
end

local frame = CreateFrame("Frame")
frame:RegisterEvent("PLAYER_LOGIN")
frame:RegisterEvent("PLAYER_LEVEL_UP")
frame:RegisterEvent("CHAT_MSG_ADDON")
frame:RegisterEvent("PLAYER_LOGOUT")
frame:SetScript("OnEvent", A.traceCallback("Level60.event", function(_, event, ...)
    if event == "PLAYER_LOGIN" then
        local register = C_ChatInfo and C_ChatInfo.RegisterAddonMessagePrefix or RegisterAddonMessagePrefix
        if register then register(prefix) end
    elseif event == "PLAYER_LEVEL_UP" then
        local level = ...
        level = tonumber(level)
        if not milestones[level] or not A.guild or not A.me then return end
        celebrate({id=A.me.id, name=A.me.name, class=select(2, UnitClass("player")), level=level})
        local send = C_ChatInfo and C_ChatInfo.SendAddonMessage or SendAddonMessage
        if send then send(prefix, tostring(level), "GUILD") end
    elseif event == "CHAT_MSG_ADDON" then
        local received, message, channel, sender = ...
        if received ~= prefix or channel ~= "GUILD" or not A.guild then return end
        local level = tonumber(message)
        if not milestones[level] then return end
        local member = A.member(sender)
        if not member then return end
        if member.level == level then celebrate(member)
        elseif member.level == level-1 and not pending[member.id] then
            pending[member.id] = {level=level,expires=GetTime()+30}
            local request = C_GuildInfo and C_GuildInfo.GuildRoster or GuildRoster
            if request then request() end
        end
    elseif event == "PLAYER_LOGOUT" then stopSound() end
end))
