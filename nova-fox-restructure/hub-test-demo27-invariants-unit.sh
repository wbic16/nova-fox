#!/bin/bash
set -u
cd /home/wbic16/nf-repo || exit 99
echo "=== HOST ==="; hostname; uptime; node --version; date -u; date '+hub local: %F %T %Z'
echo "=== INVARIANTS BEFORE ==="
HEAD=$(git rev-parse HEAD); echo "HEAD: $HEAD"
echo "expected HEAD: 630cf54f8ca2f4ff84e5cdd005e95b6d01732f96"
[ "$HEAD" = "630cf54f8ca2f4ff84e5cdd005e95b6d01732f96" ] && echo "HEAD_MATCH: yes" || echo "HEAD_MATCH: NO"
cd /home/wbic16/nf-repo/builds/demo27 || exit 99
sha256sum index.html; stat -c '%s' index.html
ACTUAL_SHA=$(sha256sum index.html | awk '{print $1}'); ACTUAL_SIZE=$(stat -c '%s' index.html)
echo "actual_sha=$ACTUAL_SHA actual_size=$ACTUAL_SIZE"
[ "$ACTUAL_SHA" = "0c6ebfa8841775581f78d5d3d83b76b7a9077656ca06cb6dfcff321c869eb86a" ] && echo "SHA_MATCH: yes" || echo "SHA_MATCH: NO"
[ "$ACTUAL_SIZE" = "5075105" ] && echo "SIZE_MATCH: yes" || echo "SIZE_MATCH: NO"
echo "--- NF_SHIP_EE ---"
grep -o 'NF_SHIP_EE:[0-9]*' index.html | sort | uniq -c
echo "NF_SHIP_EE_974_count: $(grep -o 'NF_SHIP_EE:974' index.html | wc -l)"
echo "NF_SHIP_EE_total_count: $(grep -o 'NF_SHIP_EE:[0-9]*' index.html | wc -l)"
echo "--- coords in game3.js ---"
grep -n 'gravityCoord\|formCoord\|ideaCoord' game3.js | grep '1\.1\.1' || true
grep -q 'gravityCoord.*1\.1\.1/1\.1\.5/1\.1\.1' game3.js && echo "gravityCoord_OK: yes" || echo "gravityCoord_OK: NO"
grep -q 'formCoord.*1\.1\.1/1\.1\.6/1\.1\.1' game3.js && echo "formCoord_OK: yes" || echo "formCoord_OK: NO"
grep -q 'ideaCoord.*1\.1\.1/1\.1\.7/1\.1\.1' game3.js && echo "ideaCoord_OK: yes" || echo "ideaCoord_OK: NO"
echo "--- git status demo20 demo23 demo25 demo27 (porcelain) ---"
cd /home/wbic16/nf-repo; git status --porcelain -- builds/demo20 builds/demo23 builds/demo25 builds/demo27 || true
echo "--- git status demo21 ---"
git status --porcelain -- builds/demo21 || true
echo "--- git status full (short) ---"
git status --porcelain | head -n 50 || true
echo "=== UNIT ==="
cd /home/wbic16/nf-repo/builds/demo27
node test3.mjs > /tmp/demo27-test-unit.log 2>&1; echo "unit exit: $?"
tail -n 15 /tmp/demo27-test-unit.log
grep -E "passed|failed" /tmp/demo27-test-unit.log | tail -n 10 || true
echo "unit idea ok count: $(grep -c '  ok  idea:' /tmp/demo27-test-unit.log || true)"
echo "unit idea lines:"; grep -i 'idea:' /tmp/demo27-test-unit.log || true
echo "unit FAIL lines:"; grep 'FAIL' /tmp/demo27-test-unit.log || echo "no FAIL lines in unit"
echo "=== INVARIANTS AFTER UNIT ==="
cd /home/wbic16/nf-repo/builds/demo27; sha256sum index.html; stat -c '%s' index.html
grep -o 'NF_SHIP_EE:[0-9]*' index.html | sort | uniq -c
cd /home/wbic16/nf-repo; echo "HEAD after: $(git rev-parse HEAD)"; git status --porcelain -- builds/demo20 builds/demo21 builds/demo23 builds/demo25 builds/demo27 || true
echo "=== LOG PATHS ==="; ls -l /tmp/demo27-test-unit.log
echo "=== DONE ==="
