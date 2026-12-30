-- Suit Yourself: saved settings, start-up, and the link with Tempus.
local ADDON, T = ...
_G.SuitYourself = T

T.accent = { 1, 0.80, 0.32 }
T.accentHex = "ffcc52"
T.version = (C_AddOns and C_AddOns.GetAddOnMetadata or GetAddOnMetadata)(ADDON, "Version") or "?"

-- What Tempus adds when it is installed: its bag and bank records, professions and window skins. Asking for
-- one gives nil without Tempus, so callers check for it like for any optional part.
local FROM_TEMPUS = { Bags = true, Professions = true, Skins = true }
setmetatable(T, { __index = function(_, key)
    if FROM_TEMPUS[key] then return _G.Tempus and _G.Tempus[key] end
end })

local issecret = issecretvalue or function() return false end
T.issecret = issecret
function T.Num(v)
    return not issecret(v) and type(v) == "number" and v == v and v > -math.huge and v < math.huge
end

function T:Print(msg, ...)
    print(("|cff%sSuit Yourself|r: " .. msg):format(T.accentHex, ...))
end

-- Characters are named as in Tempus, so records made by either match.
function T:CharacterKey()
    return (UnitName("player") or "?") .. " - " .. (GetRealmName() or "?")
end

-- The last errors, for /suit errors. Only the first of a session is announced.
T.errors = {}
function T:ReportError(err)
    if #T.errors >= 20 then table.remove(T.errors, 1) end
    T.errors[#T.errors + 1] = tostring(err)
    if T.errorShown then return end
    T.errorShown = true
    T:Print("|cffff5050error:|r %s  (|cff%s/suit errors|r lists every one)", tostring(err), T.accentHex)
end

function T:Confirm(text, accept, acceptLabel)
    if not (StaticPopupDialogs and StaticPopup_Show) then return accept() end
    StaticPopupDialogs.SUITYOURSELF_CONFIRM = {
        text = text, button1 = acceptLabel or "Yes", button2 = "Cancel", OnAccept = function() accept() end,
        timeout = 0, whileDead = true, hideOnEscape = true, preferredIndex = 3,
    }
    StaticPopup_Show("SUITYOURSELF_CONFIRM")
end

-- Modules and pages -------------------------------------------------------------------------------

T.modules, T.moduleOrder, T.defaults, T.pages = {}, {}, { modules = {} }, {}

-- { label, desc, defaults (T.db[key]), OnEnable (once at login when on) }. Switching one takes a reload.
function T:NewModule(key, def)
    T.modules[key] = def
    T.moduleOrder[#T.moduleOrder + 1] = key
    T.defaults[key] = def.defaults or {}
    T.defaults.modules[key] = true
    return def
end

function T:ModuleEnabled(key)
    return T.db ~= nil and not T.switchedOff and T.db.modules[key] ~= false
end

-- A page of the settings window. With `hosted` it only exists in the Tempus window: { key, label, order, build }.
function T:RegisterPage(section, def)
    def.section = section
    T.pages[#T.pages + 1] = def
end

-- A block of the Settings page, which modules fill together. Lower `order` first.
T.settings = {}
function T:AddSettings(order, build)
    T.settings[#T.settings + 1] = { order = order, build = build }
    table.sort(T.settings, function(a, b) return a.order < b.order end)
end

-- Saved data --------------------------------------------------------------------------------------

local function Copy(src)
    if type(src) ~= "table" then return src end
    local out = {}
    for k, v in pairs(src) do out[k] = Copy(v) end
    return out
end

local function Fill(dst, src)
    for k, v in pairs(src) do
        if type(v) == "table" then
            if type(dst[k]) ~= "table" then dst[k] = {} end
            Fill(dst[k], v)
        elseif dst[k] == nil then dst[k] = v end
    end
end

-- Until Tempus 3 this was part of Tempus. `old` is what Tempus saved: prices and other characters' gear are
-- taken where they are newer than ours, settings only when we have none yet. Nothing in `old` is changed.
function T.Import(db, old, key)
    if type(old) ~= "table" then return end
    for name, newer in pairs({ auctions = "scanned", altGear = "updated" }) do
        db[name] = db[name] or {}
        for id, record in pairs(type(old[name]) == "table" and old[name] or {}) do
            local mine = db[name][id]
            if type(record) == "table" and (not mine or (tonumber(record[newer]) or 0) > (tonumber(mine[newer]) or 0)) then
                db[name][id] = Copy(record)
            end
        end
    end
    if db.settings or type(old.profiles) ~= "table" then return end
    local chars = type(old.chars) == "table" and old.chars or {}
    local profile = old.profiles[chars[key] or "Default"]
    if type(profile) ~= "table" then return end
    db.settings = { modules = {} }
    for _, module in ipairs({ "market", "gearjudge", "stattips" }) do
        db.settings[module] = Copy(profile[module])
        if type(profile.modules) == "table" then db.settings.modules[module] = profile.modules[module] end
    end
    -- The build was saved per Tempus profile, and is saved per character here.
    db.builds = db.builds or {}
    local function Build(name)
        local market = type(old.profiles[name]) == "table" and old.profiles[name].market
        return type(market) == "table" and { role = market.gearRole, last = market.gearRoleLast } or nil
    end
    db.builds[key] = Build(chars[key] or "Default")
    for char, name in pairs(chars) do db.builds[char] = db.builds[char] or Build(name) end
end

-- Start -------------------------------------------------------------------------------------------

-- Tempus came with all of this built in before version 3. Running both would double every tooltip line.
local function BuiltIntoTempus()
    local tempus = _G.Tempus
    return type(tempus) == "table" and tempus.Market ~= nil and tempus.Market ~= T.Market
end

local PLUGIN = "suityourself"

-- Our pages in the Tempus settings window. They are written for the page methods both windows share.
local function JoinTempus(tempus)
    T.UI = tempus.UI
    -- The gold of the Royal settings, or the accent picked in Tempus. Changed in place, before anything is drawn.
    local c = tempus.UI.royal and { 0.94, 0.72, 0.43 } or tempus.accent
    T.accent[1], T.accent[2], T.accent[3] = c[1], c[2], c[3]
    T.accentHex = ("%02x%02x%02x"):format(c[1] * 255 + 0.5, c[2] * 255 + 0.5, c[3] * 255 + 0.5)
    for i, section in ipairs(tempus.pageSections) do
        if section.key == "buffs" then
            table.insert(tempus.pageSections, i, { key = PLUGIN, label = "Suit Yourself" })
            break
        end
    end
    tempus:RegisterPlugin(PLUGIN, { label = "Suit Yourself",
        desc = "Gear upgrades, auction prices, gear scores and stat tooltips. Turning it off takes full effect after a reload." })
    for _, def in ipairs(T.pages) do
        tempus:RegisterPage(PLUGIN, { key = def.key, label = def.label, order = def.order, build = def.build, plugin = PLUGIN })
    end
    T.hosted = true
end

-- Runs once at login. Tempus calls it as soon as its own settings are ready, so its switch for this addon is
-- known; without Tempus our own login event does.
function T.Load()
    if T.loaded then return end
    T.loaded = true
    if BuiltIntoTempus() then
        T.standDown = true
        T:Print("this version of Tempus has its own Gear Advisor, so Suit Yourself is resting. Update Tempus to use them together.")
        return
    end
    SuitYourselfDB = type(SuitYourselfDB) == "table" and SuitYourselfDB or {}
    local db, key, tempus = SuitYourselfDB, T:CharacterKey(), _G.Tempus
    T.Import(db, TempusDB, key)
    db.settings = db.settings or {}
    Fill(db.settings, T.defaults)
    T.db = db.settings
    db.builds = db.builds or {}
    local build = db.builds[key] or {}
    T.db.market.gearRole, T.db.market.gearRoleLast = build.role or "AUTO", build.last or false
    if type(tempus) == "table" and tempus.usesSuitYourself then
        T.switchedOff = not tempus:PluginEnabled(PLUGIN)
        JoinTempus(tempus)
    end
    for _, name in ipairs(T.moduleOrder) do
        local module = T.modules[name]
        if module.OnEnable and T:ModuleEnabled(name) then
            local ok, err = pcall(module.OnEnable)
            if not ok then T:ReportError(err) end
        end
    end
end

local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_LOGIN")
events:RegisterEvent("PLAYER_LOGOUT")
events:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_LOGIN" then
        if not (_G.Tempus and _G.Tempus.usesSuitYourself) then T.Load() end
    elseif T.db then
        -- The settings are shared by every character; the build is this one's own.
        SuitYourselfDB.builds[T:CharacterKey()] = { role = T.db.market.gearRole, last = T.db.market.gearRoleLast }
    end
end)
