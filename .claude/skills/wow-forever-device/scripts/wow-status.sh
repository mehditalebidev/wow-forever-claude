#!/usr/bin/env bash
# Print a short status of a WoW Forever character from the local SavedVariables files.
# IMPORTANT: the game writes SavedVariables only at logout, /reload or exit. Data can be old.
# Usage: wow-status.sh [Name-Realm]   (default: $WOW_CHARACTER)
GAME="$HOME/Games/Wow-Forever/World of Warcraft/_forever_"
CHAR="${1:-${WOW_CHARACTER:-Name-Realm}}"
exec python3 -I - "$GAME" "$CHAR" <<'PY'
import sys, os, re, glob, datetime
game, char = sys.argv[1], sys.argv[2]
dirs = glob.glob(os.path.join(game, "WTF/Account/*/*", char))
if not dirs:
    print("Character not found. Known:", [os.path.basename(d) for d in glob.glob(os.path.join(game,"WTF/Account/*/*/*-*"))]); sys.exit(1)
cdir = dirs[0]; sv = os.path.join(cdir, "SavedVariables")

def block(text, key):
    """Return the text inside the first table assigned to ["key"] (brace matched)."""
    m = re.search(r'\["%s"\] = \{' % re.escape(key), text)
    if not m: return ""
    i, d = m.end(), 1
    j = i
    while d and j < len(text):
        c = text[j]
        if c == '"':
            j = text.index('"', j+1)
        elif c == '{': d += 1
        elif c == '}': d -= 1
        j += 1
    return text[i:j-1]
def top_keys(body):
    out, d, i = [], 0, 0
    for m in re.finditer(r'[{}]|\["([^"]+)"\] =', body):
        if m.group(0) == '{': d += 1
        elif m.group(0) == '}': d -= 1
        elif d == 0: out.append(m.group(1))
    return out
def num(text, key):
    m = re.search(r'\["%s"\] = (-?[\d.]+)' % key, text); return m.group(1) if m else "?"

print(f"== {char}\n   {cdir}")
p = os.path.join(sv, "Polestar.lua")
if os.path.exists(p):
    t = open(p, encoding="utf-8", errors="replace").read()
    ts = datetime.datetime.fromtimestamp(os.path.getmtime(p)).strftime("%Y-%m-%d %H:%M")
    print(f"SavedVariables written: {ts}  (only on logout or /reload)")
    xp = block(t, "xp")
    print(f"Level: {num(xp,'level')}   XP into level: {num(xp,'levelXP')}   kills: {num(xp,'levelKills')}   quests: {num(xp,'levelQuests')}   time in level: {float(num(xp,'levelSeconds'))/60:.0f} min")
    g = re.search(r'^\["guide"\] = "([^"]+)"', t, re.M)
    print("Active Polestar guide:", g.group(1) if g else "?")
    print("Finished guides:", ", ".join(top_keys(block(t, "guideEnds"))))
    pins = block(t, "pins")
    print("Pinned guides:", ", ".join(f"{k} (step {num(block(pins,k),'step')})" for k in top_keys(pins)))
    print("Flight points:", ", ".join(top_keys(block(t, "fp"))))
    print("Dungeons Polestar offered:", ", ".join(top_keys(block(t, "dungeonToastSeen"))))
s = os.path.join(sv, "ShortestPathForever.lua")
if os.path.exists(s):
    st = open(s, encoding="utf-8", errors="replace").read()
    m = re.search(r'\["bind"\] = \{.*?\["name"\] = "([^"]+)"', st, re.S)
    print("Hearthstone:", m.group(1) if m else "?")
a = os.path.join(cdir, "AddOns.txt")
if os.path.exists(a):
    lines = [l.strip().split(": ") for l in open(a) if ": " in l]
    loc = re.compile(r'_(deDE|esES|esMX|frFR|koKR|ptBR|ruRU|zhCN|zhTW)$')
    print("Addons enabled:", " ".join(n for n, s in lines if s == "enabled" and not loc.search(n)))
    print("Addons disabled:", " ".join(n for n, s in lines if s != "enabled"))
PY
