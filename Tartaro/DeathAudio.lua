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
A.stopDeathSound = stop
deaths:SetScript("OnEvent", function()
    if TartaroDB and TartaroDB.deathSoundEnabled ~= false then play() end
end)
A.deathLogStatus="Todas las muertes"

function A.deathOptions(parent, button, text, top, setControlsEnabled)
    local p = CreateFrame("Frame", nil, parent)
    p:SetPoint("TOPLEFT", 0, -top)
    p:SetSize(570, 150)
    local function line(s,y)
        local t=text(p,s)
        t:SetPoint("TOPLEFT",0,-y)
        return t
    end
    local buttons={}
    local value=line("",74)
    local slider=CreateFrame("Slider",nil,p)
    slider:SetPoint("TOPLEFT",2,-100)
    slider:SetSize(354,22)
    slider:SetOrientation("HORIZONTAL")
    slider:SetMinMaxValues(0,100)
    slider:SetValueStep(20)
    slider:SetObeyStepOnDrag(true)
    slider:EnableMouse(true)
    local track=slider:CreateTexture(nil,"BACKGROUND")
    track:SetPoint("LEFT"); track:SetPoint("RIGHT"); track:SetHeight(5)
    track:SetColorTexture(.49,.30,.21,1)
    local thumb=slider:CreateTexture(nil,"OVERLAY")
    thumb:SetSize(12,20)
    thumb:SetColorTexture(1,.68,.43,1)
    slider:SetThumbTexture(thumb)
    local function refresh()
        for i,b in ipairs(buttons) do b:SetStyle(choice()==i) end
        value:SetText("Volumen de muerte · "..volume().."%")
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
        local column = (i - 1) % 2
        local row = math.floor((i - 1) / 2)
        buttons[i]=add(column * 292, row * 34, 278, name, function()
            TartaroDB.deathChoice=i
            stop()
            refresh()
        end)
    end
    slider:SetScript("OnValueChanged",function(_,v)
        TartaroDB.deathVolume=math.floor(v/20+.5)*20
        if volume()==0 then stop() end
        refresh()
    end)
    local preview=add(388,92,182,"Probar sonido",play)
    preview:SetStyle(false,true)
    line("0% silencia esta alerta. Usa el canal de efectos del juego.",135)
    return function()
        slider:SetValue(volume())
        refresh()
    end, function(enabled)
        setControlsEnabled(enabled, slider, preview, unpack(buttons))
    end
end
