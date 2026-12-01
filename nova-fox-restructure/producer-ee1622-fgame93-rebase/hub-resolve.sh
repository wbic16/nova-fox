#!/bin/bash
set +e
echo "=== PRODUCER EE1622 RESOLVE + BUILD + UNIT ==="
WT=~/nf-producer-ee1622-f93
cd "$WT" || exit 1
python3 - <<'PY'
import re
p="/tmp/ee1622/test3-merged.mjs"
s=open(p).read()
assert s.count("<<<<<<<")==1, s.count("<<<<<<<")
m=re.search(r"<<<<<<< [^\n]*\n(.*?)=======\n(.*?)>>>>>>> [^\n]*\n", s, re.S)
cur, oth = m.group(1), m.group(2)
print("CUR_HEAD:", cur.splitlines()[0])
print("OTH_HEAD_LINES:", oth.splitlines()[:3])
print("CUR_TAIL:", repr(cur[-120:]))
print("OTH_TAIL:", repr(oth[-120:]))
assert "ExoSand PRESENCE FIX (EE 1609" in cur
assert "F-GAME-93 (EE 1610): the F1 aggro diagnostic" in oth
assert "F-GAME-93" not in cur and "PRESENCE FIX" not in oth
# Resolution: PRESENCE block (current/stack side) stays in place; F-GAME-93 block follows immediately after it.
resolved = cur + oth
s2 = s[:m.start()] + resolved + s[m.end():]
assert "<<<<<<<" not in s2 and ">>>>>>>" not in s2 and "\n=======\n" not in s2
for marker in ["ExoSand PRESENCE FIX (EE 1609", "F-GAME-93 (EE 1610): the F1 aggro diagnostic"]:
    print(marker, "count=", s2.count(marker))
    assert s2.count(marker)==1
# pin-name counts: EE1609 pins and F-GAME-93 pins each exactly as in their source sides' files
curf=open("/tmp/ee1622/current-test3.mjs").read(); othf=open("/tmp/ee1622/other-test3.mjs").read()
for pat in ["EE1609 pin", "F-GAME-93"]:
    print(pat, "current_file=", curf.count(pat), "other_file=", othf.count(pat), "merged=", s2.count(pat))
open(p,"w").write(s2)
print("RESOLUTION_OK order=PRESENCE_then_F93")
PY
echo "resolve_exit=$?"
cp /tmp/ee1622/test3-merged.mjs builds/demo136/test3.mjs
echo "--- anchor context in resolved test3 (lines around PRESENCE header) ---"
grep -n "ExoSand PRESENCE FIX\|F-GAME-93 (EE 1610)" builds/demo136/test3.mjs
for f in game3.js test3.mjs; do node --check builds/demo136/$f; echo "check_$f=$?"; done
echo "--- build ---"
cd builds/demo136 && python3 build3.py > /tmp/ee1622-build.log 2>&1; echo "build_exit=$?"
tail -20 /tmp/ee1622-build.log
grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c
sha256sum index.html; wc -c index.html
cd "$WT"
echo "--- unit ---"
cd builds/demo136 && node test3.mjs > /tmp/ee1622-unit.log 2>&1; echo "unit_exit=$?"
tail -5 /tmp/ee1622-unit.log
grep -E "passed|failed" /tmp/ee1622-unit.log | tail -3
echo "=== RESOLVE PHASE DONE ==="
