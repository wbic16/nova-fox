#!/bin/bash
set -u
cd /home/wbic16/nf-repo/builds/demo21 || exit 99
CHROME_BIN=$(find /home/wbic16/.cache/ms-playwright -maxdepth 4 -name chrome -type f 2>/dev/null | sort | tail -n 1)
echo "CHROME_BIN=$CHROME_BIN"; "$CHROME_BIN" --version 2>&1 | head -1
NF_CHROME="$CHROME_BIN" timeout 1500 node cdp_test3.mjs > /tmp/demo21-e2e.log 2>&1; echo "e2e exit: $?"
echo "--- summary ---"; tail -n 5 /tmp/demo21-e2e.log
grep -E "passed, .* failed" /tmp/demo21-e2e.log || true
echo "--- FAIL lines (truncated at 300 chars) ---"
grep "^FAIL" /tmp/demo21-e2e.log | cut -c1-300 || echo "no FAIL lines"
echo "ok count:"; grep -c "^  ok" /tmp/demo21-e2e.log || true
echo "=== DONE ==="
