#!/bin/bash
set +e
TOKEN=$(sudo grep -E "^builders_api_token:" /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/^builders_api_token:[[:space:]]*//')
if [ -z "$TOKEN" ]; then TOKEN=$(grep -E "^builders_api_token:" /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/^builders_api_token:[[:space:]]*//'); fi
echo "token_present=$([ -n "$TOKEN" ] && echo yes || echo no)"
mkdir -p /tmp/nf1376
for BN in 59 60 61 62; do
  curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/$BN/api/json" -o /tmp/nf1376/j$BN.json
  python3 -c "import json; d=json.load(open('/tmp/nf1376/j$BN.json')); print($BN, d.get('result'), d.get('duration')); [print(' param',a.get('name'),a.get('value')) for a in (d.get('actions') or []) for a in ([a] if isinstance(a,dict) else []) if False]; import sys; print([ (p.get('name'),p.get('value')) for act in d.get('actions',[]) if act and act.get('parameters') for p in act['parameters']])"
  curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/$BN/consoleText" -o /tmp/nf1376/console$BN.txt
  echo "console $BN lines $(wc -l < /tmp/nf1376/console$BN.txt)"
  grep -E "E2E-SUMMARY" /tmp/nf1376/console$BN.txt | tail -3
done
echo "=== FAIL context #60 (grep -n -B2 -A15 touch) ==="
grep -n "touch\|flip\|Ashfall" /tmp/nf1376/console60.txt | head -120
