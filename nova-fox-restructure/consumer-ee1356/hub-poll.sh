#!/bin/bash
set +e
TOKEN=$(sudo -n grep -E "^builders_api_token:" /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/^builders_api_token:[[:space:]]*//')
if [ -z "${TOKEN:-}" ]; then TOKEN=$(grep -E "^builders_api_token:" /root/ldap-credentials.txt 2>/dev/null | head -1 | sed 's/^builders_api_token:[[:space:]]*//'); fi
BN=55
for i in $(seq 1 80); do
  J=$(curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/$BN/api/json" 2>/dev/null)
  echo "$J" | python3 -c "import sys,json; d=json.load(sys.stdin); print('building',d.get('building'),'result',d.get('result'),'duration',d.get('duration'))" 2>/dev/null || echo "poll $i parse fail"
  B=$(echo "$J" | python3 -c "import sys,json; print(json.load(sys.stdin).get('building'))" 2>/dev/null)
  if [ "$B" = "False" ]; then echo "DONE"; echo "$J" > /tmp/nf1356-build55.json; break; fi
  sleep 15
done
echo "--- console tail / summary ---"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/$BN/consoleText" > /tmp/nf1356-55-console.txt 2>/dev/null
wc -l /tmp/nf1356-55-console.txt
grep -E "E2E-SUMMARY|passed|failed" /tmp/nf1356-55-console.txt | tail -20
echo "--- FAIL lines ---"
grep -E "FAIL|not ok|✗" /tmp/nf1356-55-console.txt | head -100
echo "--- full fail extraction ---"
python3 - <<'PY'
import re
txt=open('/tmp/nf1356-55-console.txt').read()
# Look for patterns used in prior logs
for line in txt.splitlines():
    if 'FAIL' in line or line.strip().startswith('not ok'):
        print(line)
PY
ls -l /var/lib/jenkins/jobs/nova-fox-e2e/builds/55/ 2>/dev/null
cat /var/lib/jenkins/jobs/nova-fox-e2e/builds/55/log 2>/dev/null | grep -E "E2E-SUMMARY" | tail
