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
