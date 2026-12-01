#!/bin/bash
set +e
cd ~/nf-repo || exit 1
STAMP=2bbf88d1423f593cc36a27bcb2af17cf9e0e43e2
git show ${STAMP}:builds/demo154/test3.mjs > /tmp/close1669_test3_mjs 2>/dev/null
echo "=== ATMO PIN PREFIX COUNTS (test3.mjs at stamp) ==="
for pat in 'check("atmo-110:' 'check("atmo-111:' 'check("atmo-112:'; do echo "$pat count: $(grep -o -F "$pat" /tmp/close1669_test3_mjs | wc -l)"; done
echo "atmo_total_check_pins: $(grep -o -E 'check\("atmo-11[0-2]:' /tmp/close1669_test3_mjs | wc -l)"
echo "=== ATMO BLOCK HEADERS (exact, each) ==="
for pat in 'atmosphere slice 3: the winds of change (F-GAME-112, EE 1649)' 'atmosphere slice 2: water (F-GAME-111, EE 1649)' 'atmosphere slice 1: lighting (F-GAME-110, EE 1649)'; do echo "'$pat' count: $(grep -o -F "$pat" /tmp/close1669_test3_mjs | wc -l)"; grep -n -F "$pat" /tmp/close1669_test3_mjs; done
echo "=== BLOCK SEGMENT CHECK COUNTS ==="
python3 - <<'PY'
lines=open("/tmp/close1669_test3_mjs",errors="replace").read().splitlines()
def hdr(sub):
    return [i+1 for i,l in enumerate(lines) if sub in l]
wind=hdr("atmosphere slice 3:")[0]; water=hdr("atmosphere slice 2:")[0]; light=hdr("atmosphere slice 1:")[0]
print("headers wind,water,lighting:",wind,water,light)
def cnt(a,b): return "\n".join(lines[a-1:b-1]).count("check(")
print("wind block 14128..water-1 check(:", cnt(wind,water))
print("water block ..lighting-1 check(:", cnt(water,light))
# lighting block ends at next ---------- header after lighting
nxt=[i+1 for i,l in enumerate(lines) if i+1>light and l.strip().startswith("// ----------")]
print("next header after lighting:", nxt[0] if nxt else None, lines[nxt[0]-1] if nxt else "")
print("lighting block ..next-header-1 check(:", cnt(light,nxt[0]) if nxt else "EOF")
print("atmo total 6+9+7 =", 6+9+7)
print("arithmetic 2319+11+6+9+7+11 =", 2319+11+6+9+7+11)
PY
