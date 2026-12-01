#!/bin/bash
set -u
cd /home/wbic16/nf-repo/builds/demo20 || exit 99
echo "=== HOST ==="; hostname; uptime; node --version
echo "=== VERIFY ==="
sha256sum index.html /home/wbic16/nf-repo/builds/demo14/index.html
grep -c "NF_SHIP_EE:950" index.html || true
cd /home/wbic16/nf-repo && git status --porcelain -- builds/demo20 | head -n 20; git log --oneline -2
cd /home/wbic16/nf-repo/builds/demo20
echo "=== UNIT ==="
node test3.mjs > /tmp/demo20-test-unit.log 2>&1; echo "unit exit: $?"
tail -n 5 /tmp/demo20-test-unit.log
grep -E "passed|failed" /tmp/demo20-test-unit.log | tail -n 5
echo "=== E2E ==="
CHROME_BIN=$(find /home/wbic16/.cache/ms-playwright -maxdepth 4 -name chrome -type f 2>/dev/null | sort | tail -n 1)
echo "CHROME_BIN=$CHROME_BIN"; "$CHROME_BIN" --version 2>&1 | head -1
NF_CHROME="$CHROME_BIN" timeout 900 node cdp_test3.mjs > /tmp/demo20-test-e2e.log 2>&1; echo "e2e exit: $?"
echo "--- summary ---"; tail -n 5 /tmp/demo20-test-e2e.log
grep -E "passed, .* failed" /tmp/demo20-test-e2e.log || true
echo "--- FAIL lines ---"; grep "^FAIL" /tmp/demo20-test-e2e.log || echo "no FAIL lines"
echo "--- idea lines ---"; grep -i "idea" /tmp/demo20-test-e2e.log || true
echo "ok count:"; grep -c "^  ok" /tmp/demo20-test-e2e.log || true
echo "=== DONE ==="
