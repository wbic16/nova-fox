#!/bin/bash
set +e
echo "=== PRODUCER EE1624 RESOLVE2 TEST3 DIAG + FIX ==="
WT=~/nf-producer-ee1624-f94
cd "$WT" || exit 1
python3 - <<'PY'
import re
s=open("/tmp/ee1624/merged-test3.mjs").read()
m=re.search(r"<<<<<<< [^\n]*\n(.*?)=======\n(.*?)>>>>>>> [^\n]*\n", s, re.S)
cur, oth = m.group(1), m.group(2)
print("cur has F-GAME-94:", "F-GAME-94" in cur, cur.count("F-GAME-94"))
print("oth has PRESENCE FIX:", "PRESENCE FIX" in oth)
print("oth has F-GAME-93:", "F-GAME-93" in oth, oth.count("F-GAME-93"))
if "F-GAME-93" in oth:
    for mm in re.finditer(r"F-GAME-93", oth):
        print("OTH F93 ctx:", repr(oth[max(0,mm.start()-100):mm.start()+60]))
if "F-GAME-94" in cur:
    for mm in re.finditer(r"F-GAME-94", cur):
        print("CUR F94 ctx:", repr(cur[max(0,mm.start()-100):mm.start()+60]))
PY
echo "=== DIAG DONE ==="
