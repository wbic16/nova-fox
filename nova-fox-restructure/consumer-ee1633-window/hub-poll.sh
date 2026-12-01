#!/bin/bash
set +e
echo "=== CONSUMER EE1633 POLL START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
RAW=$(sudo -n cat /root/ldap-credentials.txt 2>/dev/null || cat /root/ldap-credentials.txt 2>/dev/null || true)
TOKEN=$(printf '%s' "$RAW" | grep 'builders_api_token:' | head -1 | sed 's/.*builders_api_token:[[:space:]]*//;s/[[:space:]]*$//')
[ -z "$TOKEN" ] && TOKEN=$(printf '%s' "$RAW" | awk -F: '/builders_api_token/{gsub(/[[:space:]]/,"",$2); print $2}' | head -1)
BN=$(cat /tmp/nf-ee1633-build.txt 2>/dev/null); echo "BN=$BN"
[ -z "$BN" ] && echo "NO_BUILD_NUMBER_ABORT" && exit 1
for i in $(seq 1 110); do
  J=$(curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/$BN/api/json" 2>/dev/null)
  echo "$J" | python3 -c "import sys,json; d=json.load(sys.stdin); print('poll building',d.get('building'),'result',d.get('result'),'duration',d.get('duration'))" 2>/dev/null || echo "poll $i parse fail"
  B=$(echo "$J" | python3 -c "import sys,json; print(json.load(sys.stdin).get('building'))" 2>/dev/null)
  if [ "$B" = "False" ]; then echo "DONE"; break; fi
  sleep 15
done
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/$BN/api/json" | python3 -c "import sys,json; d=json.load(sys.stdin); print('FINAL number',d.get('number'),'result',d.get('result'),'duration_ms',d.get('duration'))"
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/job/nova-fox-e2e/$BN/consoleText" > /tmp/e2e-build-console.txt 2>/dev/null
cp /tmp/e2e-build-console.txt "/tmp/e2e${BN}-console.txt" 2>/dev/null
wc -l /tmp/e2e-build-console.txt
grep -E "E2E-SUMMARY" /tmp/e2e-build-console.txt | tail -5
echo "--- FAIL lines ---"
grep -E "FAIL|not ok" /tmp/e2e-build-console.txt | head -100; echo "fail_grep_done"
echo "--- console-close resume leg ---"
grep -n "play resumes unbroken" /tmp/e2e-build-console.txt | head -3
echo "=== POLL DONE ==="
