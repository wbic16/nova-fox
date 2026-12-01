#!/bin/bash
set +e
echo "=== CONSUMER EE1369 LAND2 (MR1 only; Flicker conflict evidence) START ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
echo "--- world.js conflict hunks (from attempted 3-way merge) ---"
python3 - <<'PYEOF'
import re
p='/tmp/nf-consumer-1369/work-world.js'
lines=open(p).read().splitlines()
i=0; n=0
while i < len(lines):
    if lines[i].startswith('<<<<<<<'):
        n+=1
        print(f"--- CONFLICT {n} at line {i+1} ---")
        for j in range(max(0,i-3), min(len(lines), i+80)):
            print(f"{j+1}: {lines[j]}")
            if j>i and lines[j].startswith('>>>>>>>'):
                break
        print()
    i+=1
print("total_conflicts", n)
PYEOF
cp /tmp/nf-consumer-1369/work-world.js /tmp/nf-consumer-1369/world-conflicted.js
echo "--- untracked demo74 identity vs committed demo74 (nf-flicker) ---"
diff -rq ~/nf-repo/builds/demo74 ~/nf-flicker/builds/demo74 2>&1 | head -10; echo "diff_rq_exit=$?"
cd ~/nf-repo || exit 1
echo "head_now=$(git rev-parse HEAD)"
echo "--- remove consumer demo75 attempt (conflict markers; my creation this tick) ---"
rm -rf builds/demo75; echo "rm75_exit=$?"; ls builds/ | grep demo75; echo "demo75_gone_check_done"
echo "--- push MR1 landing to exo (ff only) ---"
git push origin exo 2>&1; echo "push_exit=$?"
echo "lsremote=$(git ls-remote origin exo)"
echo "--- create consumer tree demo75 from TUNED demo73 (b6550d4) ---"
cp -a builds/demo73 builds/demo75; echo "cp_exit=$?"
cd builds/demo75 || exit 1
echo "demo75 tokens:"; grep -o "NF_SHIP_EE:[0-9]*" game3.js | sort | uniq -c
grep -o "FAMILIAR_RANGE_CELLS = [0-9]*" world.js | head -1
sha256sum index.html lite.html
echo "--- UNIT demo75 (unstamped) ---"
node test3.mjs > /tmp/nf-consumer-1369/unit75.log 2>&1; echo "unit_exit=$?"
grep -E "passed|failed" /tmp/nf-consumer-1369/unit75.log | tail -3
echo "=== LAND2 DONE ==="
