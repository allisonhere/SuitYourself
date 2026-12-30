local _, T = ...

-- With Tempus, the character and the list are pages of its window; without it they are in a window of their own.
T:RegisterPage("suityourself", { key = "suit_character", label = "Character", order = 1, hosted = true, build = function(p)
    p:Fill(T.Market:PageHolder("CHARACTER"), "Suit Yourself: your character, gear slots and next upgrades, stats before and after")
end })
T:RegisterPage("suityourself", { key = "suit_upgrades", label = "All upgrades", order = 2, hosted = true, build = function(p)
    p:Fill(T.Market:PageHolder("LIST"), "Suit Yourself: every gear upgrade found, auction house, crafted and owned")
end })

T:RegisterPage("suityourself", { key = "gearadvisor", label = "Settings", order = 4, build = function(p)
    for _, block in ipairs(T.settings) do block.build(p) end
end })

T:AddSettings(10, function(p)
    local cfg = function() return T.db.market end
    p:Section("Suit Yourself", "The Suit Yourself button in the top-left corner of the auction house window, or /suit from anywhere, lists the best gear deals from your last scan: items above what you wear in that slot, that you can equip, ranked by how much your stats improve for the price, so a nearly free +1 does not top the list and gear with the wrong stats for your class is left out. It also lists gear your professions can make and gear you already own.")
    p:Add(T.UI.W.Button("Open Suit Yourself", function() T.Market:ToggleUpgrades() end, "Opens the list from your last scan. It works anywhere; you do not need the auction house open. Drag it to move it. Also /suit.", 200))
    -- A column heading clicked twice saves the sort with its direction (BIGGEST_REV); the list names the sort alone.
    p:Add(T.UI.W.Dropdown("Rank upgrades by", { { "VALUE", "Best value (stats for the price)" }, { "BIGGEST", "Biggest upgrade" }, { "GAIN", "Most item levels" }, { "CHEAPEST", "Cheapest first" }, { "NAME", "Name" }, { "LEGACY", "Item levels per gold (old method, no stat check)" } },
        function() return (T.Market.SortBase(cfg().upgradeSort)) end, function(v) cfg().upgradeSort = v end))
    local _, class = UnitClass("player")
    local roles = T.GearAdvisor and T.GearAdvisor.Scoring and T.GearAdvisor.Scoring.RoleList(class)
    if roles then
        p:Dropdown(cfg, "gearRole", "Score gear as", roles, "Which build to judge gear for. For a Druid, Automatic follows your shapeshift form (Cat Form scores as Cat) and remembers the last one; for other classes it is a guess, so pick yours. The weights are community estimates from GearQuest Forever, shown as estimates.")
    end
    p:Slider(cfg, "planGold", "Budget plan gold (0 = all I carry)", 0, 5000, 10, function(v) return v == 0 and "All my gold" or (v .. "g") end, "How much gold the budget plan may spend.")
    p:Add(T.UI.W.Button("Show budget plan", function() T.Market:PrintPlan() end, "Prints the best set of gear to buy for that gold, from your last scan, in chat. Nothing is bought. Also /suit plan 50.", 200))
    p:Slider(cfg, "upgradeMinGain", "Minimum item level gain", 1, 30, 1, function(v) return "+" .. v end)
    p:Slider(cfg, "upgradeMaxGold", "Maximum price (gold, 0 = no limit)", 0, 1000, 5, function(v) return v == 0 and "No limit" or (v .. "g") end, "Hides upgrades that cost more than this per item. You can also type a price in the Suit Yourself window.")
    p:Check(cfg, "upgradeAffordable", "Only show gear I can afford")
    p:Check(cfg, "upgradeUseAHFilters", "Use the auction house filters", "The list follows the rarity and level range set in the auction house search filter, once you have opened the auction house this session.")
end)

T:AddSettings(50, function(p)
    p:Section("Gear Report", "Help improve Suit Yourself by sending the author a short report from your character: your class and level, your talent points and tree, and the stat names on your gear. A notice explains what the report holds. If you continue, a window shows the report as text: copy it and paste it into a new issue on the Tempus GitHub page, using the link in the window. Nothing is sent from the game.")
    p:Add(T.UI.W.Button("Share my gear data", function() T:StartGearReport() end, "Shows what the report contains. If you continue, it opens as text to copy and paste on the Tempus GitHub page.", 200))
end)

T:RegisterPage("suityourself", { key = "market", label = "Prices and scan", order = 3, build = function(p)
    local cfg = function() return T.db.market end
    p:Section("Auction values", "Shows the lowest buyout from Suit Yourself's own auction house scan on item tooltips, including stack estimates in Tempus bags. Prices are shared by all your characters on the realm. Listing prices are estimates, not completed sales.")
    p:Check(cfg, "tooltips", "Show auction estimates on item tooltips")
    p:Slider(cfg, "staleDays", "Mark prices stale after", 1, 14, 1, function(v) return v .. " days" end)
    p:Section("Scanning", "Open the auction house and click Scan prices in the top-left corner of its window, or the button below. A scan reads every listing in one request and keeps the lowest buyout per item. The game allows one full scan about every 15 minutes.")
    p:Check(cfg, "autoScan", "Scan automatically when I open the auction house")
    p:Add(T.UI.W.Button("Scan auction house", function() T.Market:StartScan() end, "Reads the whole auction house once. Does not buy, sell or post anything.", 200))
    p:Paragraph("Items with no scan data show 'No scanned price'; older prices are marked stale. Re-hover an item after a scan to see its updated estimate.")
end})
