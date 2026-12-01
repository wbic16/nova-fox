#!/bin/bash
set +e
echo "=== PRODUCER EE1622 RESOLVE2 (brace fix) + BUILD + UNIT ==="
WT=~/nf-producer-ee1622-f93
cd "$WT" || exit 1
cp /tmp/ee1622/current-test3.mjs /tmp/ee1622/test3-merged2.mjs
git merge-file /tmp/ee1622/test3-merged2.mjs /tmp/ee1622/base-test3.mjs /tmp/ee1622/other-test3.mjs; echo "MERGE test3 rc=$? markers=$(grep -c '^<<<<<<<' /tmp/ee1622/test3-merged2.mjs)"
python3 - <<'PY'
import re
p="/tmp/ee1622/test3-merged2.mjs"
s=open(p).read()
assert s.count("<<<<<<<")==1
m=re.search(r"<<<<<<< [^\n]*\n(.*?)=======\n(.*?)>>>>>>> [^\n]*\n", s, re.S)
cur, oth = m.group(1), m.group(2)
suffix = s[m.end():]
print("SUFFIX_HEAD:", repr(suffix[:80]))
assert suffix.startswith("}\n"), repr(suffix[:10])
assert "ExoSand PRESENCE FIX (EE 1609" in cur and "F-GAME-93 (EE 1610)" in oth
# Each side's block lacks its closing brace: the brace is the shared suffix (both blocks
# sit at EOF and each ends with the same "}\n" + summary tail in its own file).
# Resolution: PRESENCE block + its closing brace, then F-GAME-93 block, then shared suffix.
resolved = cur + "}\n" + oth
s2 = s[:m.start()] + resolved + suffix
assert "<<<<<<<" not in s2 and ">>>>>>>" not in s2
for marker in ["ExoSand PRESENCE FIX (EE 1609", "F-GAME-93 (EE 1610): the F1 aggro diagnostic"]:
    print(marker, "count=", s2.count(marker)); assert s2.count(marker)==1
curf=open("/tmp/ee1622/current-test3.mjs").read(); othf=open("/tmp/ee1622/other-test3.mjs").read()
for pat in ["EE1609 pin", "F-GAME-93"]:
    print(pat, "current=", curf.count(pat), "other=", othf.count(pat), "merged=", s2.count(pat))
# verbatim preservation: every line of cur and of oth appears in s2 in order (subsequence check via split)
assert cur in s2 and oth in s2
open(p,"w").write(s2)
print("RESOLUTION2_OK order=PRESENCE_block+close, then F93_block, shared suffix closes F93")
PY
echo "resolve2_exit=$?"
cp /tmp/ee1622/test3-merged2.mjs builds/demo136/test3.mjs
grep -n "ExoSand PRESENCE FIX\|F-GAME-93 (EE 1610)" builds/demo136/test3.mjs
sed -n '13264,13272p' builds/demo136/test3.mjs
for f in game3.js test3.mjs; do node --check builds/demo136/$f; echo "check_$f=$?"; done
echo "--- build ---"
cd builds/demo136 && python3 build3.py > /tmp/ee1622-build.log 2>&1; echo "build_exit=$?"
tail -6 /tmp/ee1622-build.log
grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c
sha256sum index.html; wc -c index.html
cd "$WT"
echo "--- unit ---"
cd builds/demo136 && node test3.mjs > /tmp/ee1622-unit.log 2>&1; echo "unit_exit=$?"
tail -3 /tmp/ee1622-unit.log
grep -E "passed|failed" /tmp/ee1622-unit.log | tail -3
echo "=== RESOLVE2 DONE ==="
