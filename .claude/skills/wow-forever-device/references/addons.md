# Installed addons (checked 2026-11-21)

Folder: `~/Games/Wow-Forever/World of Warcraft/_forever_/Interface/AddOns/`.
Per-character on/off state: `WTF/Account/<ACCOUNT>/<realm id>/<Name>-<Realm>/AddOns.txt`.
Run `scripts/wow-status.sh` for the current state. Versions below are from the `.toc` files.

## Status on the main character

Run `scripts/wow-status.sh` and read the enabled/disabled list. CAUTION: if an addon core is disabled but its
modules are enabled, the modules do not load. Ask the user if this is on purpose before you advise a module.

## Leveling and navigation

| Addon | Version | What it does | Commands | Saved data |
|---|---|---|---|---|
| **Polestar** (+ `_Guides*`, `_Nav*`, `_QuestDB`, `_ItemDB`, `_Codex`, `_Looks`, `_Options`, `_Experimental`, `_Arcade`) | 0.4.1.1 | Main leveling guide made for WoW Forever. Step guide panel, waypoint arrow, quest markers, gear advice, class quest and dungeon pickup prompts, profession/reputation guides, XP pace ("On pace for level X by step Y"). Guide ids look like `forever/alliance/06-wetlands`, `forever/class/warrior/haggards-weapons`. Mode is `mix` (quests + dungeons). | `/polestar`, `/ps`, `/pole`, `/way x y` | `SavedVariables/Polestar.lua` (`PolestarCharDB`: `guide`, `guideEnds`, `pins`, `qol.xp`, `flags.fp`, `dungeonToastSeen`) |
| **ShortestPathForever** | 1.43.10 | Fastest route to any place: walking, flight paths, boats, zeppelins, portals, with live departure times. Polestar uses it for routes. | `/path`, `/shortestpath`, `/spfnear` | `ShortestPathForever.lua` (`bind` = hearthstone, `taxi` = known flight points) |
| **Questie** (+ QuestieDB 1.1.3, QuestieTrace 1.13.0) | 12.11.1 | Quest givers, objectives and turn-ins on the map and minimap. | Minimap button, options in Interface menu | `Questie.lua` |
| **ForeverLevelingBiS** | v1.4.4 | Best gear from quests, dungeons and crafting for race, class, spec and level. Use it after the switch to Protection to see tank upgrades. CurseForge project 1719370. | `/bis`, `/flbis` | `ForeverLevelingBiS.lua` |
| RXPGuides | v4.11.30 | RestedXP guides. Disabled. | - | `RXPGuides.lua` (old) |

## UI

| Addon | Version | What it does | Commands |
|---|---|---|---|
| **EllesmereUI** suite (ActionBars, UnitFrames, Nameplates, RaidFrames, ResourceBars, CooldownManager, Bags, Chat, Minimap, QuestTracker, QoL, Quickdraw, DataBars, DamageMeters, AuraBuffReminders, GroupFinder, Friends, MythicTimer, BlizzardSkin, **ForeverEssentials**) | 9.9.1 | Full UI replacement. ForeverEssentials adds WoW Forever tools. CurseForge project 1477613. Core is disabled now. | `/eui`, `/ee`, `/unlock` (move frames), `/euimacros`, `/euitm`, `/rl` |
| BasicMinimap (+ Options) | v12.1.6 | Simple minimap settings. Only Options is listed as enabled. | `/bmm` |

## Combat and group

| Addon | Version | What it does | Commands |
|---|---|---|---|
| **DBM** (Core, GUI, StatusBarTimers, VPVEM voice pack, Party-Forever, Party-Vanilla, and many other modules) | 12.1.23 | Boss timers and warnings. `DBM-Party-Forever` has the new Forever dungeons. | `/dbm`, `/pull`, `/range` |
| **Details!** (+ TinyThreat, Vanguard, RaidCheck, EncounterDetails, Compare2, Streamer) | 2026-11-09 build | Damage/threat meter. **TinyThreat** shows group threat (useful for a tank). **Vanguard** shows tank health/debuffs. Core disabled now. | `/details` |

## Economy

| Addon | Version | What it does | Commands |
|---|---|---|---|
| **Auctionator** | 349 | Fast auction house search, buy and sell. | `/atr` |

## Links

- Polestar: https://github.com/fitzforge/polestar
- ShortestPathForever: https://github.com/cjber/shortest-path-forever
- ForeverLevelingBiS: https://www.curseforge.com/wow/addons (project 1719370)
- EllesmereUI: CurseForge project 1477613
- Questie: CurseForge project 334372
- DBM: https://deadlybossmods.com
- Details: CurseForge project 61284
- Auctionator: https://www.curseforge.com/wow/addons/auctionator
- BasicMinimap: https://github.com/funkydude/BasicMinimap
