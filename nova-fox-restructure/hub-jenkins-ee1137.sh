#!/bin/bash
set -u
TOKEN=$(sudo -n cat /root/ldap-credentials.txt 2>/dev/null | grep -o 'builders_api_token:.*' | head -1 | sed 's/builders_api_token:[[:space:]]*//')
echo "token_present=$([ -n "${TOKEN:-}" ] && echo yes || echo no)"
BASE="http://100.88.154.1:8080"
for JOB in nova-fox-e2e nova-fox-e2e-p2dig-probe55 nova-fox-e2e-gdial-probe nova-fox-e2e-t1place-probe nova-fox-e2e-t3lite nova-fox-e2e-t2tunnel nova-fox-e2e-w1narr-probe; do
  echo "--- $JOB lastBuild (no tree) ---"
  curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/lastBuild/api/json" | python3 -c 'import sys,json; d=json.load(sys.stdin); print(d.get("number"), d.get("result"), d.get("building"))' 2>&1
  echo "--- $JOB job api (no tree) ---"
  curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/api/json" | python3 -c 'import sys,json; d=json.load(sys.stdin); lb=d.get("lastBuild") or {}; print("lastBuild", lb.get("number")); b=d.get("builds") or []; print("builds", [(x.get("number")) for x in b[:3]])' 2>&1
done
echo "=== QUEUE no-tree ==="
curl -s -u "builders:$TOKEN" "$BASE/queue/api/json" | python3 -c 'import sys,json; d=json.load(sys.stdin); print("items", len(d.get("items") or []))' 2>&1
echo "=== nova-fox-e2e #26 detail ==="
curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/26/api/json" | python3 -c 'import sys,json; d=json.load(sys.stdin); print("number",d.get("number"),"result",d.get("result"),"building",d.get("building"),"duration",d.get("duration"),"timestamp",d.get("timestamp")); [print("param",p.get("name"),p.get("value")) for a in d.get("actions") or [] for p in (a.get("parameters") or [])]; print("causes",[c.get("shortDescription") for a in d.get("actions") or [] for c in (a.get("causes") or [])])' 2>&1
echo "--- #26 console FAIL/pass lines (tail scan) ---"
curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/26/consoleText" > /tmp/nf-e2e-26-console.txt 2>&1; echo "console_bytes=$(stat -c %s /tmp/nf-e2e-26-console.txt 2>/dev/null)"; grep -E "FAIL|passed|failed" /tmp/nf-e2e-26-console.txt | head -80
echo "--- #25 console FAIL lines for baseline compare ---"
curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/25/consoleText" > /tmp/nf-e2e-25-console.txt 2>&1; grep -E "FAIL|passed|failed" /tmp/nf-e2e-25-console.txt | head -80
