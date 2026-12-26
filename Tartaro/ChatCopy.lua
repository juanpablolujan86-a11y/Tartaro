local _, A = ...
local function plain(s)
    return (s:gsub("||", "\001"):gsub("|H.-|h(.-)|h", "%1")
        :gsub("|T.-|t", ""):gsub("|A.-|a", ""):gsub("|K.-|k","")
        :gsub("|cn[%w_]+:", ""):gsub("|c%x%x%x%x%x%x%x%x", "")
        :gsub("|r", ""):gsub("|n","\n"):gsub("\001","|"))
end

local window, edit, scroll, title, selectButton
local function selectText()
    edit:SetFocus()
    edit:HighlightText()
end
local function button(parent, caption, width)
    local b=CreateFrame("Button",nil,parent,"UIPanelButtonTemplate")
    b:SetSize(width,22)
    b:SetText(caption)
    return b
end

local function build()
    window=A.createSurface("TartaroChatCopy",560,380,0)
    window:SetFrameStrata("FULLSCREEN_DIALOG")
    title=window:CreateFontString(nil,"OVERLAY","GameFontNormalLarge")
    title:SetPoint("TOPLEFT",16,-14)
    window.closeButton:SetScript("OnClick",function() window:Hide() end)
    scroll=CreateFrame("ScrollFrame","TartaroChatScroll",window,"UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT",16,-45)
    scroll:SetPoint("BOTTOMRIGHT",-38,48)
    local field=window:CreateTexture(nil,"ARTWORK")
    field:SetPoint("TOPLEFT",scroll,"TOPLEFT")
    field:SetPoint("BOTTOMRIGHT",scroll,"BOTTOMRIGHT")
    field:SetColorTexture(0.055,0.04,0.045,1)
    edit=CreateFrame("EditBox",nil,scroll)
    edit:SetMultiLine(true)
    edit:SetAutoFocus(false)
    edit:SetFontObject(ChatFontNormal or GameFontHighlight)
    edit:SetSize(504,287)
    edit:SetTextInsets(8,8,8,8)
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
    hint:SetText("Presioná Ctrl+C para copiar.")
    selectButton=button(window,"Seleccionar todo",150)
    selectButton:SetPoint("BOTTOMRIGHT",-14,12)
    selectButton:SetScript("OnClick",selectText)
    window:SetScript("OnHide",function()
        edit:ClearFocus()
        edit:SetText("")
    end)
end

local function showCopy(value, hasLink)
    if not window then build() end
    window:SetHeight(hasLink and 196 or 380)
    edit:SetHeight(hasLink and 103 or 287)
    title:SetText(hasLink and "Tártaro - Enlace" or "Tártaro - Copiar chat")
    selectButton:SetText(hasLink and "Seleccionar URL" or "Seleccionar todo")
    edit:SetText(value)
    edit:SetCursorPosition(hasLink and 0 or #value)
    window:Show()
    window:Raise()
    scroll:UpdateScrollChildRect()
    scroll:SetVerticalScroll(hasLink and 0 or scroll:GetVerticalScrollRange())
    selectText()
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
    showCopy(table.concat(lines,"\n"))
end

local function trimURL(url)
    -- Conserva los paréntesis que forman parte de la dirección.
    local _, opened = url:gsub("%(", "")
    local _, closed = url:gsub("%)", "")
    while true do
        local last = url:sub(-1)
        if last == ")" and closed > opened then
            closed = closed - 1
        elseif not last:match("[.,;:!?%]%}]") then
            return url
        end
        url = url:sub(1, -2)
    end
end

local function formatMessage(message)
    local lower, offset = message:lower(), 1
    local links, parts = {}, {}
    while offset <= #message do
        local start, prefixEnd = lower:find("https?://", offset)
        local www, wwwEnd = lower:find("www%.", offset)
        if www and (not start or www < start) then start, prefixEnd = www, wwwEnd end
        if not start then break end
        local url = trimURL(message:match('^[^%s<>"|]+', start))
        if start + #url - 1 > prefixEnd and not message:sub(start - 1, start - 1):match("[%w_@]") then
            links[#links + 1] = url
            parts[#parts + 1] = message:sub(offset, start - 1):gsub("|", "||")
            parts[#parts + 1] = ("|cff71d5ff|Haddon:Tartaro:url:%d|h%s|h|r"):format(#links, url)
            offset = start + #url
        else
            parts[#parts + 1] = message:sub(offset, start):gsub("|", "||")
            offset = start + 1
        end
    end
    if #links == 0 then return message end
    parts[#parts + 1] = message:sub(offset):gsub("|", "||")
    return table.concat(parts), links
end

local function onMessageLink(frame, link, _, buttonName)
    if buttonName ~= "LeftButton" or not frame.messageLinks then return end
    local index = link:match("^addon:Tartaro:url:(%d+)$")
    local url = index and frame.messageLinks[tonumber(index)]
    if url then showCopy(url, true) end
end

function A.setMessageText(frame, label, message)
    local display, links = formatMessage(message)
    if not frame.SetHyperlinksEnabled then
        label:SetText(message)
        return
    end
    if links and not frame.messageLinks then
        frame:SetHyperlinksEnabled(true)
        frame:SetScript("OnHyperlinkClick", onMessageLink)
    elseif not links and frame.messageLinks then
        frame:SetHyperlinksEnabled(false)
        frame:SetScript("OnHyperlinkClick", nil)
    end
    frame.messageLinks = links
    label:SetText(display)
end

SLASH_TARTAROCOPY1="/copiarchat"
SlashCmdList.TARTAROCOPY=function() open() end

-- Forever entrega algunos eventos de sistema como líneas vacías en General.
local function emptyMessage(message)
    return not (issecretvalue and issecretvalue(message)) and type(message) == "string" and message == ""
end

local function removeEmptyRows(frame, message)
    if frame == ChatFrame1 and emptyMessage(message) then
        pcall(frame.RemoveMessagesByPredicate, frame, emptyMessage)
    end
end

local generalHooked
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
    if not generalHooked and ChatFrame1 and ChatFrame1.AddMessage and ChatFrame1.RemoveMessagesByPredicate then
        generalHooked = pcall(hooksecurefunc, ChatFrame1, "AddMessage", removeEmptyRows)
    end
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
