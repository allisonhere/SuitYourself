-- The whole addon, loaded in the order of the TOC as the game does: alone, next to Tempus, next to a Tempus that
-- still has it built in, and as an update that brings saved data along.
local scripts, printed
local function Frame(kind, name, parent)
    local f = { shown = true, kind = kind, name = name, parent = parent, w = 100, h = 20, events = {}, points = {}, kids = {} }
    local m = {}
    if parent then parent.kids[f] = true end
    -- Showing or hiding a frame tells every shown frame inside it, as in the game.
    local function Tell(frame, event)
        if frame["on" .. event] then frame["on" .. event](frame) end
        local kids = {}
        for kid in pairs(frame.kids) do kids[#kids + 1] = kid end
        for _, kid in ipairs(kids) do if kid.shown and kid.parent == frame then Tell(kid, event) end end
    end
    function m:IsVisible()
        local at = self
        while at do if not at.shown then return false end at = at.parent end
        return true
    end
    function m:SetScript(event, fn) self["on" .. event] = fn end
    function m:GetScript(event) return self["on" .. event] end
    function m:HookScript(event, fn)
        local old = self["on" .. event]
        self["on" .. event] = function(...) if old then old(...) end fn(...) end
    end
    function m:HasScript() return true end
    function m:RegisterEvent(event) self.events[event] = true end
    function m:Show() local was = self.shown; self.shown = true; if not was and self:IsVisible() then Tell(self, "OnShow") end end
    function m:Hide() local was = self:IsVisible(); self.shown = false; if was then Tell(self, "OnHide") end end
    function m:SetShown(v) if v then self:Show() else self:Hide() end end
    function m:IsShown() return self.shown end
    function m:SetSize(w, h) self.w, self.h = w, h end
    function m:SetWidth(w) self.w = w end
    function m:SetHeight(h) self.h = h end
    function m:GetWidth() return self.w end
    function m:GetHeight() return self.h end
    function m:GetStringHeight() return 12 end
    function m:SetVertexColor(r, g, b, a) self.color = { r, g, b, a or 1 } end
    function m:SetTextColor(r, g, b) self.color = { r, g, b, 1 } end
    function m:SetText(t) self.text = t end
    function m:GetText() return self.text end
    function m:HasFocus() return false end
    function m:SetValue(v) self.value = v; if self.onOnValueChanged then self.onOnValueChanged(self, v) end end
    function m:SetScrollChild(c) self.child = c end
    function m:GetScrollChild() return self.child end
    function m:SetVerticalScroll(v) self.scroll = v end
    function m:GetVerticalScroll() return self.scroll or 0 end
    function m:GetFrameLevel() return 1 end
    function m:GetFrameStrata() return "MEDIUM" end
    function m:SetParent(p)
        if self.parent then self.parent.kids[self] = nil end
        self.parent = p
        if p then p.kids[self] = true end
    end
    function m:GetParent() return self.parent end
    function m:CreateTexture() return Frame("Texture") end
    function m:CreateFontString() return Frame("FontString") end
    function m:GetThumbTexture() return Frame("Texture") end
    function m:NumLines() return 0 end
    function m:AddLine() end
    if kind ~= "Texture" and kind ~= "FontString" then scripts[#scripts + 1] = f end
    if name then _G[name] = f end
    return setmetatable(f, { __index = function(_, k)
        return m[k] or (type(k) == "string" and k:match("^%u") and function() end or nil)
    end })
end

local KEEP = {}
for k in pairs(_G) do KEEP[k] = true end

-- A fresh game client: nothing loaded, only the calls the addon makes.
local function Client()
    for k in pairs(_G) do if not KEEP[k] then _G[k] = nil end end
    scripts, printed = {}, {}
    CreateFrame = Frame
    UIParent = Frame("Frame")
    ModelSceneUtil = { SetUpCharacterSheetScene = function() end, SetPlayerActor = function() end }
    GameTooltip = Frame("GameTooltip")
    UISpecialFrames, SlashCmdList, StaticPopupDialogs = {}, {}, {}
    print = function(text) printed[#printed + 1] = text end
    GetAddOnMetadata = function() return "1.0.0" end
    UnitName = function() return "Sultry" end
    GetRealmName = function() return "Realm" end
    UnitFactionGroup = function() return "Alliance" end
    UnitClass = function() return "Druid", "DRUID" end
    UnitLevel = function() return 40 end
    UnitRace = function() return "Night Elf", "NightElf" end
    UnitStat = function() return 50, 50 end
    UnitArmor = function() return 500, 500 end
    UnitHealthMax = function() return 2000 end
    UnitPowerMax = function() return 900 end
    UnitAttackPower = function() return 300, 0, 0 end
    GetCritChance, GetSpellCritChance, GetDodgeChance = function() return 10 end, function() return 3 end, function() return 8 end
    GetParryChance, GetBlockChance = function() return 0 end, function() return 0 end
    GetMoney = function() return 0 end
    GetInventoryItemLink, GetInventoryItemID, GetInventoryItemTexture, GetInventoryItemQuality = function() end, function() end, function() end, function() end
    GetShapeshiftForm = function() return 0 end
    GetCursorPosition = function() return 0 end
    IsMouseButtonDown = function() return false end
    GetItemInfoInstant, GetItemInfo, GetItemStats = function() end, function() end, function() end
    time = function() return 2000000 end
    strtrim = function(s) return (s:gsub("^%s+", ""):gsub("%s+$", "")) end
    C_Timer = { After = function() end }
    ReloadUI = function() end
    GetBuildInfo = function() return "1.60.1", "1", "", 16001 end
    Enum = { TooltipDataType = { Item = 1 } }
    TooltipDataProcessor = { AddTooltipPostCall = function() end }
    TempusDB, SuitYourselfDB = nil, nil
end

local function Load()
    local T = {}
    for line in io.lines("SuitYourself.toc") do
        local path = line:match("^([^#%s].*%.lua)%s*$")
        if path then assert(loadfile((path:gsub("\\", "/"))))("SuitYourself", T) end
    end
    return T
end
local function Fire(event, ...)
    for i = 1, #scripts do
        local f = scripts[i]
        if f.events[event] and f.onOnEvent then f.onOnEvent(f, event, ...) end
    end
end
local function Clean(T) assert(#T.errors == 0, table.concat(T.errors, "\n")) end
local function Said(text) return table.concat(printed, "\n"):find(text, 1, true) end

-- alone ----------------------------------------------------------------------------------------------
Client()
local T = Load()
assert(T.db == nil and not T:ModuleEnabled("market"), "nothing runs before login")
SlashCmdList.SUITYOURSELF(""); assert(Said("still loading"))
Fire("PLAYER_LOGIN")
Clean(T)
assert(SuitYourself == T and not T.hosted and not T.standDown)
assert(T.db.market.upgradeView == "CHARACTER" and T.db.gearjudge.tooltip and T.db.stattips.compare and T.db.market.gearRole == "AUTO")
assert(T:ModuleEnabled("market") and T:ModuleEnabled("gearjudge") and T:ModuleEnabled("stattips"))
assert(T.Bags == nil and T.Professions == nil and T.Skins == nil, "no Tempus: its parts are simply absent")
assert(SuitYourselfAPI and TempusGearAdvisorAPI == SuitYourselfAPI and SuitYourselfAPI.IsReady(), "the API answers under both names")
SlashCmdList.SUITYOURSELF("")
Clean(T)
assert(SuitYourselfFrame:IsShown() and SuitYourselfFrame.title.text == "Suit Yourself" and T.GearAdvisor.Overview.frame:IsShown(), "opens on the character")
T.Market:SetView("LIST"); Clean(T); assert(not T.GearAdvisor.Overview.frame:IsShown())
SlashCmdList.SUITYOURSELF(""); assert(not SuitYourselfFrame:IsShown(), "and closes")
-- every settings page builds with our own controls
SlashCmdList.SUITYOURSELF("settings")
assert(SuitYourselfOptionsFrame:IsShown() and T.Options.current == "gearadvisor")
for _, def in ipairs(T.pages) do
    if not def.hosted then T:OpenSettings(def.key) assert(T.Options.current == def.key) end
end
SlashCmdList.SUITYOURSELF("page"); assert(SuitYourselfFrame:IsShown(), "no Tempus: the page command is the window")
SlashCmdList.SUITYOURSELF("page"); assert(not SuitYourselfFrame:IsShown())
-- the report asks first, then shows its text and the full link, and either can be selected again to copy
local asked
StaticPopup_Show = function(name) asked = StaticPopupDialogs[name] end
SlashCmdList.SUITYOURSELF("report")
assert(asked and asked.text:find("Nothing is sent from the game") and not T.reportWindow)
asked.OnAccept()
local report = T.reportWindow
assert(report:IsShown() and report.edit.text:find("^Suit Yourself gear data") and report.link.text == T.GEAR_REPORT_URL)
assert(report.edit.text:find("scored as Cat (", 1, true), "it says which build the scores were for")
report.edit.text, report.link.text = "Build: Destruction", "typed over by mistake"
report.pickLink.onOnClick(); report.pickReport.onOnClick()
assert(report.link.text == T.GEAR_REPORT_URL and report.edit.text == "Build: Destruction", "a typed build is kept")
for _, word in ipairs({ "help", "scan", "plan 50", "judge", "judge alts", "stats", "sig", "tree", "errors", "nonsense" }) do SlashCmdList.SUITYOURSELF(word) end
Clean(T)
for _, line in ipairs(printed) do assert(not line:find("/tempus"), "a hint names a command that is not there: " .. line) end
-- a part that is off stays off, and says so
T.db.modules.market = false
SlashCmdList.SUITYOURSELF(""); assert(not SuitYourselfFrame:IsShown() and Said("turn on Auction values"))
T.db.modules.market = true
-- the build is this character's own; the rest is shared
T.db.market.gearRole, T.db.market.upgradeMaxGold = "BEAR", 25
Fire("PLAYER_LOGOUT")
local saved = SuitYourselfDB
Client(); SuitYourselfDB = saved
UnitName = function() return "Other" end
T = Load(); Fire("PLAYER_LOGIN"); Clean(T)
assert(T.db.market.gearRole == "AUTO" and T.db.market.upgradeMaxGold == 25)
Fire("PLAYER_LOGOUT")
Client(); SuitYourselfDB = saved
T = Load(); Fire("PLAYER_LOGIN"); Clean(T)
assert(T.db.market.gearRole == "BEAR")

-- an update from Tempus 2 --------------------------------------------------------------------------------
local function OldTempusDB()
    return {
        profiles = {
            Default = { market = { gearRole = "CAT", upgradeMaxGold = 40 }, stattips = { compare = false }, modules = { gearjudge = false } },
            Bank = { market = { gearRole = "RESTO", gearRoleLast = "CAT", upgradeMaxGold = 5 } },
        },
        chars = { ["Moony - Realm"] = "Bank" },
        auctions = { ["Realm-Alliance"] = { scanned = 100, items = { [1] = { p = 5, t = 100 } } } },
        altGear = { ["Moony - Realm"] = { name = "Moony", updated = 7 } },
    }
end
-- Tempus as this addon sees it: it announces that it uses us, and calls Load once its settings are ready.
local function NewTempus(off)
    local t = { usesSuitYourself = true, accent = { 0, 1, 0 }, pageSections = { { key = "general" }, { key = "buffs" } }, pages = {}, plugins = {},
        UI = {}, Style = { Backdrop = function() end, ApplyFont = function() end, OnAccent = function(fn) accentChanged = fn; fn() end }, Bags = { Characters = {} }, Options = {} }
    function t:PluginEnabled() return not off end
    function t:RegisterPlugin(key, def) self.plugins[key] = def end
    function t:RegisterPage(section, def) self.pages[#self.pages + 1] = { section, def } end
    function t.Options:Open(key) self.opened = key end
    return t
end
Client()
TempusDB = OldTempusDB()
T = Load()
T.UI.StyledEditBox = T.UI.StyledEditBox
Tempus = NewTempus(); Tempus.UI = T.UI
Fire("PLAYER_LOGIN"); assert(not T.loaded, "waits for Tempus")
T.Load(); T.Load(); Clean(T)
assert(T.hosted and T.db.market.gearRole == "CAT" and T.db.market.upgradeMaxGold == 40 and T.db.stattips.compare == false)
assert(T.db.modules.gearjudge == false and T.db.modules.market == true and T.db.market.staleDays == 3, "switches come along, new settings get their default")
assert(SuitYourselfDB.auctions["Realm-Alliance"].items[1].p == 5 and SuitYourselfDB.altGear["Moony - Realm"].name == "Moony")
assert(SuitYourselfDB.auctions["Realm-Alliance"] ~= TempusDB.auctions["Realm-Alliance"], "copied, so neither file changes the other")
assert(SuitYourselfDB.builds["Moony - Realm"].role == "RESTO" and SuitYourselfDB.builds["Moony - Realm"].last == "CAT", "each character keeps its build")
assert(T.Bags == Tempus.Bags, "its parts are found")
assert(Tempus.pageSections[2].key == "suityourself" and #Tempus.pages == #T.pages and Tempus.plugins.suityourself)
for _, page in ipairs(Tempus.pages) do assert(page[1] == "suityourself" and page[2].plugin == "suityourself") end
T:OpenSettings("market"); assert(Tempus.Options.opened == "market" and SuitYourselfOptionsFrame == nil, "settings open in the Tempus window")
assert(T.accent[2] == 1 and T.accentHex == "00ff00", "it takes the color picked in Tempus")

-- the view as pages of the Tempus window, which shows one page at a time
do
    local M, O = T.Market, T.GearAdvisor.Overview
    local tempusWindow = Frame("Frame", nil, UIParent)
    tempusWindow:Hide()
    local holders, pages = {}, {}
    for _, page in ipairs(Tempus.pages) do
        local key = page[2].key
        if key == "suit_character" or key == "suit_upgrades" then
            pages[key] = Frame("Frame", nil, tempusWindow)
            pages[key]:Hide()
            page[2].build({ Fill = function(_, widget, label)
                assert(label:find("Suit Yourself")); widget:SetParent(pages[key]); holders[key] = widget; widget:Refresh()
            end })
        end
    end
    local function Go(key) for k, page in pairs(pages) do if k ~= key then page:Hide() end end pages[key]:Show() end
    local character, all = holders.suit_character, holders.suit_upgrades
    assert(M.pagePanel == nil, "nothing is built until a page is looked at")
    tempusWindow:Show(); Go("suit_character"); Clean(T)
    local panel = M.pagePanel
    assert(panel:IsVisible() and panel.parent == character and M.upgradePanel == panel and O.frame:IsVisible() and SuitYourselfFrame == nil)
    assert(panel.w == 618 and panel.h == 526 and #O.frame.stats == 8, "the narrower layout")
    Go("suit_upgrades"); Clean(T)
    assert(panel.parent == all and panel.table:IsVisible() and not panel.detail:IsVisible() and not O.frame:IsVisible(), "the same panel, as the list")
    assert(T.db.market.upgradeView == "CHARACTER", "which page is open is not the window's view")
    -- a new accent repaints it at once, the chosen tab included, and does not look for upgrades again
    local function Colored(o) return o.color and table.concat(o.color, ",", 1, 3) or "" end
    local finds, find = 0, M.FindAll
    M.FindAll = function(...) finds = finds + 1 return find(...) end
    Tempus.accent[1], Tempus.accent[2], Tempus.accent[3] = 0.5, 0.25, 1
    accentChanged(); Clean(T)
    assert(Colored(panel.corner.bg) == "0.5,0.25,1" and panel.corner.bg.color[4] == 0.24 and Colored(panel.corner.text) == "0.5,0.25,1", Colored(panel.corner.bg))
    assert(panel.sources[1].key == "ALL" and panel.sources[1].bg.color[4] == 0.42 and Colored(panel.sources[1].text) == "1,1,1", "the chosen tab still stands out")
    assert(panel.sources[2].bg.color[4] == 0.12 and Colored(panel.sources[2].text) == "0.5,0.25,1")
    assert(Colored(O.frame.head) == "0.5,0.25,1" and Colored(panel.build) ~= "0.5,0.25,1", "gold parts only")
    assert(T.accentHex == "8040ff" and finds == 0)
    Go("suit_character"); accentChanged(); assert(finds == 1, "only opening the page looks for upgrades")
    Tempus.accent[1] = 1; accentChanged(); assert(finds == 1 and Colored(O.frame.head) == "1,0.25,1"); Clean(T)
    M.FindAll = find; Go("suit_upgrades")
    -- an item takes the list's place, and Back returns
    M.pinnedKey = "x"; M:ShowPane(); assert(panel.detail:IsVisible() and not panel.table:IsVisible())
    panel.back.onOnClick(); assert(panel.table:IsVisible() and not M.pinnedKey)
    -- popped out: only the window is live, and the page says so
    Go("suit_character")
    local pageView = O.frame
    panel.corner.onOnClick(); Clean(T)
    assert(SuitYourselfFrame:IsVisible() and not panel:IsVisible() and M.upgradePanel == SuitYourselfFrame and O.frame ~= pageView and #O.frame.stats == 10)
    assert(character.here:IsVisible() and character.away.text:find("own window"))
    -- closing the window brings it back to the page
    SuitYourselfFrame:Hide(); Clean(T)
    assert(panel:IsVisible() and M.upgradePanel == panel and O.frame == pageView and not character.here:IsVisible() and character.away.text == "")
    -- and so does the button on the page
    T.Command(""); assert(SuitYourselfFrame:IsVisible() and not panel:IsVisible())
    character.here.onOnClick(); assert(panel:IsVisible() and not SuitYourselfFrame:IsShown())
    -- with Tempus closed nothing is worked out in the background, and /suit is the window alone
    tempusWindow:Hide()
    local finds, find = 0, M.FindAll
    M.FindAll = function(...) finds = finds + 1 return find(...) end
    M:RefreshUpgrades(); assert(finds == 0)
    T.Command(""); assert(SuitYourselfFrame:IsVisible() and finds == 1)
    T.Command(""); assert(not SuitYourselfFrame:IsShown() and finds == 1)
    -- opened again where it was, once
    tempusWindow:Show(); assert(panel:IsVisible() and M.upgradePanel == panel and finds == 1 + 1, "worked out once: " .. finds)
    M.FindAll = find
    T.Command("page"); assert(Tempus.Options.opened == "suit_character")
    Clean(T); T.Command("")
end
assert(SuitYourselfFrame:IsShown())
-- the next login: our own settings and newer prices are kept
SuitYourselfDB.auctions["Realm-Alliance"].scanned = 500
SuitYourselfDB.auctions["Realm-Alliance"].items[1].p = 9
T.db.market.upgradeMaxGold = 99
saved = SuitYourselfDB
Client(); SuitYourselfDB, TempusDB = saved, OldTempusDB()
T = Load(); Tempus = NewTempus(); Tempus.UI = T.UI; T.Load(); Clean(T)
assert(T.db.market.upgradeMaxGold == 99 and SuitYourselfDB.auctions["Realm-Alliance"].items[1].p == 9)

-- installed alone first, Tempus added later: prices it had are used, settings are not overwritten
Client(); T = Load(); Fire("PLAYER_LOGIN"); T.db.market.upgradeMaxGold = 12
saved = SuitYourselfDB
Client(); SuitYourselfDB, TempusDB = saved, OldTempusDB()
T = Load(); Tempus = NewTempus(); Tempus.UI = T.UI; T.Load(); Clean(T)
assert(T.db.market.upgradeMaxGold == 12 and SuitYourselfDB.auctions["Realm-Alliance"].scanned == 100)

-- switched off in Tempus
Client(); T = Load(); Tempus = NewTempus(true); Tempus.UI = T.UI; T.Load(); Clean(T)
assert(not T:ModuleEnabled("market") and not T:ModuleEnabled("stattips") and #Tempus.pages > 0, "off, and still listed to turn on again")
local off = T.Market:PageHolder("CHARACTER"); T.Market:ShowOnPage(off); assert(off.away.text:find("turned off") and not T.Market.pagePanel)

-- a Tempus with its own copy: rest, touch nothing, take the data over once Tempus is updated
Client(); TempusDB = OldTempusDB()
T = Load(); Tempus = { Market = {} }
Fire("PLAYER_LOGIN")
assert(T.standDown and T.db == nil and SuitYourselfDB == nil and Said("Update Tempus"))
assert(not T:ModuleEnabled("market")); SlashCmdList.SUITYOURSELF(""); assert(SuitYourselfFrame == nil)
Fire("PLAYER_LOGOUT"); assert(SuitYourselfDB == nil)
-- broken saved data does not stop it
Client(); TempusDB, SuitYourselfDB = { profiles = "x", auctions = 5, altGear = { a = 1 } }, "bad"
T = Load(); Tempus = NewTempus(); Tempus.UI = T.UI; T.Load(); Clean(T); assert(T.db.market.upgradeSort == "VALUE")
io.write("PASS: the addon alone, with Tempus, and as an update\n")
