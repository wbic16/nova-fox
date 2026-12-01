#!/bin/bash
set -u
TOKEN=$(grep -oP 'builders_api_token:\s*\K\S+' /root/ldap-credentials.txt 2>/dev/null || sudo grep -oP 'builders_api_token:\s*\K\S+' /root/ldap-credentials.txt 2>/dev/null)
BASE="http://100.88.154.1:8080"
JOB="nova-fox-e2e"; BN=31
for i in $(seq 1 55); do
  R=$(curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/$BN/api/json" | python3 -c 'import sys,json; d=json.load(sys.stdin); print(d.get("result"), d.get("building"), d.get("duration"))' 2>&1)
  echo "poll $i EE=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 )) result_building_duration: $R"
  case "$R" in "None True"*) sleep 60;; *) break;; esac
done
echo "=== FINAL ==="
curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/$BN/api/json" | python3 -c 'import sys,json; d=json.load(sys.stdin); print("number",d.get("number"),"result",d.get("result"),"building",d.get("building"),"duration_ms",d.get("duration")); [print("param",p.get("name"),p.get("value")) for a in d.get("actions") or [] for p in (a.get("parameters") or [])]'
curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/$BN/consoleText" > /tmp/demo67-e2e31-console.txt
echo "console_bytes=$(stat -c %s /tmp/demo67-e2e31-console.txt)"
grep -E "E2E-BEGIN|E2E-SUMMARY|FAIL|passed,|failed" /tmp/demo67-e2e31-console.txt | head -80
echo "=== FAIL LINES ==="
grep -E "FAIL|✗|not ok" /tmp/demo67-e2e31-console.txt | head -60
