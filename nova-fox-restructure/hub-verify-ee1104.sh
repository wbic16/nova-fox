#!/bin/bash
# EE1104 read-only verification: Jenkins nova-fox-e2e-demo27 build 32 + demo43 invariants.
# No triggers, no restarts, no code changes, no commits. Console copy only to /tmp scratch.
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
curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/$BN/consoleText" > /tmp/ee1104-console.log
echo "console_bytes_first=$(wc -c < /tmp/ee1104-console.log)"
echo "console_lines=$(wc -l < /tmp/ee1104-console.log)"
echo "--- summary lines ---"
grep -E 'passed, [0-9]+ failed|Finished:|BUILD SUCCESS|BUILD FAILURE' /tmp/ee1104-console.log | tail -10 || echo "(no summary lines)"
echo "--- counts ---"
echo "ok_count=$(grep -c '  ok' /tmp/ee1104-console.log || true)"
echo "FAIL_line_count=$(grep -c 'FAIL' /tmp/ee1104-console.log || true)"
echo "--- FAIL lines verbatim ---"
grep -n 'FAIL' /tmp/ee1104-console.log || echo "(no FAIL lines)"
echo "--- distinct failure names (text after FAIL, trimmed) ---"
grep -E 'FAIL' /tmp/ee1104-console.log | sed 's/^[[:space:]]*FAIL[[:space:]]*//' | sort -u || echo "(none)"
echo "--- console tail (last 15 lines) ---"
tail -15 /tmp/ee1104-console.log
echo "=== LOG GROWTH CHECK (5s) ==="
sleep 5
curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/$BN/consoleText" > /tmp/ee1104-console2.log
echo "console_bytes_second=$(wc -c < /tmp/ee1104-console2.log)"
echo "=== JENKINS API RECHECK ==="
curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/$BN/api/json?tree=building,result,number,duration"
echo
echo "=== DEMO43 INVARIANTS ==="
cd /home/wbic16/nf-repo || exit 99
echo "HEAD_full=$(git rev-parse HEAD)"
echo "HEAD_short=$(git rev-parse --short HEAD)"
echo "--- sha256 builds/demo43/index.html ---"
sha256sum builds/demo43/index.html
stat -c '%s bytes %n' builds/demo43/index.html
echo "--- NF_SHIP_EE occurrences ---"
echo "NF_SHIP_EE_total_occurrences=$(grep -o 'NF_SHIP_EE' builds/demo43/index.html | wc -l)"
grep -o 'NF_SHIP_EE:[0-9]*' builds/demo43/index.html | sort | uniq -c || echo "(no NF_SHIP_EE token with value)"
echo "--- git status builds/demo43 ---"
git status --porcelain -- builds/demo43; echo "(end status demo43)"
echo "--- git status overall (short) ---"
git status --porcelain | head -30; echo "(end status overall, head -30)"
echo "=== DONE ==="
