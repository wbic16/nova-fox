#!/bin/bash
set +e
echo "=== INSPECT2 ==="
cd ~/nf-repo || exit 1
echo "--- demo154 ls-tree tail ---"
git ls-tree -r --name-only 2bbf88d1423f593cc36a27bcb2af17cf9e0e43e2 -- builds/demo154 | tail -30
echo "--- any assets/1659 in git? ---"
git ls-tree -r --name-only 2bbf88d1423f593cc36a27bcb2af17cf9e0e43e2 -- builds/demo154 | grep -c "assets/1659" || true
echo "--- worktrees ---"
git worktree list
ls -d ~/nf-ship-ee1659 ~/nf-consumer-ee1657 2>/dev/null
echo "--- ship worktree demo154 assets ---"
ls ~/nf-ship-ee1659/builds/demo154/assets/ 2>/dev/null
ls ~/nf-ship-ee1659/builds/demo154/assets/1659/ 2>/dev/null | head -70
echo "count1659=$(ls ~/nf-ship-ee1659/builds/demo154/assets/1659/ 2>/dev/null | wc -l) recursive=$(find ~/nf-ship-ee1659/builds/demo154/assets/1659 -type f 2>/dev/null | wc -l)"
echo "--- consumer worktree demo154 assets ---"
ls ~/nf-consumer-ee1657/builds/demo154/assets/ 2>/dev/null
echo "count1659c=$(find ~/nf-consumer-ee1657/builds/demo154/assets/1659 -type f 2>/dev/null | wc -l)"
echo "--- ship wt hashes ---"
cd ~/nf-ship-ee1659/builds/demo154 2>/dev/null && sha256sum index.html lite.html assets/1659/nova-fox.phext assets/1659/nova-fox.phext.gz assets/1659/manifest.json assets/cover.jpg 2>/dev/null; ls -l index.html lite.html
echo "--- ship wt git status/head ---"
cd ~/nf-ship-ee1659 2>/dev/null && git rev-parse HEAD && git status --porcelain | head -5
echo "--- loader fields from git stamp blobs ---"
cd ~/nf-repo
git show 2bbf88d:builds/demo154/index.html | grep -o 'LOADER = {[^}]*}' | head -2
git show 2bbf88d:builds/demo154/lite.html | grep -o 'LOADER = {[^}]*}' | head -2
git show 2bbf88d:builds/demo154/index.html | grep -o '"fullUrl": "[^"]*"' | head -2
git show 2bbf88d:builds/demo154/lite.html | grep -o '"fullUrl": "[^"]*"' | head -2
git show 2bbf88d:builds/demo154/index.html | grep -c "NF_SHIP_EE:1659"
git show 2bbf88d:builds/demo154/lite.html | grep -c "NF_SHIP_EE:1659"
echo "--- 1630 slot index fullUrl + diff vs lite ---"
grep -o '"fullUrl": "[^"]*"' ~/nf-variants/1630/index.html | head -2
python3 - <<'PY'
import json
m=json.load(open('/home/wbic16/nf-variants/manifest.json'))
p=[x for x in m['pins'] if x['ee']=='1630'][0]
print(p)
PY
echo "=== INSPECT2 DONE ==="
