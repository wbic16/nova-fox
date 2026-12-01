#!/bin/bash
set -u
cd /home/wbic16/nf-repo/builds/demo39
for f in ideas.js game3.js test3.mjs cdp_test3.mjs; do node --check $f && echo "check_ok $f"; done
node --check _built_module3.mjs && echo "check_ok _built_module3.mjs"
echo "=== unit demo39 ==="
node test3.mjs > /tmp/demo39-unit.log 2>&1; echo "unit_exit=$?"
tail -5 /tmp/demo39-unit.log
grep -c '  ok  roadmap:' /tmp/demo39-unit.log || true
grep 'roadmap:' /tmp/demo39-unit.log
grep -c 'FAIL' /tmp/demo39-unit.log || true
echo "=== diff stat vs demo38 ==="
cd /home/wbic16/nf-repo
git diff --stat -- builds/demo39 2>/dev/null | tail -3
diff -rq builds/demo38 builds/demo39 || true
sha256sum builds/demo39/index.html; stat -c '%s' builds/demo39/index.html
grep -o 'NF_SHIP_EE:[0-9]*' builds/demo39/index.html | sort | uniq -c
sha256sum builds/demo38/index.html
