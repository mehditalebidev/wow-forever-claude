---
name: wow-forever-device
description: Read the user's local WoW Forever install on this Omarchy/Hyprland PC - character level, active Polestar guide, flight points, hearthstone, enabled addons, addon settings - and take a screenshot of the running game (workspace 3). Use whenever a WoW Forever answer depends on the user's real character, addons, UI or what is on screen now. Also holds the reference notes for each installed addon and the character notes file.
---

# WoW Forever on this PC

## Paths

| What | Path |
|---|---|
| Game root | `~/Games/Wow-Forever/World of Warcraft/_forever_/` |
| Addons | `.../_forever_/Interface/AddOns/` |
| Account data | `.../_forever_/WTF/Account/<ACCOUNT>/` (set `WOW_ACCOUNT`, default: the first folder) |
| Character data | `.../WTF/Account/<ACCOUNT>/<realm id>/<Name>-<Realm>/` (`AddOns.txt`, `SavedVariables/*.lua`, `macros-cache.txt`, `bindings-cache.wtf`) |
| Global config | `.../_forever_/WTF/Config.wtf` (portal EU, enUS) |
| Build info | `~/Games/Wow-Forever/World of Warcraft/.build.info` (product `wowf`, version 1.60.1.x) |

Characters: set `WOW_CHARACTER` to your main character as `Name-Realm`. Write your character facts in
`references/character.md` (copy `references/character-example.md`).

## Safety

- Only read game files. Do not edit `WTF/` or `SavedVariables` while the game runs. The game overwrites them at logout.
- Do not install, remove or change addons without the user's yes.
- Do not automate gameplay or send input to the game. Screenshots only.

## Scripts

1. Character status (level, XP, active guide, flight points, addons):
   ```bash
   .claude/skills/wow-forever-device/scripts/wow-status.sh [Name-Realm]
   ```
   CAUTION: SavedVariables are written only at logout or `/reload`. Show the "written" time.
   For live data, ask the user to type `/reload`, or take a screenshot.

2. Quests (from Questie history + Polestar's Forever quest database):
   ```bash
   S=.claude/skills/wow-forever-device/scripts/wow-quests.sh
   $S open                 # quests in the log: level, zone, Wowhead link
   $S history 30           # last 30 accept/complete/abandon/level-up events with time
   $S find "Dun Modr"      # search quest names; shows DONE / OPEN
   $S id 472               # raw DB record (start/finish NPC ids, objectives, prerequisites) + status
   $S done                 # all completed quests
   ```
   Second character: add `"Name Realm"` as the last argument (for `open`/`done`, as the 2nd).
   Then use Wowhead (`/forever/quest=<id>`) for steps, coordinates and rewards.
   Other data in `WTF/Account/<ACCOUNT>/SavedVariables/Polestar.lua` (account part): gold (`money`, copper),
   profession skills (`profs`: 185 Cooking, 186 Mining, 393 Skinning, 356 Fishing, 165 Leatherworking), rares seen.

3. Auction house prices (Auctionator scan data + Polestar item stats):
   ```bash
   .claude/skills/wow-forever-device/scripts/wow-ah-prices.sh 13079 7787        # by item id
   .claude/skills/wow-forever-device/scripts/wow-ah-prices.sh slot 14 4 6 26 33  # shields, req level 26-33
   ```
   CAUTION: prices are from the user's last full AH scan (show the "seen" date). Random-enchant greens
   ("of the Bear" etc.) share one item id, so the price is the cheapest suffix. Get names and true Forever
   stats from Wowhead: in a wowhead.com tab, `fetch('/forever/item=<id>')` and read the `<title>` and tooltip.

   Market report (price trends from Auctionator scan history; read only). Use this only when the user asks about
   prices or when to sell loot:
   ```bash
   python3 -I .claude/skills/wow-forever-device/scripts/wow-market.py            # default rules
   python3 -I .claude/skills/wow-forever-device/scripts/wow-market.py --min-profit 500 --min-qty 50 \
       --max-ratio 0.7 --top 40 --json out.json                                     # money in copper
   ```
   Labels: DIP = clean (buy candidate). FLOOD = supply > 2x usual (price may stay low). FALLING = price
   trend down (usual price too high). FEW = < 10 for sale now. Recommend DIP rows only. Needs regular
   Auctionator full scans (history). Item names come from Polestar_Codex/Items*.lua.

4. Screenshot of the game:
   ```bash
   .claude/skills/wow-forever-device/scripts/wow-screenshot.sh /tmp/wow.png
   magick /tmp/wow.png -resize 50% -quality 80 /tmp/wow-small.jpg
   ```
   Then `Read` the small JPG. The game runs full screen on workspace 3 of one monitor (2048x1152).
   If the user is on another workspace, the script switches to the game for about 3 seconds and switches back.
   Hyprland on this PC uses the Lua dispatcher: `hyprctl dispatch "hl.dsp.focus({ workspace = 3 })"`.
   Tell the user before the first screenshot of a session, because the screen flips for a moment.
   Useful screen areas: Polestar guide panel (right, middle), unit frames with level (center),
   action bars (bottom), chat (right top), minimap (left bottom).

## References

- `references/addons.md` - what each installed addon does, what data it stores, links.
- `references/character.md` - notes about the main character (spec, plan, gear goals). Update it
  when the user tells you new facts (level, spec, professions, decisions). Put the date on each change.
