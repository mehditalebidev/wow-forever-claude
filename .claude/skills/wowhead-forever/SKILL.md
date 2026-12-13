---
name: wowhead-forever
description: How to get current, correct World of Warcraft Forever (WoW Forever / "wowf", patch 1.60.x) information from Wowhead. Use for any WoW Forever question about classes, specs, talents, rotations, gear/BiS, quests, items, NPCs, dungeons, zones, professions, camping, legacy perks, hotfixes or news. Covers URL patterns, which guide pages exist, how to read the talent calculator, how to check freshness, and traps (Classic/Retail pages that look the same).
---

# Wowhead for WoW Forever

Wowhead is the source of truth for WoW Forever. WoW Forever is a new Blizzard game mode
(product `wowf`, patch 1.60.x, client Interface 16001). It is **not** Classic Era and **not** Retail.
Many talents, abilities, dungeons, zones and systems are new or changed. Do not answer from memory
about Classic. Always read the `/forever/` page first.

## Rules

1. Use only URLs under `https://www.wowhead.com/forever/...`. A URL without `/forever/` is Retail.
   `/classic/`, `/tbc/`, `/mop-classic/` are other games. Do not mix them.
2. Read the "Updated: YYYY/MM/DD" line of each guide and the post age of each news item.
   Tell the user the date when the data is important (talents, BiS, drop rates).
3. Check `/forever/news` and the blue tracker for hotfixes newer than the guide.
   Hotfixes change things fast (example: 2026-11-20 hotfix cut the dungeon lockout from 10 to 5 per hour).
4. Give links to the Wowhead pages you used.
5. If Wowhead has no data, say so. Then use the in-game addon data (Polestar Codex, Questie) as the second source.

## How to read pages

Use a real browser. Wowhead loads content with JavaScript, so a plain HTTP fetch often returns little text.
- Claude desktop app: the built-in browser (`mcp__Claude_Browser__*`). The steps below use its names.
- T3 Code: the `mcp__t3-code__preview_*` tools (`preview_open`, `preview_navigate`, `preview_snapshot`,
  `preview_evaluate` for the JS snippets). Close the tab when done.
- No browser tools: say so, then try WebFetch on the `/forever/` URL as a last resort.

1. Open: `preview_start` with the URL (first time) or `navigate`.
2. If a cookie banner shows, click "Reject All" (privacy default).
3. Read text: `get_page_text`, or `javascript_tool` with
   `(document.querySelector('main')||document.body).innerText.slice(0,9000)`.
4. List links of a section:
   `[...new Set([...document.querySelectorAll('a[href]')].map(a=>a.href.split('#')[0]).filter(h=>/forever\/guide\/classes\/warrior/.test(h)))]`
5. Search: `https://www.wowhead.com/forever/search?q=<words>`.

## URL patterns (verified 2026-11-21)

| What | URL |
|---|---|
| Home, news feed | `/forever`, `/forever/news`, `/forever/blue-tracker` |
| Hotfixes / changes | `/forever/changes`, news posts titled "WoW: Forever Hotfixes - <date>" |
| All guides | `/forever/guides`, `/forever/guides/classes`, `/forever/guides/leveling`, `/forever/guides/dungeons` |
| Class spec guides | `/forever/guide/classes/<class>/<spec>/<page>` |
| Database entries | `/forever/item=<id>`, `/forever/quest=<id>`, `/forever/npc=<id>`, `/forever/spell=<id>`, `/forever/zone=<id>`, `/forever/object=<id>` |
| Talent calculator | `/forever/talent-calc/<class>/<build-code>` |
| Tools | `/forever/legacy-calculator`, `/forever/max-level-planner`, `/forever/latest-additions` |
| Dungeons overview (levels) | `/forever/guide/dungeons-overview-locations-details` |
| Every dungeon quest | `/forever/guide/dungeons/every-dungeon-quest-location` |
| Systems | `/forever/guide/camping-overview-unlock-rewards`, `/forever/guide/legacy-system-overview-rewards`, `/forever/guide/professions/overview`, `/forever/guide/skyborne-race-overview`, `/forever/guide/zones-maps-locations-rewards` |

Protection Warrior pages (`/forever/guide/classes/warrior/protection/...`):
`overview-pve-tank`, `tank-leveling-tips`, `talent-builds-pve-tank`, `rotation-cooldowns-pve-tank`,
`stat-priority-pve-tank`, `enchants-consumables-pve-tank`, `bis-gear`, `tank-abilities`.
Arms and Fury use the same layout (`arms/...`, `fury/dps-leveling-tips`, `.../bis-gear`).

## Talent calculator

Guide pages embed builds. Get the build codes from the page HTML:

```js
[...new Set(document.documentElement.innerHTML.match(/talent-calc\/warrior\/[A-Za-z0-9_\-\/]+/g)||[])]
```

The code is `<prefix><arms>-<fury>-<prot>_t0/<order>`. Open
`/forever/talent-calc/warrior/<code>` and read the talents with points:

```js
[...document.querySelectorAll('.ctc-tree-talents')].map(t=>[...t.querySelectorAll('.ctc-tree-talent')]
 .map(x=>{const a=x.querySelector('a[href]');const p=x.querySelector('.ctc-tree-talent-points');
  return (a?a.href.split('/').pop().split('?')[0]:'?')+' '+(p?p.textContent:'')+' r'+x.dataset.row+'c'+x.dataset.col})
 .filter(s=>!/ 0\//.test(s)).join(' | '))
```

Row `r0` is the top tier. Each row needs 5 more points in that tree (Classic rule).
The "Talented" legacy perk can give talent points before level 10 (rank 5 = from level 5).
So the point count at a level can be higher than `level - 9`. Ask the user or check in game.

## Traps

- Rate limit: about 30 quick `fetch('/forever/item=...')` calls in a row made Wowhead answer with a
  "Human Verification" page (HTTP 405, AWS WAF). Fetch at most ~15 items per question, with pauses.
  Never try to solve or bypass the check. Tell the user and use local data instead.
- There is no local source of vendor SELL prices (Auctionator's `AUCTIONATOR_VENDOR_PRICE_CACHE` holds
  vendor BUY prices). Sell prices come from Wowhead tooltips ("Sell Price") or in game from `GetItemInfo`.

- Wowhead "Classic" warrior pages have different talents (for example no Forever "Master of Defense" or
  Forever "Victory Rush" changes). Never use them for Forever.
- Many guide pages have a second, capitalized URL (`/Protection/Tank-leveling-tips`). It is the same page.
- Guide text before launch can say "we don't know yet". Prefer news and hotfix posts for newer facts.
