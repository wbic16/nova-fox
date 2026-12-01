#!/bin/bash
set -u
TOKEN=$(sudo grep -E '^builders_api_token:' /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/^builders_api_token:[[:space:]]*//' | tr -d '\r')
BASE="http://100.88.154.1:8080"; JOB="nova-fox-e2e"; BN=32
for i in $(seq 1 55); do
  R=$(curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/$BN/api/json" | python3 -c 'import sys,json; d=json.load(sys.stdin); print(d.get("result"), d.get("building"), d.get("duration"))' 2>&1)
  echo "poll $i EE=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 )) result_building_duration: $R"
  case "$R" in "None True"*) sleep 30;; *) break;; esac
done
echo "=== FINAL ==="
curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/$BN/api/json" | python3 -c 'import sys,json; d=json.load(sys.stdin); print("number",d.get("number"),"result",d.get("result"),"building",d.get("building"),"duration_ms",d.get("duration")); [print("param",p.get("name"),p.get("value")) for a in d.get("actions") or [] for p in (a.get("parameters") or [])]'
curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/$BN/consoleText" > /tmp/demo68-e2e32-console.txt
echo "console_bytes=$(stat -c %s /tmp/demo68-e2e32-console.txt)"
grep -E "passed," /tmp/demo68-e2e32-console.txt | tail -2
echo "=== FAILURE SET COMPARISON vs #30 and #31 ==="
for B in 30 31 32; do
  if [ "$B" = "32" ]; then F=/tmp/demo68-e2e32-console.txt; else curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/$B/consoleText" > /tmp/nf-e2e-$B.txt; F=/tmp/nf-e2e-$B.txt; fi
  grep -E "FAIL " "$F" | sed -E 's/.*FAIL  //' | sed -E 's/ \{.*$//; s/ (ashfall|nova)$//' | sort > /tmp/nf-fails-$B.txt
  echo "--- build $B fail names ($(wc -l < /tmp/nf-fails-$B.txt)) ---"; cat /tmp/nf-fails-$B.txt
done
diff /tmp/nf-fails-30.txt /tmp/nf-fails-32.txt && echo "IDENTICAL_TO_BASELINE_30"
diff /tmp/nf-fails-31.txt /tmp/nf-fails-32.txt && echo "IDENTICAL_TO_31"
