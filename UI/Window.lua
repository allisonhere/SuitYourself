-- The settings window for when Suit Yourself runs alone. With Tempus the same pages are in its window.
local _, T = ...
local S = T.Style
local GOLD = T.accent
local O = {}
T.Options = O

local WIDTH, HEIGHT, SIDE = 740, 520, 160

-- Which parts are on, listed first. Tempus users have the same page.
T:RegisterPage("suityourself", { key = "suit_parts", label = "Parts", order = 9, build = function(p)
    p:Section("Suit Yourself", "Turn off the parts you do not want. Changes apply after a reload.")
    for _, key in ipairs(T.moduleOrder) do
        local module = T.modules[key]
        p:Add(T.UI.W.Check(module.label, function() return T.db.modules[key] ~= false end,
            function(v) T.db.modules[key] = v and true or false end, module.desc))
    end
    p:Newline()
    p:Add(T.UI.W.Button("Reload UI", function() ReloadUI() end, "Applies the changes.", 200))
end })

local win

local function Build()
    win = CreateFrame("Frame", "SuitYourselfOptionsFrame", UIParent)
    win:SetSize(WIDTH, HEIGHT)
    win:SetPoint("CENTER")
    win:SetFrameStrata("DIALOG")
    win:SetToplevel(true)
    win:SetClampedToScreen(true)
    win:EnableMouse(true)
    win:SetMovable(true)
    win:RegisterForDrag("LeftButton")
    win:SetScript("OnDragStart", win.StartMoving)
    win:SetScript("OnDragStop", win.StopMovingOrSizing)
    table.insert(UISpecialFrames, "SuitYourselfOptionsFrame")
    S.Backdrop(win)
    local title = S.Text(win, 15)
    title:SetPoint("TOPLEFT", 14, -12)
    title:SetText("Suit Yourself")
    local version = S.Text(win, 11, S.C.muted)
    version:SetPoint("LEFT", title, "RIGHT", 8, -1)
    version:SetText(T.version)
    local close = T.UI.FlatButton(win, "Close", 70, 22, function() win:Hide() end)
    close:SetPoint("TOPRIGHT", -10, -8)
    local rule = S.Tex(win, "ARTWORK", { GOLD[1], GOLD[2], GOLD[3], 0.6 })
    rule:SetPoint("TOPLEFT", 1, -38)
    rule:SetPoint("TOPRIGHT", -1, -38)
    rule:SetHeight(1)

    local scroll = CreateFrame("ScrollFrame", nil, win)
    scroll:SetPoint("TOPLEFT", SIDE + 20, -52)
    scroll:SetPoint("BOTTOMRIGHT", -20, 14)
    scroll:EnableMouseWheel(true)
    scroll:SetScript("OnMouseWheel", function(self, delta)
        local child = self:GetScrollChild()
        local range = child and math.max(0, child:GetHeight() - self:GetHeight()) or 0
        self:SetVerticalScroll(math.max(0, math.min(range, self:GetVerticalScroll() - delta * 40)))
    end)
    win.scroll = scroll

    win.tabs, win.built = {}, {}
    table.sort(T.pages, function(a, b) return a.order < b.order end)
    for i, def in ipairs(T.pages) do
        local b = CreateFrame("Button", nil, win)
        b:SetSize(SIDE, 26)
        b:SetPoint("TOPLEFT", 8, -46 - (i - 1) * 28)
        b.bg = S.Tex(b, "BACKGROUND", { GOLD[1], GOLD[2], GOLD[3], 0.18 })
        b.bg:SetAllPoints()
        S.Tex(b, "HIGHLIGHT", { 1, 1, 1, 0.05 }):SetAllPoints()
        b.text = S.Text(b, 12)
        b.text:SetPoint("LEFT", 10, 0)
        b.text:SetText(def.label)
        b:SetScript("OnClick", function() O:Select(def.key) end)
        win.tabs[i] = b
    end
    win:Hide()
end

function O:Select(key)
    for i, def in ipairs(T.pages) do
        local on = def.key == key
        win.tabs[i].bg:SetShown(on)
        local page = win.built[def.key]
        if on and not page then
            page = T.UI.NewPage(win.scroll)
            def.build(page)
            page:Finish()
            win.built[def.key] = page
        end
        if page then page.frame:SetShown(on) end
        if on then
            win.scroll:SetScrollChild(page.frame)
            win.scroll:SetVerticalScroll(0)
            page:Refresh()
        end
    end
    self.current = key
end

-- Open the settings at a page, in whichever window holds them.
function T:OpenSettings(key)
    key = key or "gearadvisor"
    if T.hosted then _G.Tempus.Options:Open(key) return end
    if not win then Build() end
    if win:IsShown() and O.current == key then win:Hide() return end
    win:Show()
    O:Select(key)
end
