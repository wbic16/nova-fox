#!/bin/bash
# EE1105 read-only verification: Jenkins nova-fox-e2e-demo27 build 32 + demo43 invariants.
# No triggers, no restarts, no edits/commits/pushes.
set -u
BASE="http://100.88.154.1:8080"
JOB="nova-fox-e2e-demo27"
BN=32
echo "=== HOST ==="; hostname; date -Is; echo "unix_now=$(date +%s)"
echo "EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
echo "=== LOAD ==="; cat /proc/loadavg; uptime
echo "=== CDP PROCESSES ==="
echo "cdp_test3_count=$(pgrep -cf cdp_test3.mjs || echo 0)"
pgrep -af cdp_test3.mjs || echo "(no cdp_test3.mjs processes)"
TOKEN=$(sudo -n grep -E '^builders_api_token:' /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/^builders_api_token:[[:space:]]*//' | tr -d '\r\n')
if [ -z "$TOKEN" ]; then echo "TOKEN_READ: FAILED (empty)"; else echo "TOKEN_READ: ok (value not printed)"; fi
echo "=== JENKINS API build $BN ==="
curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/$BN/api/json?tree=building,result,number,duration,estimatedDuration,timestamp,displayName,url"
echo
echo "=== CONSOLE FETCH ==="
curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/$BN/consoleText" > /tmp/ee1105-console.log
echo "console_bytes=$(wc -c < /tmp/ee1105-console.log)"
echo "console_lines=$(wc -l < /tmp/ee1105-console.log)"
echo "--- summary lines ---"
grep -E 'passed, [0-9]+ failed|Finished:|BUILD SUCCESS|BUILD FAILURE' /tmp/ee1105-console.log | tail -10 || echo "(no summary lines)"
echo "--- counts ---"
echo "ok_count=$(grep -c '  ok' /tmp/ee1105-console.log || true)"
echo "FAIL_line_count=$(grep -c 'FAIL' /tmp/ee1105-console.log || true)"
echo "--- FAIL lines verbatim ---"
grep -n 'FAIL' /tmp/ee1105-console.log || echo "(no FAIL lines)"
echo "--- distinct failure names (text after FAIL, trimmed) ---"
grep -E 'FAIL' /tmp/ee1105-console.log | sed -E 's/^.*FAIL[[:space:]]*//' | sort -u || echo "(none)"
echo "--- console tail (last 30 lines) ---"
tail -30 /tmp/ee1105-console.log
echo "=== POLL LOG /tmp/item5-e2e-32.log ==="
if [ -f /tmp/item5-e2e-32.log ]; then
  echo "exists=yes bytes=$(wc -c < /tmp/item5-e2e-32.log) lines=$(wc -l < /tmp/item5-e2e-32.log)"
  echo "--- its summary lines ---"
  grep -E 'passed, [0-9]+ failed|Finished:' /tmp/item5-e2e-32.log | tail -10 || echo "(no summary)"
  echo "--- its FAIL lines ---"
  grep -n 'FAIL' /tmp/item5-e2e-32.log || echo "(no FAIL)"
  echo "--- its distinct failure names ---"
  grep -E 'FAIL' /tmp/item5-e2e-32.log | sed -E 's/^.*FAIL[[:space:]]*//' | sort -u || echo "(none)"
else
  echo "exists=no"
  ls -l /tmp/item5* 2>&1 || echo "(no /tmp/item5* files)"
fi
echo "=== DEMO43 INVARIANTS ==="
cd /home/wbic16/nf-repo || exit 99
echo "HEAD_full=$(git rev-parse HEAD)"
echo "HEAD_short=$(git rev-parse --short HEAD)"
echo "--- sha256 builds/demo43/index.html ---"
sha256sum builds/demo43/index.html
stat -c '%s bytes %n' builds/demo43/index.html
echo "expected_sha=ce03600a2765e6f01bb0c2323c9e23e978fee18dcbccc298c28adfe655013265 expected_bytes=7222576"
echo "--- NF_SHIP_EE occurrences ---"
echo "NF_SHIP_EE_total_occurrences=$(grep -o 'NF_SHIP_EE' builds/demo43/index.html | wc -l)"
grep -o 'NF_SHIP_EE:[0-9]*' builds/demo43/index.html | sort | uniq -c || echo "(no NF_SHIP_EE token with value)"
grep -o 'NF_SHIP_EE[^< ]*' builds/demo43/index.html | head -5 || true
echo "--- git status builds/demo43 ---"
git status --porcelain -- builds/demo43; echo "(end status demo43)"
echo "=== DONE ==="
