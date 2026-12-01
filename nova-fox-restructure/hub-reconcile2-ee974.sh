#!/bin/bash
set -u
cd /home/wbic16/nf-repo || exit 99
echo "===== REGISTRY FULL ====="
cat docs/SCROLL-REGISTRY.md
echo ""
echo "===== 79b4660 ====="
git log -1 --format='hash:%H date:%ad subject:%s body:%b' --date=iso 79b4660
git show --stat --oneline 79b4660 | head -n 40
git show --name-status --format='' 79b4660 | head -n 40
echo ""
echo "===== SHIP-REPORT ====="
cat reports/SHIP-REPORT.md
echo ""
echo "===== BACKEND BLOCK demo20 (630-660) ====="
sed -n '630,665p' builds/demo20/game3.js
echo "===== BACKEND BLOCK demo21 (625,665) ====="
sed -n '625,665p' builds/demo21/game3.js
echo "===== BACKEND BLOCK engine/integration ====="
grep -n 'formCoord\|ideaCoord\|gravityCoord' engine/integration/game3.js | head
echo ""
echo "===== DEV-LOOP-LOG hub tail relevant (1-20, 540-570) ====="
sed -n '1,25p' docs/DEV-LOOP-LOG.md
echo "---"
sed -n '540,575p' docs/DEV-LOOP-LOG.md
echo ""
echo "===== ideas.js coord refs demo21 ====="
grep -n '1\.1\.1\|coord' builds/demo21/ideas.js | head -n 40
echo "===== demo21 test3 idea refs ====="
grep -n 'ideaCoord\|1\.1\.1/1\.1\.6\|1\.1\.1/1\.1\.7\|ideas' builds/demo21/test3.mjs | head -n 40
echo "===== demo20 test3 form/gravity refs ====="
grep -n 'formCoord\|gravityCoord\|1\.1\.1/1\.1\.5\|1\.1\.1/1\.1\.6' builds/demo20/test3.mjs | head -n 40
echo "===== diff demo21 vs demo20 game3 stat summary ====="
diff builds/demo20/game3.js builds/demo21/game3.js | head -n 20
echo "diff lines:"; diff builds/demo20/game3.js builds/demo21/game3.js | wc -l
echo "===== demo21 origin: compare to demo14 ====="
sha256sum builds/demo14/index.html builds/demo21/index.html builds/demo8/index.html 2>&1
grep -o 'NF_SHIP_EE:[0-9]*' builds/demo14/index.html | head -1
echo "===== staged indication: reports + BUILD-QUEUE ====="
cat BUILD-QUEUE.md
