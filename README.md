# Suit Yourself

Gear upgrades for Warcraft Forever, picked for your build. It scans the auction house, scores gear by the stats your build cares about, and shows your character with the slots to upgrade next and your stats before and after.

It works alone. With [Tempus](https://github.com/allisonhere/Tempus) installed, the character, the list of upgrades and the settings are pages of the Tempus window, in its colors, and it also looks at your bank, your other characters' bags and what your professions can make.

## Use

1. Open the auction house and click **Scan prices** in the top-left corner of its window.
2. Type `/suit` anywhere to open Suit Yourself.
3. Hover a slot to see your stats now and after the swap. Click it to list every upgrade for that slot, by best value, cheapest or biggest gain. Hover an item to see it on your character.

In the Tempus window, **Pop out** opens the same view in a window of its own, for use beside the auction house. `/suit` opens that window directly, and `/tempus gear` opens the page. The view is in one place at a time: closing the window brings it back to the page.

| Command | What it does |
|---|---|
| `/suit` | Open Suit Yourself |
| `/suit settings` | Open the settings |
| `/suit scan` | Scan the auction house (open it first) |
| `/suit plan [gold]` | List the best set of gear to buy for that much gold. Nothing is bought |
| `/suit judge [party\|raid\|guild] <item>` | Score an item for your build, or ask your group how much it helps each member |
| `/suit judge alts` | List your other characters whose gear is saved |
| `/suit report` | Share your gear data to help improve the scores |

Item tooltips and loot rolls show how much an item improves your character, the best quest reward is marked, and stat tooltips explain what an item's stats do for you. Each part can be turned off in the settings.

The stat weights are community estimates (GearQuest Forever, through Pawn Forever), so treat scores as a guide.

## For developers

- `docs/gear-judge-api.md`: `SuitYourselfAPI`, for other addons (also available as `TempusGearAdvisorAPI`, its old name).
- `docs/gear-advisor-data.md`: adding real game data to the weights.
- `tools/check.sh` runs every check.
- Tempus 3 and later loads this addon first and calls `SuitYourself.Load()` at login. An older Tempus has these features built in, so Suit Yourself rests until Tempus is updated.
