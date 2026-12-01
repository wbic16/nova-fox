#!/bin/bash
set +e
echo "=== PIN EE1659 INSPECT START ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
echo "--- manifest.json ---"
cat ~/nf-variants/manifest.json
echo "--- manifest pretty keys ---"
python3 -c "import json; d=json.load(open('/home/wbic16/nf-variants/manifest.json')); print(type(d)); print(json.dumps(d,indent=1)[:4000])"
echo "--- ls nf-variants ---"
ls -la ~/nf-variants/
du -sh ~/nf-variants/ ~/nf-variants/* 2>/dev/null
echo "--- 1630 tree ---"
find ~/nf-variants/1630 -type f | sort
echo "--- 1630 sizes ---"
find ~/nf-variants/1630 -type f -exec ls -l {} \;
echo "--- 1630 loaders grep ---"
grep -o "NF_SHIP_EE:[0-9]*" ~/nf-variants/1630/index.html ~/nf-variants/1630/nova-fox-full.html 2>/dev/null | sort | uniq -c
grep -o "phextSha256[^,]*" ~/nf-variants/1630/index.html | head -3
grep -o '"ee":[^,]*' ~/nf-variants/1630/index.html | head -3
grep -o "LOADER[^;]\{0,200\}" ~/nf-variants/1630/index.html | head -5
echo "--- stamp commit verify ---"
cd ~/nf-repo || exit 1
git log --oneline -2 2bbf88d1423f593cc36a27bcb2af17cf9e0e43e2
git show --stat 2bbf88d1423f593cc36a27bcb2af17cf9e0e43e2 | head -30
echo "parent=$(git rev-parse 2bbf88d1423f593cc36a27bcb2af17cf9e0e43e2^)"
git ls-tree -r --name-only 2bbf88d1423f593cc36a27bcb2af17cf9e0e43e2 -- builds/demo154 | head -80
echo "--- demo154 ls-tree count ---"
git ls-tree -r --name-only 2bbf88d1423f593cc36a27bcb2af17cf9e0e43e2 -- builds/demo154 | wc -l
echo "=== INSPECT DONE ==="
