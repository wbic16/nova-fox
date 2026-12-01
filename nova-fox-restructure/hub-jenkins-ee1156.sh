#!/bin/bash
set -u
TOKEN=$(grep -oP 'builders_api_token:\s*\K\S+' /root/ldap-credentials.txt 2>/dev/null || sudo grep -oP 'builders_api_token:\s*\K\S+' /root/ldap-credentials.txt 2>/dev/null)
echo "token_present=$([ -n "${TOKEN:-}" ] && echo yes || echo no)"
BASE="http://100.88.154.1:8080"
for JOB in nova-fox-e2e nova-fox-e2e-p2dig-probe55 nova-fox-e2e-gdial-probe nova-fox-e2e-t1place-probe nova-fox-e2e-t3lite nova-fox-e2e-t2tunnel nova-fox-e2e-w1narr-probe nova-fox-e2e-w2door nova-fox-e2e-w3keys nova-fox-e2e-mp1 nova-fox-e2e-w4gear nova-fox-e2e-f1f2-probe; do
  printf "%s lastBuild: " "$JOB"
  curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/lastBuild/api/json" | python3 -c 'import sys,json; d=json.load(sys.stdin); print(d.get("number"), d.get("result"), d.get("building"))' 2>&1
done
echo "=== QUEUE ==="
curl -s -u "builders:$TOKEN" "$BASE/queue/api/json" | python3 -c 'import sys,json; d=json.load(sys.stdin); print("items", len(d.get("items") or []))' 2>&1
echo "=== nova-fox-e2e lastBuild detail ==="
LB=$(curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/lastBuild/api/json" | python3 -c 'import sys,json; print(json.load(sys.stdin).get("number"))' 2>/dev/null)
echo "lastBuild_number=$LB"
if [ -n "$LB" ]; then
curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/$LB/api/json" | python3 -c 'import sys,json; d=json.load(sys.stdin); print("number",d.get("number"),"result",d.get("result"),"building",d.get("building"),"duration",d.get("duration")); [print("param",p.get("name"),p.get("value")) for a in d.get("actions") or [] for p in (a.get("parameters") or [])]' 2>&1
curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/$LB/consoleText" > /tmp/nf-e2e-last-console.txt 2>&1; echo "console_bytes=$(stat -c %s /tmp/nf-e2e-last-console.txt 2>/dev/null)"; grep -E "FAIL|passed|failed" /tmp/nf-e2e-last-console.txt | head -40
fi
