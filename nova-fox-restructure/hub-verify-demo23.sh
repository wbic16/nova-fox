#!/bin/bash
set -u
cd /home/wbic16/nf-repo/builds/demo23 || exit 99
echo "=== node --check ==="
for f in ideas.js game3.js economy.js forms.js world.js test3.mjs cdp_test3.mjs _built_module3.mjs; do
  node --check "$f" && echo "OK $f" || echo "SYNTAX FAIL $f"
done
echo "=== unit suite ==="
node test3.mjs > /tmp/demo23-unit.log 2>&1; echo "unit exit: $?"
tail -n 2 /tmp/demo23-unit.log
echo "idea checks passed: $(grep -c '  ok  idea:' /tmp/demo23-unit.log)"
echo "idea checks failed: $(grep -c 'FAIL  idea:' /tmp/demo23-unit.log)"
grep 'FAIL' /tmp/demo23-unit.log | head
echo "=== coords as built (sources) ==="
grep -n 'gravityCoord\|formCoord\|ideaCoord' game3.js | grep '1\.1\.1'
echo "=== grep proof: idea-related 1.1.6 pins in cdp (must be none) ==="
grep -n 'idea' cdp_test3.mjs | grep '1\.1\.1/1\.1\.6/1\.1\.1' || echo "NONE — clean"
echo "--- all 1.1.7 pins in cdp ---"
grep -c '1\.1\.1/1\.1\.7/1\.1\.1' cdp_test3.mjs
echo "--- all 1.1.6 in demo23 sources (forms legit only) ---"
grep -rn '1\.1\.1/1\.1\.6/1\.1\.1' --include='*.js' --include='*.mjs' --include='*.html' . | grep -v index.html | grep -v _built_module3
echo "--- 1.1.7 across demo23 sources ---"
grep -rn '1\.1\.1/1\.1\.7/1\.1\.1' --include='*.js' --include='*.mjs' --include='*.html' . | grep -v index.html | grep -v _built_module3 | cut -c1-100
echo "=== index invariants ==="
sha256sum index.html; stat -c '%s' index.html
grep -o 'NF_SHIP_EE:[0-9]*' index.html | sort | uniq -c
echo "audio URIs: $(grep -o 'data:audio' index.html | wc -l)  video URIs: $(grep -o 'data:video' index.html | wc -l)"
echo "=== trees untouched ==="
cd /home/wbic16/nf-repo
git status --porcelain -- builds/demo20 builds/demo21
sha256sum builds/demo20/index.html
echo "=== hub chromium candidates ==="
ls -d ~/.cache/ms-playwright/chromium-*/chrome-linux/chrome 2>/dev/null | tail -n 3
echo "=== DONE ==="
