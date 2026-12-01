#!/bin/bash
set -u
TOKEN=$(grep -oP 'builders_api_token:\s*\K\S+' /root/ldap-credentials.txt 2>/dev/null || sudo grep -oP 'builders_api_token:\s*\K\S+' /root/ldap-credentials.txt 2>/dev/null)
echo "token_present=$([ -n "${TOKEN:-}" ] && echo yes || echo no)"
BASE="http://100.88.154.1:8080"
for JOB in nova-fox-e2e-w3keys nova-fox-e2e-mp1; do
  echo "=== $JOB lastBuild detail ==="
  LB=$(curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/lastBuild/api/json" | python3 -c 'import sys,json; print(json.load(sys.stdin).get("number"))' 2>/dev/null)
  echo "number=$LB"
  curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/$LB/api/json" | python3 -c 'import sys,json; d=json.load(sys.stdin); print("result",d.get("result"),"building",d.get("building"),"duration",d.get("duration")); [print("param",p.get("name"),p.get("value")) for a in d.get("actions") or [] for p in (a.get("parameters") or [])]' 2>&1
  curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/$LB/consoleText" > /tmp/nf-$JOB-console.txt 2>&1; echo "console_bytes=$(stat -c %s /tmp/nf-$JOB-console.txt 2>/dev/null)"; grep -E "FAIL|PASS|passed|failed|SUMMARY" /tmp/nf-$JOB-console.txt | head -50; tail -5 /tmp/nf-$JOB-console.txt
done
