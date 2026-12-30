-- Settings controls for when Suit Yourself runs alone. They take the same arguments as the ones in Tempus's
-- settings window, so a page is written once and works in both. T.UI is these until Tempus takes over.
local _, T = ...
local S = T.Style
local C, GOLD = S.C, T.accent
local UI = { W = {} }
T.UI = UI
local W = UI.W

UI.WIDTH = 520

local function Tooltip(frame, title, body)
    if not body then return end
    frame:HookScript("OnEnter", function(f)
        GameTooltip:SetOwner(f, "ANCHOR_RIGHT")
        GameTooltip:SetText(title, 1, 1, 1)
        GameTooltip:AddLine(body, 0.8, 0.82, 0.86, true)
        GameTooltip:Show()
    end)
    frame:HookScript("OnLeave", function() GameTooltip:Hide() end)
end

function UI.FlatButton(parent, label, width, height, onClick)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(width, height)
    S.Tex(b, "BACKGROUND", { GOLD[1], GOLD[2], GOLD[3], 0.24 }):SetAllPoints()
    S.Tex(b, "HIGHLIGHT", { GOLD[1], GOLD[2], GOLD[3], 0.16 }):SetAllPoints()
    b.text = S.Text(b, 12, GOLD)
    b.text:SetPoint("CENTER")
    b.text:SetText(label)
    b:SetScript("OnClick", onClick)
    return b
end

function UI.StyledEditBox(parent, width, height)
    local e = CreateFrame("EditBox", nil, parent)
    e:SetSize(width, height)
    e:SetAutoFocus(false)
    e:SetFont(S.FONT, 12, "")
    e:SetTextColor(C.text[1], C.text[2], C.text[3])
    e:SetTextInsets(6, 6, 0, 0)
    S.Tex(e, "BACKGROUND", C.field):SetAllPoints()
    local border = S.Border(e, { 1, 1, 1, 0.12 })
    e:SetScript("OnEditFocusGained", function() border:SetColor(GOLD[1], GOLD[2], GOLD[3], 0.9) end)
    e:SetScript("OnEditFocusLost", function() border:SetColor(1, 1, 1, 0.12) end)
    e:SetScript("OnEscapePressed", e.ClearFocus)
    return e
end

function W.Button(label, onClick, tip, width)
    local f = CreateFrame("Frame")
    f:SetSize(UI.WIDTH, 28)
    f.button = UI.FlatButton(f, label, width or 200, 26, onClick)
    f.button:SetPoint("LEFT")
    Tooltip(f.button, label, tip)
    function f:Refresh() end
    return f, 28
end

function W.Check(label, get, set, tip)
    local f = CreateFrame("Button")
    f:SetSize(UI.WIDTH, 24)
    local box = CreateFrame("Frame", nil, f)
    box:SetSize(16, 16)
    box:SetPoint("LEFT")
    S.Tex(box, "BACKGROUND", C.field):SetAllPoints()
    S.Border(box, { 1, 1, 1, 0.25 })
    f.fill = S.Tex(box, "ARTWORK", GOLD)
    f.fill:SetPoint("TOPLEFT", 4, -4)
    f.fill:SetPoint("BOTTOMRIGHT", -4, 4)
    local text = S.Text(f, 12)
    text:SetPoint("LEFT", box, "RIGHT", 10, 0)
    text:SetText(label)
    function f:Refresh() self.fill:SetShown(get() and true or false) end
    f:SetScript("OnClick", function(self)
        set(not get())
        self:Refresh()
    end)
    Tooltip(f, label, tip)
    return f, 24
end

function W.Slider(label, low, high, step, get, set, fmt, tip)
    local f = CreateFrame("Frame")
    f:SetSize(UI.WIDTH, 44)
    local text = S.Text(f, 12)
    text:SetPoint("TOPLEFT")
    text:SetText(label)
    local value = S.Text(f, 12, GOLD)
    value:SetPoint("TOPRIGHT")
    local s = CreateFrame("Slider", nil, f)
    s:SetOrientation("HORIZONTAL")
    s:SetPoint("TOPLEFT", 0, -20)
    s:SetPoint("TOPRIGHT", 0, -20)
    s:SetHeight(14)
    s:SetMinMaxValues(low, high)
    s:SetValueStep(step)
    if s.SetObeyStepOnDrag then s:SetObeyStepOnDrag(true) end
    local track = S.Tex(s, "BACKGROUND", C.field)
    track:SetPoint("LEFT")
    track:SetPoint("RIGHT")
    track:SetHeight(4)
    s:SetThumbTexture(S.WHITE)
    s:GetThumbTexture():SetSize(10, 14)
    s:GetThumbTexture():SetVertexColor(GOLD[1], GOLD[2], GOLD[3])
    local function Show(v) value:SetText(fmt and fmt(v) or tostring(v)) end
    s:SetScript("OnValueChanged", function(_, v)
        v = math.floor(v / step + 0.5) * step
        Show(v)
        if not f.reading and v ~= get() then set(v) end
    end)
    f.slider = s
    function f:Refresh()
        self.reading = true
        s:SetValue(get())
        self.reading = false
        Show(get())
    end
    Tooltip(s, label, tip)
    return f, 44
end

-- One menu shared by every dropdown.
local menu
local function OpenMenu(owner, items, current, pick)
    if not menu then
        menu = CreateFrame("Frame", nil, UIParent)
        menu:SetFrameStrata("FULLSCREEN_DIALOG")
        menu:SetClampedToScreen(true)
        menu.catcher = CreateFrame("Button", nil, menu)
        menu.catcher:SetAllPoints(UIParent)
        menu.catcher:SetScript("OnClick", function() menu:Hide() end)
        menu.box = CreateFrame("Frame", nil, menu)
        menu.box:SetAllPoints()
        menu.box:SetFrameLevel(menu.catcher:GetFrameLevel() + 2)
        S.Tex(menu.box, "BACKGROUND", { 0.07, 0.08, 0.1, 1 }):SetAllPoints()
        S.Border(menu.box, { GOLD[1], GOLD[2], GOLD[3], 0.6 })
        menu.rows = {}
    end
    for i, item in ipairs(items) do
        local row = menu.rows[i]
        if not row then
            row = CreateFrame("Button", nil, menu.box)
            row:SetHeight(22)
            row:SetPoint("TOPLEFT", 1, -1 - (i - 1) * 22)
            row:SetPoint("TOPRIGHT", -1, -1 - (i - 1) * 22)
            S.Tex(row, "HIGHLIGHT", { GOLD[1], GOLD[2], GOLD[3], 0.18 }):SetAllPoints()
            row.text = S.Text(row, 12)
            row.text:SetPoint("LEFT", 10, 0)
            menu.rows[i] = row
        end
        row.text:SetText(item[2])
        local c = item[1] == current and GOLD or C.text
        row.text:SetTextColor(c[1], c[2], c[3])
        row:SetScript("OnClick", function()
            menu:Hide()
            pick(item[1])
        end)
        row:Show()
    end
    for i = #items + 1, #menu.rows do menu.rows[i]:Hide() end
    menu:SetSize(owner:GetWidth(), #items * 22 + 2)
    menu:ClearAllPoints()
    menu:SetPoint("TOPLEFT", owner, "BOTTOMLEFT", 0, -2)
    menu:Show()
end

function W.Dropdown(label, items, get, set, tip)
    local f = CreateFrame("Frame")
    f:SetSize(UI.WIDTH, 46)
    local text = S.Text(f, 12)
    text:SetPoint("TOPLEFT")
    text:SetText(label)
    local b = CreateFrame("Button", nil, f)
    b:SetPoint("TOPLEFT", 0, -18)
    b:SetSize(320, 24)
    S.Tex(b, "BACKGROUND", C.card):SetAllPoints()
    S.Border(b, { 1, 1, 1, 0.12 })
    S.Tex(b, "HIGHLIGHT", { 1, 1, 1, 0.05 }):SetAllPoints()
    f.value = S.Text(b, 12)
    f.value:SetPoint("LEFT", 10, 0)
    local arrow = S.Text(b, 12, GOLD)
    arrow:SetPoint("RIGHT", -10, 0)
    arrow:SetText("v")
    function f:Refresh()
        local current = get()
        self.value:SetText(tostring(current))
        for _, item in ipairs(items) do if item[1] == current then self.value:SetText(item[2]) end end
    end
    b:SetScript("OnClick", function()
        OpenMenu(b, items, get(), function(v)
            set(v)
            f:Refresh()
        end)
    end)
    f.button = b
    Tooltip(b, label, tip)
    return f, 46
end

-- A page is a column of the above. `tbl` is a function giving the settings table a control writes to.
local Page = {}
Page.__index = Page
UI.Page = Page

function UI.NewPage(parent)
    local frame = CreateFrame("Frame", nil, parent)
    frame:SetSize(UI.WIDTH, 1)
    return setmetatable({ frame = frame, y = 0, widgets = {} }, Page)
end

function Page:Add(widget, height)
    widget:SetParent(self.frame)
    widget:ClearAllPoints()
    widget:SetPoint("TOPLEFT", 0, -self.y)
    self.y = self.y + (height or widget:GetHeight()) + 8
    self.widgets[#self.widgets + 1] = widget
end

function Page:Text(text, size, color, gap)
    local fs = S.Text(self.frame, size, color)
    fs:SetPoint("TOPLEFT", 0, -self.y)
    fs:SetWidth(UI.WIDTH)
    fs:SetWordWrap(true)
    fs:SetText(text)
    self.y = self.y + math.max(size + 2, fs:GetStringHeight() or 0) + gap
end

function Page:Section(title, desc)
    if self.y > 0 then self.y = self.y + 12 end
    self:Text(title, 14, GOLD, 4)
    if desc then self:Text(desc, 11, C.muted, 10) end
end

function Page:Paragraph(text) self:Text(text, 11, C.muted, 10) end
function Page:Newline() end
function Page:Finish() self.frame:SetHeight(self.y + 10) end
function Page:Refresh() for _, w in ipairs(self.widgets) do w:Refresh() end end

local function Get(tbl, key) return function() return tbl()[key] end end
local function Set(tbl, key) return function(v) tbl()[key] = v end end
function Page:Check(tbl, key, label, tip) self:Add(W.Check(label, Get(tbl, key), Set(tbl, key), tip)) end
function Page:Slider(tbl, key, label, low, high, step, fmt, tip)
    self:Add(W.Slider(label, low, high, step, Get(tbl, key), Set(tbl, key), fmt, tip))
end
function Page:Dropdown(tbl, key, label, items, tip) self:Add(W.Dropdown(label, items, Get(tbl, key), Set(tbl, key), tip)) end
