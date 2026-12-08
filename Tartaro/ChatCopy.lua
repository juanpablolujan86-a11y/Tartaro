-- Read the selected tab on demand. Never save or broadcast chat history.
local function plain(s)
    return (s:gsub("||", "\001"):gsub("|H.-|h(.-)|h", "%1")
        :gsub("|T.-|t", ""):gsub("|A.-|a", ""):gsub("|K.-|k","")
        :gsub("|cn[%w_]+:", ""):gsub("|c%x%x%x%x%x%x%x%x", "")
        :gsub("|r", ""):gsub("|n","\n"):gsub("\001","|"))
end

local window, edit, scroll
local function button(parent, caption, width)
    local b=CreateFrame("Button",nil,parent,"UIPanelButtonTemplate")
    b:SetSize(width,22)
    b:SetText(caption)
    return b
end

local function build()
    window=CreateFrame("Frame","TartaroChatCopy",UIParent)
    window:SetSize(560,380)
    window:SetPoint("CENTER")
    window:SetFrameStrata("DIALOG")
    window:SetClampedToScreen(true)
    window:SetMovable(true)
    window:EnableMouse(true)
    window:RegisterForDrag("LeftButton")
    window:SetScript("OnDragStart",window.StartMoving)
    window:SetScript("OnDragStop",window.StopMovingOrSizing)
    local bg=window:CreateTexture(nil,"BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(.1,.07,.07,1)
    local title=window:CreateFontString(nil,"OVERLAY","GameFontNormalLarge")
    title:SetPoint("TOPLEFT",16,-14)
    title:SetText("Tártaro - Copiar chat")
    local close=CreateFrame("Button",nil,window,"UIPanelCloseButton")
    close:SetPoint("TOPRIGHT")
    close:SetScript("OnClick",function() window:Hide() end)
    scroll=CreateFrame("ScrollFrame","TartaroChatScroll",window,"UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT",16,-45)
    scroll:SetPoint("BOTTOMRIGHT",-38,48)
    edit=CreateFrame("EditBox",nil,scroll)
    edit:SetMultiLine(true)
    edit:SetAutoFocus(false)
    edit:SetFontObject(ChatFontNormal or GameFontHighlight)
    edit:SetSize(504,287)
    edit:SetMaxLetters(0)
    scroll:SetScrollChild(edit)
    edit:SetScript("OnEscapePressed",function() window:Hide() end)
    edit:SetScript("OnCursorChanged",function(_,_,y,_,h)
        local top=scroll:GetVerticalScroll()
        if -y<top then scroll:SetVerticalScroll(-y)
        elseif -y+h>top+scroll:GetHeight() then
            scroll:SetVerticalScroll(-y+h-scroll:GetHeight())
        end
    end)
    local hint=window:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
    hint:SetPoint("BOTTOMLEFT",16,19)
    hint:SetText("Seleccioná el texto y presioná Ctrl+C para copiar.")
    local all=button(window,"Seleccionar todo",150)
    all:SetPoint("BOTTOMRIGHT",-14,12)
    all:SetScript("OnClick",function() edit:SetFocus(); edit:HighlightText() end)
    window:SetScript("OnHide",function() edit:ClearFocus(); edit:SetText("") end)
end

local function open(chat)
    chat=chat or SELECTED_CHAT_FRAME or DEFAULT_CHAT_FRAME
    if not chat or not chat.GetNumMessages or not chat.GetMessageInfo then
        print("Tártaro: esta pestaña no permite leer el historial.")
        return
    end
    local lines={}
    for i=1,chat:GetNumMessages() do
        local ok,s=pcall(function()
            local msg=chat:GetMessageInfo(i)
            if type(msg)=="string" and not (issecretvalue and issecretvalue(msg)) then
                return plain(msg)
            end
        end)
        if ok and s and s~="" then lines[#lines+1]=s end
    end
    if #lines==0 then print("Tártaro: no hay mensajes disponibles para copiar."); return end
    if not window then build() end
    window:Show()
    edit:SetText(table.concat(lines,"\n"))
    edit:SetCursorPosition(#edit:GetText())
    edit:SetFocus()
    edit:HighlightText()
    scroll:UpdateScrollChildRect()
    scroll:SetVerticalScroll(scroll:GetVerticalScrollRange())
end

SLASH_TARTAROCOPY1="/copiarchat"
SlashCmdList.TARTAROCOPY=function() open() end
local attached={}
local function attach(chat)
    if not chat or attached[chat] or not chat.GetMessageInfo then return end
    local b=button(chat,"Copiar",58)
    -- Leave the entire tab strip available, even when tabs overflow.
    local function position()
        local top=chat:GetTop()
        if not top then return end
        local name=chat:GetName()
        local tab=name and _G[name.."Tab"]
        local scale=chat:GetEffectiveScale()
        local offset=35
        if tab and tab:IsShown() and tab:GetTop() then
            offset=math.max(3,tab:GetTop()*tab:GetEffectiveScale()/scale-top+3)
        end
        local room=UIParent:GetHeight()*UIParent:GetEffectiveScale()/scale-top
        local above=room>=offset+b:GetHeight()
        local y=above and offset or -2
        if b.lastY==y then return end
        b.lastY=y
        b:ClearAllPoints()
        b:SetPoint(above and "BOTTOMRIGHT" or "TOPRIGHT",chat,"TOPRIGHT",0,y)
    end
    b:SetPoint("BOTTOMRIGHT",chat,"TOPRIGHT",0,35)
    b:SetScript("OnShow",position)
    local elapsed=0
    b:SetScript("OnUpdate",function(_,dt)
        elapsed=elapsed+dt
        if elapsed>=0.35 then elapsed=0; position() end
    end)
    position()
    b:SetScript("OnClick",function() open(chat) end)
    attached[chat]=b
end
local function scan()
    for i=1,NUM_CHAT_WINDOWS or 10 do attach(_G["ChatFrame"..i]) end
    for _,name in ipairs(CHAT_FRAMES or {}) do
        if type(name)=="string" then attach(_G[name]) end
    end
end
local events=CreateFrame("Frame")
events:RegisterEvent("PLAYER_LOGIN")
events:RegisterEvent("PLAYER_ENTERING_WORLD")
events:SetScript("OnEvent",scan)
if FCF_OpenTemporaryWindow then hooksecurefunc("FCF_OpenTemporaryWindow",scan) end
if FCF_OpenNewWindow then hooksecurefunc("FCF_OpenNewWindow",scan) end
