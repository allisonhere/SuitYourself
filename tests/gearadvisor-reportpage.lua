-- The gear data report notice, and the Gear Report page that carries its button.
local confirmed, shown = nil, nil
local T = { Confirm = function(_, text, accept, label) confirmed = { text = text, accept = accept, label = label } end,
    ShowReport = function() shown = true end }
assert(loadfile("Modules/GearAdvisor/Pages.lua"))("SuitYourself", T)
T:StartGearReport()
assert(confirmed and confirmed.text:find("no character, realm, account", 1, true) and confirmed.text:find("Nothing is sent from the game", 1, true)
    and confirmed.text:find("anyone can read it", 1, true) and confirmed.label == "Show my report")
assert(shown == nil, "nothing opens until the notice is accepted")
confirmed.accept()
assert(shown, "accepting opens the report to copy")
assert(T.GEAR_REPORT_URL:find("^https://github%.com/allisonhere/SuitYourself/issues/new"), "the link is a new issue on this addon's page")

-- The Settings page is made of blocks, and leads with the button that opens the window.
local page
local P = { module = nil }
local order = {}
local registered = {}
local pageT = { RegisterPage = function(_, cat, def) page = { cat = cat, def = def }; registered[def.key] = page end,
    settings = {}, AddSettings = function(self, o, build) self.settings[#self.settings + 1] = { order = o, build = build } end, StartGearReport = function() confirmed = "noticed" end,
    db = { market = {} }, UI = { W = { Button = function(label, fn) return { kind = "button", label = label, fn = fn } end,
        Dropdown = function(label, items, get, set) return { kind = "dropdown", label = label, items = items, get = get, set = set } end } },
    Num = function(v) return type(v) == "number" end, GearAdvisor = {} }
local p = setmetatable({}, { __index = function() return function() end end })
p.Section = function(_, title) order[#order + 1] = "section:" .. title end
UnitClass = function() return "Warlock", "WARLOCK" end
Enum = {}
local ok, err = pcall(function() assert(loadfile("Modules/Market/Pages.lua"))("SuitYourself", pageT) end)
assert(ok, err)
local ga = registered.gearadvisor
assert(ga.def.label == "Settings" and registered.market.def.label == "Prices and scan" and registered.market.def.order < ga.def.order)
assert(registered.suit_character.def.hosted and registered.suit_upgrades.def.hosted and not ga.def.hosted, "the view is a page only inside Tempus")
local opened
pageT.Market = { ToggleUpgrades = function() opened = true end }
local widgets = {}
p.Add = function(_, w) order[#order + 1] = "add:" .. (w.label or "?"); widgets[w.label or "?"] = w; if w.label == "Open Suit Yourself" then p.open = w end; if w.label == "Share my gear data" then p.button = w end end
ga.def.build(p)
assert(order[1] == "section:Suit Yourself" and order[2] == "add:Open Suit Yourself", table.concat(order, ", "))
p.open.fn()
assert(opened, "the button opens the Suit Yourself window")
confirmed = nil
p.button.fn()
assert(confirmed == "noticed", "the report button shows the notice first")
-- "Rank upgrades by" names the sort even after a column heading flipped its direction.
pageT.Style = {}
assert(loadfile("Modules/GearAdvisor/EquipRules.lua"))("SuitYourself", pageT)
assert(loadfile("Modules/Market/Upgrades.lua"))("SuitYourself", pageT)
local rank = widgets["Rank upgrades by"]
local function shown()
    local v = rank.get()
    for _, item in ipairs(rank.items) do if item[1] == v then return item[2] end end
    return tostring(v)          -- what the dropdown falls back to
end
pageT.db.market.upgradeSort = "BIGGEST_REV"
assert(shown() == "Biggest upgrade", shown())
pageT.db.market.upgradeSort = "CHEAPEST_REV"
assert(shown() == "Cheapest first", shown())
pageT.db.market.upgradeSort = nil
assert(shown() == "Best value (stats for the price)", shown())
rank.set("NAME")
assert(pageT.db.market.upgradeSort == "NAME" and shown() == "Name", "picking one saves it")
print("PASS: the settings page opens the window, and shares a report behind a notice")
