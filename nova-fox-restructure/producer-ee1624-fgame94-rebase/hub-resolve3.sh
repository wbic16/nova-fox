#!/bin/bash
set +e
echo "=== PRODUCER EE1624 RESOLVE3 TEST3 (line-anchored markers) + BUILD + UNIT ==="
WT=~/nf-producer-ee1624-f94
cd "$WT" || exit 1
cp /tmp/ee1624/current-test3.mjs /tmp/ee1624/test3-merged3.mjs
git merge-file /tmp/ee1624/test3-merged3.mjs /tmp/ee1624/base-test3.mjs /tmp/ee1624/other-test3.mjs; echo "MERGE test3 rc=$? markers=$(grep -c '^<<<<<<<' /tmp/ee1624/test3-merged3.mjs)"
python3 - <<'PY'
import re
p="/tmp/ee1624/test3-merged3.mjs"
s=open(p).read()
assert s.count("<<<<<<<")==1
pat = re.compile(r"^<<<<<<< [^\n]*\n(.*?)^=======$\n(.*?)^>>>>>>> [^\n]*\n", re.S|re.M)
m = pat.search(s)
assert m, "no line-anchored conflict match"
cur, oth = m.group(1), m.group(2)
suffix = s[m.end():]
print("SUFFIX_HEAD:", repr(suffix[:60]))
assert suffix.startswith("}\n")
assert "ExoSand PRESENCE FIX (EE 1609" in cur and "F-GAME-93 (EE 1610)" in cur
assert "F-GAME-94" in oth and "F-GAME-93" not in oth and "PRESENCE FIX" not in oth and "F-GAME-94" not in cur
resolved = cur + "}\n" + oth
s2 = s[:m.start()] + resolved + suffix
assert "<<<<<<<" not in s2 and ">>>>>>>" not in s2
for marker in ["ExoSand PRESENCE FIX (EE 1609", "F-GAME-93 (EE 1610): the F1 aggro diagnostic", "F-GAME-94: HP bars on monsters and the boss"]:
    print(marker, "count=", s2.count(marker)); assert s2.count(marker)==1
curf=open("/tmp/ee1624/current-test3.mjs").read(); othf=open("/tmp/ee1624/other-test3.mjs").read()
for pat2 in ["EE1609 pin", "F-GAME-93", "F-GAME-94"]:
    print(pat2, "current=", curf.count(pat2), "other=", othf.count(pat2), "merged=", s2.count(pat2))
assert s2.count("EE1609 pin")==curf.count("EE1609 pin")
assert s2.count("F-GAME-93")==curf.count("F-GAME-93")
assert s2.count("F-GAME-94")==othf.count("F-GAME-94")
assert cur in s2 and oth in s2
i1=s2.index("ExoSand PRESENCE FIX"); i2=s2.index("F-GAME-93 (EE 1610)"); i3=s2.index("F-GAME-94: HP bars")
assert i1 < i2 < i3
open(p,"w").write(s2)
print("TEST3_RESOLUTION_OK order=PRESENCE, F93, F94")
PY
echo "resolve3_exit=$?"
cp /tmp/ee1624/test3-merged3.mjs builds/demo137/test3.mjs
grep -n "ExoSand PRESENCE FIX\|F-GAME-93 (EE 1610)\|F-GAME-94: HP bars" builds/demo137/test3.mjs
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
echo "=== RESOLVE3 DONE ==="
