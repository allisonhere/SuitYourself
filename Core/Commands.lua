-- /suit, and the same commands for Tempus (/tempus gear, /tempus judge and so on come here).
local _, T = ...

local HELP = {
    { "", "open Suit Yourself, your next upgrades from the last auction scan (works anywhere)" },
    { "settings", "open the settings" },
    { "scan", "scan the auction house (open it first)" },
    { "plan [gold]", "list the best set of gear to buy for that much gold" },
    { "judge [party|raid|guild] <item>", "score an item for your build, or ask your group how much it helps each member (also: judge alts)" },
    { "report", "share your gear data to help improve the scores" },
}

local function Lines(fn)
    for _, line in ipairs(fn()) do T:Print("%s", line) end
end

local COMMANDS = {
    -- The page in the Tempus window (/tempus gear), or the window without Tempus.
    page = function() if T.hosted then T:OpenSettings("suit_character") else T.Market:ToggleUpgrades() end end,
    settings = function() T:OpenSettings() end,
    scan = function() T.Market:StartScan() end,
    plan = function(rest) T.Market:PrintPlan(tonumber(rest)) end,
    report = function() T:StartGearReport() end,
    errors = function()
        if #T.errors == 0 then T:Print("no errors this session.") end
        for _, err in ipairs(T.errors) do T:Print("%s", (err:gsub("|", "||"))) end
    end,
    help = function()
        T:Print("commands:")
        for _, row in ipairs(HELP) do T:Print("  |cff%s/suit|r %s  %s", T.accentHex, row[1], row[2]) end
    end,
    -- For adding real game data (docs/gear-advisor-data.md).
    probe = function() Lines(T.Market.GearProbe) end,
    stats = function() Lines(T.Market.GearStats) end,
    sig = function() Lines(T.Market.GearSig) end,
    tree = function() Lines(T.Market.GearTree) end,
}
COMMANDS.options, COMMANDS.config = COMMANDS.settings, COMMANDS.settings

function T.Command(text)
    if not T.db then
        T:Print(T.standDown and "resting: this version of Tempus has its own Gear Advisor. Update Tempus to use them together."
            or "still loading; try again in a moment.")
        return
    end
    local word, rest = (text or ""):match("^%s*(%S*)%s*(.-)%s*$")
    word = word:lower()
    if word == "" or word == "plan" or word == "scan" then
        if not T:ModuleEnabled("market") then T:Print("turn on Auction values in the settings to use this.") return end
        if word == "" then T.Market:ToggleUpgrades() return end
    elseif word == "judge" then
        if T:ModuleEnabled("gearjudge") then T.GearAdvisor.Module.Command(rest)
        else T:Print("turn on Gear scores in the settings to use this.") end
        return
    end
    local run = COMMANDS[word] or COMMANDS.help
    run(rest)
end

SLASH_SUITYOURSELF1, SLASH_SUITYOURSELF2 = "/suit", "/suityourself"
SlashCmdList.SUITYOURSELF = T.Command
