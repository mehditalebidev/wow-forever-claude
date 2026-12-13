import re, sys, json
path = sys.argv[1]
raw = open(path, 'rb').read()
i = raw.index(b'AUCTIONATOR_PRICE_DATABASE')
seg = raw[i:]
# Lua string after ["PvE Alliance"] = "
# Pick the realm in AH_REALM (default "PvE Alliance"); an empty realm entry can come first.
import os
want = os.environ.get('AH_REALM', 'PvE Alliance').encode()
ms = list(re.finditer(rb'\["([^"]+)"\] = "', seg[:200000]))
m = next((x for x in ms if x.group(1) == want), ms[0])
realm = m.group(1).decode()
j = m.end(); out = bytearray()
esc = {ord('n'):10, ord('r'):13, ord('t'):9, ord('\\'):92, ord('"'):34, ord("'"):39, ord('a'):7, ord('b'):8, ord('f'):12, ord('v'):11, 10:10}
while True:
    c = seg[j]
    if c == 34: break
    if c == 92:
        n = seg[j+1]
        if 48 <= n <= 57:
            k = j+1; d = b''
            while k < j+4 and 48 <= seg[k] <= 57: d += bytes([seg[k]]); k += 1
            out.append(int(d)); j = k; continue
        out.append(esc[n]); j += 2; continue
    out.append(c); j += 1
# minimal CBOR decoder
def dec(b, p):
    ib = b[p]; mt = ib >> 5; ai = ib & 31; p += 1
    if ai < 24: v = ai
    elif ai == 24: v = b[p]; p += 1
    elif ai == 25: v = int.from_bytes(b[p:p+2], 'big'); p += 2
    elif ai == 26: v = int.from_bytes(b[p:p+4], 'big'); p += 4
    elif ai == 27: v = int.from_bytes(b[p:p+8], 'big'); p += 8
    else: raise ValueError(f"ai {ai} at {p}")
    if mt == 0: return v, p
    if mt == 1: return -1 - v, p
    if mt == 2: return b[p:p+v].decode('utf-8','replace'), p+v
    if mt == 3: return b[p:p+v].decode('utf-8', 'replace'), p+v
    if mt == 4:
        arr = []
        for _ in range(v): x, p = dec(b, p); arr.append(x)
        return arr, p
    if mt == 5:
        d = {}
        for _ in range(v):
            k, p = dec(b, p); x, p = dec(b, p); d[k] = x
        return d, p
    if mt == 7:
        if ai == 20: return False, p
        if ai == 21: return True, p
        if ai == 22: return None, p
        if ai in (26, 27):
            import struct
            return struct.unpack('>f' if ai==26 else '>d', b[p-(4 if ai==26 else 8):p])[0], p
    raise ValueError(f"mt {mt} ai {ai}")
db, _ = dec(bytes(out), 0)
print(realm, len(db), file=sys.stderr)
json.dump({"realm": realm, "db": db}, open(sys.argv[2], 'w'))
