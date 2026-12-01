#!/bin/bash
set -e
cd /home/wbic16/nf-repo
git fetch origin exo 2>&1 | tail -1
test "$(git rev-parse origin/exo)" = "dd3e97fdecd70805c20e58300d44e32f2e58b694" && echo "exo head verified dd3e97f"
git worktree add /home/wbic16/nf-d1-ee1586 -b ee1586-dopamine-d1 dd3e97fdecd70805c20e58300d44e32f2e58b694
cp -a builds/demo114 /home/wbic16/nf-d1-ee1586/builds/demo115
cd /home/wbic16/nf-d1-ee1586/builds/demo115
echo "--- stamp before ---"
grep -o 'NF_SHIP_EE:[0-9]*' index.html
grep -n 'NF_SHIP_EE\|SHIP_EE' build3.py | head -n 10 || true
python3 /home/wbic16/edit-d1.py
node --check game3.js && echo "game3 syntax OK"
echo "--- page diff vs demo114 ---"
diff /home/wbic16/nf-repo/builds/demo114/page3.html page3.html || true
echo "--- game diff vs demo114 ---"
diff /home/wbic16/nf-repo/builds/demo114/game3.js game3.js || true
echo "--- unit run ---"
node test3.mjs 2>&1 | tail -5
echo "--- worktree still here ---"
ls -d /home/wbic16/nf-d1-ee1586/builds/demo115
cd /home/wbic16/nf-repo && git worktree list | grep d1
