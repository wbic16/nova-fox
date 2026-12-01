#!/bin/bash
set +e
echo "=== PRODUCER EE1617 RESOLVE + BUILD + UNIT ==="
WT=~/nf-producer-ee1617-hum
cd "$WT" || exit 1
python3 - <<'PY'
import re
p="/tmp/ee1617/test3-merged.mjs"
s=open(p).read()
assert s.count("<<<<<<<")==1, s.count("<<<<<<<")
m=re.search(r"<<<<<<< [^\n]*\n(.*?)=======\n(.*?)>>>>>>> [^\n]*\n", s, re.S)
cur, oth = m.group(1), m.group(2)
assert "THERMAL_ACCENT_LEAN" in cur and "meltWouldFlow" in cur
assert "HUM_EPISODE_NOTE_CAP" in oth and "THERMAL_ACCENT_LEAN" not in oth
assert cur.rstrip().endswith("danceCueAllowed,")
resolved = cur.rstrip() + " HUM_EPISODE_NOTE_CAP, HUM_SESSION_NOTE_CAP, humBudgetAllowed,\n"
s = s[:m.start()] + resolved + s[m.end():]
open(p,"w").write(s)
print("RESOLVED_LINE:", resolved.strip())
for name in ["THERMAL_ACCENT_LEAN","THERMAL_LIFT","THERMAL_HEAT_TINT","THERMAL_HEAT_LEAN","THERMAL_HEAT_LIFT","meltWouldFlow","HUM_EPISODE_NOTE_CAP","HUM_SESSION_NOTE_CAP","humBudgetAllowed"]:
    # count in the import block (first 60 lines)
    block="\n".join(s.splitlines()[:60])
    print(name, block.count(name))
assert "<<<<<<<" not in s and ">>>>>>>" not in s
PY
echo "resolve_exit=$?"
cp /tmp/ee1617/test3-merged.mjs builds/demo134/test3.mjs
grep -n "HUM_EPISODE_NOTE_CAP" builds/demo134/test3.mjs | head -3
sed -n '16,18p' builds/demo134/test3.mjs
for f in world.js game3.js test3.mjs; do node --check builds/demo134/$f; echo "check_$f=$?"; done
echo "--- build ---"
cd builds/demo134 && python3 build3.py > /tmp/ee1617-build.log 2>&1; echo "build_exit=$?"
tail -20 /tmp/ee1617-build.log
grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c
sha256sum index.html
cd "$WT"
echo "--- unit ---"
cd builds/demo134 && node test3.mjs > /tmp/ee1617-unit.log 2>&1; echo "unit_exit=$?"
tail -5 /tmp/ee1617-unit.log
grep -E "passed|failed" /tmp/ee1617-unit.log | tail -3
echo "=== RESOLVE PHASE DONE ==="
