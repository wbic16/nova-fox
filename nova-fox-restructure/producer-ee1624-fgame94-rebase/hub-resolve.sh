#!/bin/bash
set +e
echo "=== PRODUCER EE1624 RESOLVE + BUILD + UNIT ==="
WT=~/nf-producer-ee1624-f94
cd "$WT" || exit 1
python3 - <<'PY'
import re
# --- world.js ---
p="/tmp/ee1624/merged-world.js"
s=open(p).read()
assert s.count("<<<<<<<")==1, s.count("<<<<<<<")
m=re.search(r"<<<<<<< [^\n]*\n(.*?)=======\n(.*?)>>>>>>> [^\n]*\n", s, re.S)
cur, oth = m.group(1), m.group(2)
print("WORLD CUR:", cur.strip()[:80])
print("WORLD OTH:", oth.strip()[:80])
assert 'hp: kind ===' in cur and 'hp: spawnHp, maxHp: spawnHp,' in oth
# Resolution: F94 side (hp: spawnHp, maxHp: spawnHp) replaces the inline ternary.
s2 = s[:m.start()] + oth + s[m.end():]
assert "<<<<<<<" not in s2 and ">>>>>>>" not in s2
# Stack preservation: the stack's hp table (current/demo136) gives moss 3, a kind added
# after demo126 (EE1608); F94's two hp tables (spawnHp const + monsterMaxHp) predate it
# and would default moss to 2. Insert moss ? 3 in both, in the stack ternary's own order
# (after thicket), so no stack value is lost.
old_spawn = 'kind === "thicket" ? 3 : kind === "withe" ? 3'
new_spawn = 'kind === "thicket" ? 3 : kind === "moss" ? 3 : kind === "withe" ? 3'
cnt = s2.count(old_spawn)
print("hp-table pattern occurrences (expect 2: spawnHp + monsterMaxHp):", cnt)
assert cnt==2, cnt
s2 = s2.replace(old_spawn, new_spawn)
assert s2.count("hp: spawnHp, maxHp: spawnHp,")==1
assert s2.count('kind === "moss" ? 3')>=2
curf=open("/tmp/ee1624/current-world.js").read()
for pat in ["strikeFlinchTicks"]:
    print(pat, "current=", curf.count(pat), "merged=", s2.count(pat))
    assert s2.count(pat)==curf.count(pat)
for pat in ["monsterHpBar", "MONSTER_HP_BAR", "spawnHp"]:
    print(pat, "merged=", s2.count(pat))
open(p,"w").write(s2)
print("WORLD_RESOLUTION_OK")

# --- test3.mjs ---
p="/tmp/ee1624/merged-test3.mjs"
s=open(p).read()
assert s.count("<<<<<<<")==1, s.count("<<<<<<<")
m=re.search(r"<<<<<<< [^\n]*\n(.*?)=======\n(.*?)>>>>>>> [^\n]*\n", s, re.S)
cur, oth = m.group(1), m.group(2)
suffix = s[m.end():]
print("TEST3 SUFFIX_HEAD:", repr(suffix[:60]))
assert suffix.startswith("}\n"), repr(suffix[:10])
assert "ExoSand PRESENCE FIX (EE 1609" in cur and "F-GAME-93 (EE 1610)" in cur and "F-GAME-94" in oth
assert "F-GAME-94" not in cur and "PRESENCE FIX" not in oth and "F-GAME-93" not in oth
# Shared-suffix factoring (same as F93 rebase): cur side = PRESENCE block (complete) +
# F-GAME-93 block minus its closing brace; oth side = F-GAME-94 block minus its closing
# brace; the suffix's "}" closes whichever block is last. Resolution order per brief:
# PRESENCE, then F-GAME-93, then F-GAME-94: cur + "}\n" (closes F93) + oth + suffix (closes F94).
resolved = cur + "}\n" + oth
s2 = s[:m.start()] + resolved + suffix
assert "<<<<<<<" not in s2 and ">>>>>>>" not in s2
for marker in ["ExoSand PRESENCE FIX (EE 1609", "F-GAME-93 (EE 1610): the F1 aggro diagnostic", "F-GAME-94: HP bars on monsters and the boss"]:
    print(marker, "count=", s2.count(marker)); assert s2.count(marker)==1
curf=open("/tmp/ee1624/current-test3.mjs").read(); othf=open("/tmp/ee1624/other-test3.mjs").read()
for pat in ["EE1609 pin", "F-GAME-93", "F-GAME-94"]:
    print(pat, "current=", curf.count(pat), "other=", othf.count(pat), "merged=", s2.count(pat))
assert s2.count("EE1609 pin")==curf.count("EE1609 pin")
assert s2.count("F-GAME-93")==curf.count("F-GAME-93")
assert s2.count("F-GAME-94")==othf.count("F-GAME-94")
assert cur in s2 and oth in s2
# EOF order check
i1=s2.index("ExoSand PRESENCE FIX"); i2=s2.index("F-GAME-93 (EE 1610)"); i3=s2.index("F-GAME-94: HP bars")
assert i1 < i2 < i3, (i1,i2,i3)
open(p,"w").write(s2)
print("TEST3_RESOLUTION_OK order=PRESENCE, F93, F94")
PY
echo "resolve_exit=$?"
cp /tmp/ee1624/merged-world.js builds/demo137/world.js
cp /tmp/ee1624/merged-game3.js builds/demo137/game3.js
cp /tmp/ee1624/merged-page3.html builds/demo137/page3.html
cp /tmp/ee1624/merged-test3.mjs builds/demo137/test3.mjs
echo "conflict_markers_total=$(grep -c '^<<<<<<<' builds/demo137/world.js builds/demo137/game3.js builds/demo137/page3.html builds/demo137/test3.mjs | paste -sd, -)"
grep -n "ExoSand PRESENCE FIX\|F-GAME-93 (EE 1610)\|F-GAME-94: HP bars" builds/demo137/test3.mjs
grep -n "hp: spawnHp\|const spawnHp\|function monsterMaxHp" builds/demo137/world.js
sed -n '622,624p' builds/demo137/world.js 2>/dev/null | head -3
grep -n -A 2 "function monsterMaxHp" builds/demo137/world.js
for f in game3.js test3.mjs; do node --check builds/demo137/$f; echo "check_$f=$?"; done
cp builds/demo137/world.js /tmp/ee1624/world-check.mjs && node --check /tmp/ee1624/world-check.mjs; echo "check_world_mjs=$?"
echo "--- build ---"
cd builds/demo137 && python3 build3.py > /tmp/ee1624-build.log 2>&1; echo "build_exit=$?"
tail -6 /tmp/ee1624-build.log
grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c
sha256sum index.html; wc -c index.html
cd "$WT"
echo "--- unit ---"
cd builds/demo137 && node test3.mjs > /tmp/ee1624-unit.log 2>&1; echo "unit_exit=$?"
tail -3 /tmp/ee1624-unit.log
grep -E "passed|failed" /tmp/ee1624-unit.log | tail -3
echo "--- F94 unit section ---"
grep -n "F-GAME-94" /tmp/ee1624-unit.log | head -25
echo "=== RESOLVE DONE ==="
