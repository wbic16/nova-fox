#!/bin/bash
set -u
cd /home/wbic16/nf-repo || exit 99
echo "=== HOST ==="; hostname; uptime; node --version; date -u
echo "=== INVARIANTS BEFORE ==="
echo "HEAD: $(git rev-parse HEAD)"
echo "expected HEAD: 8f8625ea6715df42164b266909870f4443a34ea3"
if [ "$(git rev-parse HEAD)" = "8f8625ea6715df42164b266909870f4443a34ea3" ]; then echo "HEAD_MATCH: yes"; else echo "HEAD_MATCH: NO"; fi
cd /home/wbic16/nf-repo/builds/demo23 || exit 99
echo "--- index.html sha/size ---"
sha256sum index.html
stat -c '%s' index.html
ACTUAL_SHA=$(sha256sum index.html | awk '{print $1}')
ACTUAL_SIZE=$(stat -c '%s' index.html)
echo "actual_sha=$ACTUAL_SHA"
echo "expected_sha=0c6ebfa8841775581f78d5d3d83b76b7a9077656ca06cb6dfcff321c869eb86a"
[ "$ACTUAL_SHA" = "0c6ebfa8841775581f78d5d3d83b76b7a9077656ca06cb6dfcff321c869eb86a" ] && echo "SHA_MATCH: yes" || echo "SHA_MATCH: NO"
[ "$ACTUAL_SIZE" = "5075088" ] && echo "SIZE_MATCH: yes" || echo "SIZE_MATCH: NO size=$ACTUAL_SIZE"
echo "--- NF_SHIP_EE ---"
grep -o 'NF_SHIP_EE:[0-9]*' index.html | sort | uniq -c
echo "NF_SHIP_EE_974_count: $(grep -o 'NF_SHIP_EE:974' index.html | wc -l)"
echo "NF_SHIP_EE_total_count: $(grep -o 'NF_SHIP_EE:[0-9]*' index.html | wc -l)"
echo "--- coords in game3.js ---"
grep -n 'gravityCoord\|formCoord\|ideaCoord' game3.js | grep '1\.1\.1' || true
grep -q 'ideaCoord.*1\.1\.1/1\.1\.7/1\.1\.1' game3.js && echo "ideaCoord_OK: yes" || echo "ideaCoord_OK: NO"
grep -q 'formCoord.*1\.1\.1/1\.1\.6/1\.1\.1' game3.js && echo "formCoord_OK: yes" || echo "formCoord_OK: NO"
grep -q 'gravityCoord.*1\.1\.1/1\.1\.5/1\.1\.1' game3.js && echo "gravityCoord_OK: yes" || echo "gravityCoord_OK: NO"
echo "--- git status demo20 demo21 ---"
cd /home/wbic16/nf-repo
git status --porcelain -- builds/demo20 builds/demo21 || true
echo "--- git status demo23 (should be clean if committed) ---"
git status --porcelain -- builds/demo23 || true
echo "=== UNIT ==="
cd /home/wbic16/nf-repo/builds/demo23
node test3.mjs > /tmp/demo23-test-unit.log 2>&1; echo "unit exit: $?"
tail -n 10 /tmp/demo23-test-unit.log
grep -E "passed|failed" /tmp/demo23-test-unit.log | tail -n 10 || true
echo "unit idea ok count: $(grep -c '  ok  idea:' /tmp/demo23-test-unit.log || true)"
echo "unit idea checks lines:"
grep -i 'idea:' /tmp/demo23-test-unit.log || true
echo "unit FAIL lines:"
grep 'FAIL' /tmp/demo23-test-unit.log || echo "no FAIL lines in unit"
echo "=== E2E ==="
CHROME_BIN=$(find /home/wbic16/.cache/ms-playwright -type f -name chrome 2>/dev/null | sort | tail -n 1)
# More robust: also try chromium-* layout used in prior scripts
if [ -z "$CHROME_BIN" ]; then CHROME_BIN=$(find /home/wbic16/.cache/ms-playwright -maxdepth 4 -name chrome -type f 2>/dev/null | sort | tail -n 1); fi
echo "CHROME_BIN=$CHROME_BIN"
ls -d /home/wbic16/.cache/ms-playwright/chromium-*/chrome-linux/chrome 2>/dev/null | sort || true
find /home/wbic16/.cache/ms-playwright -maxdepth 5 -name chrome -type f 2>/dev/null | sort || true
if [ -n "$CHROME_BIN" ]; then "$CHROME_BIN" --version 2>&1 | head -1; fi
run_e2e() {
  local logfile=$1
  NF_CHROME="$CHROME_BIN" timeout 1500 node cdp_test3.mjs > "$logfile" 2>&1; echo "e2e exit: $?"
}
run_e2e /tmp/demo23-test-e2e.log
# Check for summary; if no summary, allow ONE rerun
if grep -Eq "[0-9]+ passed, [0-9]+ failed" /tmp/demo23-test-e2e.log; then
  echo "E2E_SUMMARY_PRESENT: yes (no rerun)"
else
  echo "E2E_SUMMARY_PRESENT: no — first run aborted without summary, doing ONE allowed rerun"
  cp /tmp/demo23-test-e2e.log /tmp/demo23-test-e2e-run1-abort.log || true
  echo "run1 tail:"; tail -n 20 /tmp/demo23-test-e2e-run1-abort.log || true
  run_e2e /tmp/demo23-test-e2e.log
  if grep -Eq "[0-9]+ passed, [0-9]+ failed" /tmp/demo23-test-e2e.log; then echo "E2E_SUMMARY_PRESENT_AFTER_RERUN: yes"; else echo "E2E_SUMMARY_PRESENT_AFTER_RERUN: no"; fi
fi
echo "--- e2e summary ---"; tail -n 10 /tmp/demo23-test-e2e.log
grep -E "passed, .* failed" /tmp/demo23-test-e2e.log || echo "no passed/failed summary line found"
echo "--- FAIL lines (truncated 300) ---"
grep "^FAIL" /tmp/demo23-test-e2e.log | cut -c1-300 || echo "no FAIL lines"
echo "FAIL count: $(grep -c '^FAIL' /tmp/demo23-test-e2e.log || true)"
echo "ok count: $(grep -c '^  ok' /tmp/demo23-test-e2e.log || true)"
echo "--- idea lines e2e ---"
grep -i "idea" /tmp/demo23-test-e2e.log | cut -c1-300 || echo "no idea lines"
echo "--- idea FAIL lines ---"
grep "^FAIL" /tmp/demo23-test-e2e.log | grep -i idea | cut -c1-300 || echo "no idea FAIL lines"
echo "=== INVARIANTS AFTER (index unchanged?) ==="
cd /home/wbic16/nf-repo/builds/demo23
sha256sum index.html; stat -c '%s' index.html
grep -o 'NF_SHIP_EE:[0-9]*' index.html | sort | uniq -c
cd /home/wbic16/nf-repo; echo "HEAD after: $(git rev-parse HEAD)"; git status --porcelain -- builds/demo20 builds/demo21 builds/demo23 || true
echo "=== LOG PATHS ==="
echo "/tmp/demo23-test-unit.log"
echo "/tmp/demo23-test-e2e.log"
ls -l /tmp/demo23-test-*.log 2>/dev/null || true
echo "=== DONE ==="
