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
    if not ok then print("Tártaro: revisá los efectos de sonido y los archivos de audio de muerte.") end
end

-- PLAYER_DEAD fires on death regardless of cause. Releasing spirit does
-- not need a separate sound or any access to the combat log.
local deaths=CreateFrame("Frame")
deaths:RegisterEvent("PLAYER_DEAD")
deaths:SetScript("OnEvent",function() play() end)
A.deathLogStatus="Todas las muertes"

function A.deathOptions(parent,button,text)
    local toggle=button(parent)
    toggle:SetPoint("TOPLEFT",313,-388)
    toggle:SetSize(170,28)
    toggle:SetText("Sonido de muerte")
    toggle:SetStyle(false)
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
    line("Sonido para todas las muertes",24)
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
        for i,b in ipairs(buttons) do b:SetStyle(choice()==i) end
        value:SetText("Volumen: "..volume().."%")
    end
    local function add(x,y,w,s,fn)
        local b=button(p)
        b:SetSize(w,28)
        b:SetPoint("TOPLEFT",x,-y)
        b:SetText(s)
        b:SetStyle(false)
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
    add(350,255,140,"Probar sonido",play):SetStyle(false,true)
    line("0% silencia esta alerta. Usa el canal de efectos del juego.",300)
    add(20,380,190,"Volver a Opciones",function() p:Hide() end)
    p:SetScript("OnHide",stop)
    p:Hide()
    parent:HookScript("OnHide",function() p:Hide() end)
    toggle:SetScript("OnClick",function() p:Show(); slider:SetValue(volume()); refresh() end)
end
