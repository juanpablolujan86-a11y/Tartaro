local _, A = ...
local names={"Aleatorio","Ponele voluntad","No, God, please no","Risa de bebé"}
local handle
local function volume()
    return math.max(0,math.min(100,math.floor((tonumber(TartaroDB.deathVolume) or 60)/20+.5)*20))
end
local function choice()
    return names[TartaroDB.deathChoice] and TartaroDB.deathChoice or 1
end
local function stop()
    if handle and StopSound then StopSound(handle) end
    handle=nil
end
local function play()
    stop()
    local v=volume()
    if v==0 then return end
    local n=choice()-1
    if n==0 then n=math.random(1,3) end
    local ok
    ok,handle=PlaySoundFile("Interface\\AddOns\\Tartaro\\Death"..n.."_"..v..".mp3","SFX")
    if not ok then print("Tártaro: revisá los efectos de sonido y los archivos de audio PvP.") end
end

-- Require a hostile player or player-controlled pet on the killing blow.
-- A recent hit alone cannot establish who caused a fall or PvE death.
local lethal,death,played
local band=bit.band
local function enemy(flags,guid)
    if not flags or guid==UnitGUID("player") or band(flags,0x40)==0 then return false end
    if band(flags,0x100)==0 or band(flags,0x1C00)==0 then return false end
    local faction=UnitFactionGroup("player")
    if GetPlayerInfoByGUID and guid and guid:match("^Player%-") then
        local _,_,_,race=GetPlayerInfoByGUID(guid)
        local sides={Human="Alliance",Dwarf="Alliance",NightElf="Alliance",Gnome="Alliance",Draenei="Alliance",
            Orc="Horde",Troll="Horde",Tauren="Horde",Scourge="Horde",Undead="Horde",BloodElf="Horde"}
        if sides[race] and sides[race]==faction then return false end
    end
    return true
end
local function check()
    if death and lethal and not played and math.abs(death-lethal)<2 then
        played=true
        play()
    end
end
local function combat(_,kind,_,src,_,flags,_,dst,_,_,_,a,b,c,d,e)
    if dst~=UnitGUID("player") then return end
    local over
    if kind=="SWING_DAMAGE" then over=b
    elseif kind=="ENVIRONMENTAL_DAMAGE" then over=c
    elseif kind=="SPELL_DAMAGE" or kind=="SPELL_PERIODIC_DAMAGE" or kind=="RANGE_DAMAGE" or kind=="DAMAGE_SHIELD" or kind=="DAMAGE_SPLIT" then over=e
    elseif kind~="PARTY_KILL" then return end
    if kind=="PARTY_KILL" or (type(over)=="number" and over>=0) then
        lethal=enemy(flags,src) and GetTime() or nil
        check()
    end
end
local f=CreateFrame("Frame")
f:RegisterEvent("PLAYER_DEAD")
f:RegisterEvent("PLAYER_ALIVE")
f:RegisterEvent("PLAYER_UNGHOST")
f:RegisterEvent("PLAYER_ENTERING_WORLD")
f:SetScript("OnEvent",function(_,event,...)
    if event=="COMBAT_LOG_EVENT_UNFILTERED" then
        if CombatLogGetCurrentEventInfo then combat(CombatLogGetCurrentEventInfo()) else combat(...) end
    elseif event=="PLAYER_DEAD" then death=GetTime(); check()
    else lethal,death,played=nil,nil,nil end
end)
local registered=pcall(f.RegisterEvent,f,"COMBAT_LOG_EVENT_UNFILTERED")
function A.deathOptions(parent,button,text)
    local toggle=button(parent)
    toggle:SetPoint("TOPLEFT",313,-388)
    toggle:SetSize(170,28)
    toggle:SetText("Sonido de muerte PvP")
    local p=CreateFrame("Frame",nil,parent)
    p:SetAllPoints()
    p:SetFrameLevel(parent:GetFrameLevel()+30)
    p:EnableMouse(true)
    local bg=p:CreateTexture(nil,"BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(.095,.067,.065,1)
    local function line(s,y)
        local t=text(p,s)
        t:SetPoint("TOPLEFT",20,-y)
        return t
    end
    line("Sonido de muerte por la facción contraria",24)
    line("Elegí un audio fijo o dejá que Tártaro elija uno en cada muerte.",55)
    local buttons={}
    local value=line("",229)
    local slider=CreateFrame("Slider",nil,p)
    slider:SetPoint("TOPLEFT",24,-258)
    slider:SetSize(304,22)
    slider:SetOrientation("HORIZONTAL")
    slider:SetMinMaxValues(0,100)
    slider:SetValueStep(20)
    slider:SetObeyStepOnDrag(true)
    slider:EnableMouse(true)
    local track=slider:CreateTexture(nil,"BACKGROUND")
    track:SetAllPoints()
    track:SetColorTexture(.32,.18,.12,1)
    local thumb=slider:CreateTexture(nil,"OVERLAY")
    thumb:SetSize(14,23)
    thumb:SetColorTexture(1,.68,.43,1)
    slider:SetThumbTexture(thumb)
    local function refresh()
        for i,b in ipairs(buttons) do b:SetText((choice()==i and "[X]  " or "[  ]  ")..names[i]) end
        value:SetText("Volumen: "..volume().."%")
    end
    local function add(x,y,w,s,fn)
        local b=button(p)
        b:SetSize(w,28)
        b:SetPoint("TOPLEFT",x,-y)
        b:SetText(s)
        b:SetScript("OnClick",fn)
        return b
    end
    for i,name in ipairs(names) do
        buttons[i]=add(20,83+(i-1)*34,308,name,function() TartaroDB.deathChoice=i; stop(); refresh() end)
    end
    slider:SetScript("OnValueChanged",function(_,v)
        TartaroDB.deathVolume=math.floor(v/20+.5)*20
        if volume()==0 then stop() end
        refresh()
    end)
    add(350,255,140,"Probar sonido",play)
    line("0% silencia esta alerta. Usa el canal de efectos del juego.",300)
    if not registered then line("El cliente no habilitó el registro de combate.",335) end
    add(20,380,190,"Volver a Opciones",function() p:Hide() end)
    p:SetScript("OnHide",stop)
    p:Hide()
    parent:HookScript("OnHide",function() p:Hide() end)
    toggle:SetScript("OnClick",function() p:Show(); slider:SetValue(volume()); refresh() end)
end
