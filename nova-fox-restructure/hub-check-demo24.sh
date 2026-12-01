#!/bin/bash
set -u
cd /home/wbic16/nf-repo || exit 99
echo "--- demo24 listing ---"
ls -la builds/demo24 | head -n 30
echo "--- demo24 newest files ---"
find builds/demo24 -maxdepth 1 -newermt '-2 hours' -printf '%T@ %p\n' 2>/dev/null | sort -rn | head
echo "--- demo24 index invariant ---"
sha256sum builds/demo24/index.html 2>/dev/null; stat -c '%s %y' builds/demo24/index.html 2>/dev/null
grep -o 'NF_SHIP_EE:[0-9]*' builds/demo24/index.html 2>/dev/null | sort | uniq -c
echo "--- demo24 coords ---"
grep -n 'ideaCoord\|formCoord' builds/demo24/game3.js 2>/dev/null | head
echo "--- demo24 port ---"
grep -n 'NF_PORT\|9361\|9377\|938' builds/demo24/cdp_test3.mjs 2>/dev/null | head
echo "--- any proc referencing demo24 ---"
pgrep -af 'demo24' || echo "no demo24 procs"
echo "--- demo22 newest (context) ---"
find builds/demo22 -maxdepth 1 -newermt '-2 hours' -printf '%T@ %p\n' 2>/dev/null | sort -rn | head -n 3
echo "--- candidate ports free? ---"
for p in 9385 9386 9387 9391; do ss -tln | grep -q ":$p " && echo "$p BUSY" || echo "$p free"; done
echo "=== DONE ==="
