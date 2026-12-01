#!/bin/bash
set +e
echo "=== STRESS DIAG ==="
echo "now=$(date -Is)"
echo "--- demo148 log head/tail ---"; head -30 /tmp/c1651-stress-demo148.log; echo ...; grep -n "launch\|skip\|already\|reuse\|harvest\|player" /tmp/c1651-stress-demo148.log | head -20
echo "--- demo153 log FULL ---"; cat /tmp/c1651-stress-demo153.log | head -60
echo "--- run dir contents ---"; ls -la ~/nova-fox-mcp/stress-runs/ee1653-k4/
echo "--- outFiles mtimes ---"; ls -la ~/nova-fox-mcp/stress-runs/ee1653-k4/*.json 2>/dev/null | head
echo "--- summaries diff ---"; diff /tmp/c1651-stress-summary-demo148.json /tmp/c1651-stress-summary-demo153.json && echo SUMMARIES_IDENTICAL || echo SUMMARIES_DIFFER
echo "--- stress-run.mjs reuse logic ---"; grep -n "existsSync\|already\|skip\|outFile" ~/nova-fox-mcp/stress-run.mjs | head -30
echo "=== DIAG DONE ==="
