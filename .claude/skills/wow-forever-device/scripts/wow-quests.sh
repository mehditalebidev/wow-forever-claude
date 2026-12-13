#!/usr/bin/env bash
# Quest data of a WoW Forever character from Questie's saved history + Polestar's quest database.
# IMPORTANT: written only at logout or /reload. The "open" list = accepted, not completed, not abandoned.
# Usage: wow-quests.sh [open|done|history N|find TEXT|id QUESTID] ["Name Realm"]
#   open (default)  quests in the log now, with level and zone id
#   done            count + list of completed quest ids with names
#   history N       last N quest/level events with time
#   find TEXT       search quest names in the Forever quest DB, mark done/open
#   id QUESTID      full DB record of one quest + its status
G="${WOW_GAME_DIR:-$HOME/Games/Wow-Forever/World of Warcraft/_forever_}"
ACC="${WOW_ACCOUNT:-$(basename "$(ls -d "$G"/WTF/Account/*#* 2>/dev/null | head -1)")}"
CHAR="${WOW_CHARACTER:-Name-Realm}"
exec python3 -I - "$G" "${1:-open}" "${2:-}" "${3:-${CHAR/-/ }}" "$ACC" <<'PY'
import re, sys, os, datetime
G, cmd, arg, char, acc = sys.argv[1:6]
if cmd in ("open","done") and arg: char = arg
sv = G + "/WTF/Account/" + acc + "/SavedVariables/Questie.lua"
t = open(sv, errors="replace").read()
def blk(s, i):
    d=1; j=i
    while d:
        c=s[j]
        if c=='"': j=s.index('"', j+1)
        elif c=='{': d+=1
        elif c=='}': d-=1
        j+=1
    return s[i:j-1]
# character sections start with ["Name Realm"] = { ; take the region up to the next character key
keys=[(m.group(1), m.end()) for m in re.finditer(r'\n\["([^"]+)"\] = \{', t)]
start=[e for k,e in keys if k==char]
if not start: sys.exit(f"Character '{char}' not in Questie data")
rest=t[start[0]:]
nxt=[e for k,e in keys if e>start[0] and k!=char and re.match(r'^[A-Z][a-z]+ [A-Z][a-z]+$',k) and k not in ("Trade Goods","Spirit Healer","Class Trainer","Pet Food","Stable Master")]
region=t[start[0]: (nxt[0] if nxt else len(t))]
def table(name):
    m=re.search(r'\["%s"\] = \{'%name, region); return blk(region, m.end()) if m else ""
journey=[dict(re.findall(r'\["(\w+)"\] = "?([^",]*)"?,', e)) for e in re.findall(r'\{([^{}]*)\}', table("journey"))]
done={int(x) for x in re.findall(r'\[(\d+)\] = true', table("complete"))}
db={}
for line in open(G+"/Interface/AddOns/Polestar_QuestDB/Quests.lua", errors="replace"):
    m=re.match(r'^(\d+)\t(.*)', line)
    if m: db[int(m.group(1))]=m.group(2).rstrip()
ZONES={1411:"Durotar",1412:"Mulgore",1413:"The Barrens",1415:"Eastern Kingdoms",1416:"Alterac Mts",1417:"Arathi Highlands",1418:"Badlands",1419:"Blasted Lands",1420:"Tirisfal",1421:"Silverpine",1422:"W Plaguelands",1423:"E Plaguelands",1424:"Hillsbrad",1425:"Hinterlands",1426:"Dun Morogh",1427:"Searing Gorge",1428:"Burning Steppes",1429:"Elwynn",1430:"Deadwind Pass",1431:"Duskwood",1432:"Loch Modan",1433:"Redridge",1434:"Stranglethorn",1435:"Swamp of Sorrows",1436:"Westfall",1437:"Wetlands",1438:"Teldrassil",1439:"Darkshore",1440:"Ashenvale",1441:"Thousand Needles",1442:"Stonetalon",1443:"Desolace",1444:"Feralas",1445:"Dustwallow",1446:"Tanaris",1447:"Azshara",1448:"Felwood",1449:"Un'Goro",1450:"Moonglade",1451:"Silithus",1452:"Winterspring",1453:"Stormwind",1454:"Orgrimmar",1455:"Ironforge",1456:"Thunder Bluff",1457:"Darnassus",1458:"Undercity"}
def zone(z):
    try: return ZONES.get(int(z), f"map {z}")
    except ValueError: return z or "?"
def name(q):
    f=db.get(q,"").split(";")
    return (f[0].lstrip("'") if f[0] else f"quest {q}"), (f[1] if len(f)>1 else "?"), (f[12] if len(f)>12 else "")
state={}
for e in journey:
    if e.get("Event")=="Quest": state[int(e["Quest"])]=e["SubType"]
ts=lambda x: datetime.datetime.fromtimestamp(int(x)).strftime("%Y-%m-%d %H:%M")
print(f"[{char}]  Questie data written {datetime.datetime.fromtimestamp(os.path.getmtime(sv)):%Y-%m-%d %H:%M}")
if cmd=="open":
    op=[q for q,s in state.items() if s=="Accept" and q not in done]
    print(f"Open quests ({len(op)}):")
    for q in sorted(op, key=lambda q: name(q)[1]):
        n,l,z=name(q); print(f"  [{l:>2}] {n}  {zone(z)} (id {q}) https://www.wowhead.com/forever/quest={q}")
elif cmd=="done":
    print(f"Completed: {len(done)}")
    for q in sorted(done): print(f"  {q}  {name(q)[0]}")
elif cmd=="history":
    for e in journey[-int(arg or 20):]:
        if e.get("Event")=="Quest": print(f"  {ts(e['Timestamp'])}  L{e.get('Level')}  {e['SubType']:<8} {name(int(e['Quest']))[0]} ({e['Quest']})")
        elif e.get("Event")=="Level": print(f"  {ts(e['Timestamp'])}  ** reached level {e.get('NewLevel')}")
elif cmd=="find":
    for q,r in db.items():
        n,l,_=name(q)
        if arg.lower() in n.lower():
            s="DONE" if q in done else ("OPEN" if state.get(q)=="Accept" else "-")
            print(f"  {s:<4} [{l:>2}] {n} (id {q}) https://www.wowhead.com/forever/quest={q}")
elif cmd=="id":
    q=int(arg); s="DONE" if q in done else state.get(q,"never seen")
    print(f"  {name(q)[0]}  status: {s}\n  fields (title;level;minLevel;races;classes;faction;start;finish;startItem;pre;excl;objectives;zone;...):\n  {db.get(q)}")
PY
