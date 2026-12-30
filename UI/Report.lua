-- The gear data report: a window of text to copy, and the link to paste it at. An addon cannot reach the internet,
-- so the player carries it out by hand.
local _, T = ...
local S = T.Style
local FlatButton, StyledEditBox = T.UI.FlatButton, T.UI.StyledEditBox

local win

local function Select(box, message)
    box:SetFocus()
    box:HighlightText()
    win.status:SetText(message)
end

local function Build()
    win = CreateFrame("Frame", "SuitYourselfReportFrame", UIParent)
    win:SetSize(560, 424)
    win:SetPoint("CENTER")
    win:SetFrameStrata("FULLSCREEN_DIALOG")
    win:SetToplevel(true)
    win:EnableMouse(true)
    win:SetMovable(true)
    win:RegisterForDrag("LeftButton")
    win:SetScript("OnDragStart", win.StartMoving)
    win:SetScript("OnDragStop", win.StopMovingOrSizing)
    table.insert(UISpecialFrames, "SuitYourselfReportFrame")
    S.Backdrop(win)
    local title = S.Text(win, 16, T.accent)
    title:SetPoint("TOPLEFT", 16, -14)
    title:SetText("Gear data report")
    local hint = S.Text(win, 11, S.C.muted)
    hint:SetPoint("TOPLEFT", 16, -40)
    hint:SetWidth(528)
    hint:SetWordWrap(true)
    hint:SetText("Type your build on the second line. Then copy the report (Ctrl+C) and paste it into a new issue on GitHub, at the link below. It holds your class, level, talents and gear stats, and no character, realm or account name.")

    local box = CreateFrame("Frame", nil, win)
    box:SetPoint("TOPLEFT", 16, -82)
    box:SetPoint("BOTTOMRIGHT", -16, 122)
    S.Tex(box, "BACKGROUND", S.C.field):SetAllPoints()
    S.Border(box, { 1, 1, 1, 0.1 })
    local scroll = CreateFrame("ScrollFrame", nil, box)
    scroll:SetPoint("TOPLEFT", 6, -6)
    scroll:SetPoint("BOTTOMRIGHT", -6, 6)
    local edit = CreateFrame("EditBox", nil, scroll)
    edit:SetMultiLine(true)
    edit:SetAutoFocus(false)
    edit:SetFontObject(ChatFontNormal or GameFontHighlightSmall)
    edit:SetWidth(516)
    edit:SetMaxLetters(0)
    edit:SetScript("OnEscapePressed", edit.ClearFocus)
    scroll:SetScrollChild(edit)
    scroll:EnableMouseWheel(true)
    scroll:SetScript("OnMouseWheel", function(self, delta)
        local range = math.max(0, edit:GetHeight() - self:GetHeight())
        self:SetVerticalScroll(math.max(0, math.min(range, self:GetVerticalScroll() - delta * 40)))
    end)
    box:SetScript("OnMouseDown", function() edit:SetFocus() end)
    win.edit = edit

    win.status = S.Text(win, 11, S.C.muted)
    win.status:SetPoint("BOTTOMLEFT", 16, 98)
    win.link = StyledEditBox(win, 528, 26)
    win.link:SetPoint("BOTTOMLEFT", 16, 56)
    win.link:SetText(T.GEAR_REPORT_URL)
    win.pickReport = FlatButton(win, "Select report", 120, 26, function()
        Select(win.edit, "Report selected. Press Ctrl+C, then paste it into the new issue.")
    end)
    win.pickReport:SetPoint("BOTTOMLEFT", 16, 16)
    win.pickLink = FlatButton(win, "Select link", 120, 26, function()
        win.link:SetText(T.GEAR_REPORT_URL)
        Select(win.link, "Link selected. Press Ctrl+C, then paste it into your browser's address bar.")
    end)
    win.pickLink:SetPoint("LEFT", win.pickReport, "RIGHT", 10, 0)
    local close = FlatButton(win, "Close", 100, 26, function() win:Hide() end)
    close:SetPoint("BOTTOMRIGHT", -16, 16)
end

function T:ShowReport()
    if not win then Build() end
    T.reportWindow = win
    win.edit:SetText(T.Market.Report())
    win:Show()
    Select(win.edit, "The report is selected: press Ctrl+C to copy it.")
end
