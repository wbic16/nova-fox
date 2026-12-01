#!/bin/bash
set +e
TOKEN=$(python3 -c "
import subprocess
try: raw=open('/root/ldap-credentials.txt').read()
except Exception: raw=subprocess.run(['sudo','-n','cat','/root/ldap-credentials.txt'],capture_output=True,text=True).stdout
for line in raw.splitlines():
    if 'builders_api_token:' in line:
        print(line.split('builders_api_token:',1)[1].strip()); break
")
BN=$(cat /tmp/nf-ee1732-build.txt); echo "BUILD_NUMBER=$BN"
for i in $(seq 1 60); do
  J=$(curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/$BN/api/json")
  echo "$J" | python3 -c "import sys,json; d=json.load(sys.stdin); print('building',d.get('building'),'result',d.get('result'),'dur',d.get('duration'))" 2>/dev/null || echo "poll $i parse-fail"
  B=$(echo "$J" | python3 -c "import sys,json; print(json.load(sys.stdin).get('building'))" 2>/dev/null)
  [ "$B" = "False" ] && break
  sleep 15
done
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/$BN/consoleText" > /tmp/e2e-ee1732-console.txt
echo "console_bytes=$(wc -c < /tmp/e2e-ee1732-console.txt)"
grep -a "E2E-SUMMARY" /tmp/e2e-ee1732-console.txt | tail -3
echo "FAIL_LINES:"; grep -a "FAIL" /tmp/e2e-ee1732-console.txt | head -10
tail -3 /tmp/e2e-ee1732-console.txt
echo "=== POLL DONE ==="
