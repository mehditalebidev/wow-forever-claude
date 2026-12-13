#!/usr/bin/env bash
# Auction prices from Auctionator's saved scan data (CBOR inside Auctionator.lua), joined with Polestar's item stats.
# Prices are the lowest buyout seen on the LAST scan day of that item. Data is only as new as the user's last full scan.
# Usage: wow-ah-prices.sh ITEMID [ITEMID...]       price + last day seen for items
#        wow-ah-prices.sh slot INV CLASS SUB MINREQ MAXREQ   all items of a type, e.g. shields: slot 14 4 6 26 33
#   INV (inventory type) 14=shield 13=1H 17=2H 5=chest 1=head ... ; CLASS 4=armor 2=weapon ; SUB 6=shield 4=plate 3=mail
G="${WOW_GAME_DIR:-$HOME/Games/Wow-Forever/World of Warcraft/_forever_}"
ACC="${WOW_ACCOUNT:-$(basename "$(ls -d "$G"/WTF/Account/*#* 2>/dev/null | head -1)")}"
J=${TMPDIR:-/tmp}/wow-ah.json; mkdir -p ${TMPDIR:-/tmp}
python3 -I "$(dirname "$0")/ah_decode.py" "$G/WTF/Account/$ACC/SavedVariables/Auctionator.lua" "$J" 2>/dev/null
exec python3 -I - "$G/Interface/AddOns/Polestar_ItemDB" "$J" "$@" <<'PY'
import re, sys, json, datetime
G, J, *args = sys.argv[1:]
ah = json.load(open(J))['db']
day = lambda d: (datetime.date(2020,1,1)+datetime.timedelta(days=int(d))).isoformat()
items = {}
for f in ("Items.lua", "Forever.lua"):
    t = open(f"{G}/{f}", errors="replace").read(); t = t.split("DB.RegisterLeveling")[0]
    for m in re.finditer(r'\[(\d+)\]="([^"]*)"', t): items[int(m.group(1))] = m.group(2)
def row(i):
    a = ah.get(str(i)); s = items.get(i, "?")
    if a and a.get('h'):
        last = max(a['h'], key=int); p = a['h'][last]
        return f"{i:>7}  {p/10000:7.2f}g  seen {day(last)} (x{a.get('a',{}).get(last,'?')})  | {s}"
    return f"{i:>7}  {'no AH data':>18}  | {s}"
if args and args[0] == "slot":
    inv, cls, sub, lo, hi = args[1:6]
    for i, s in sorted(items.items(), key=lambda x: int(x[1].split()[2]) if len(x[1].split())>2 else 0):
        p = s.split()
        if len(p) >= 6 and p[0]==inv and p[4]==cls and p[5]==sub and int(lo) <= int(p[2]) <= int(hi): print(row(i))
else:
    for i in args: print(row(int(i)))
print("Item format: inv ilvl reqLevel quality class subclass stats. Check names/stats on https://www.wowhead.com/forever/item=<id>")
PY
