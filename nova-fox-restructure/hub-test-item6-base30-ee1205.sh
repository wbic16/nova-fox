#!/bin/bash
set -u
TOKEN=$(grep -oP 'builders_api_token:\s*\K\S+' /root/ldap-credentials.txt 2>/dev/null || sudo grep -oP 'builders_api_token:\s*\K\S+' /root/ldap-credentials.txt 2>/dev/null)
BASE="http://100.88.154.1:8080"
for BN in 30 31; do
  curl -s -u "builders:$TOKEN" "$BASE/job/nova-fox-e2e/$BN/consoleText" > /tmp/nf-e2e-$BN.txt
  echo "=== BUILD $BN FAIL NAMES ==="
  grep -E "FAIL " /tmp/nf-e2e-$BN.txt | sed -E 's/.*FAIL  //' | sed -E 's/ \{.*$//; s/ (ashfall|nova)$//' | sort
  echo "--- summary ---"; grep -E "passed," /tmp/nf-e2e-$BN.txt | tail -1
done
echo "=== DIFF 30 vs 31 (normalized names) ==="
for BN in 30 31; do grep -E "FAIL " /tmp/nf-e2e-$BN.txt | sed -E 's/.*FAIL  //' | sed -E 's/ \{.*$//; s/ (ashfall|nova)$//' | sort > /tmp/nf-fails-$BN.txt; done
diff /tmp/nf-fails-30.txt /tmp/nf-fails-31.txt && echo "IDENTICAL_FAILURE_SETS"
echo "=== staging/webroot unchanged check ==="
timeout 30 ssh -o BatchMode=yes -o ConnectTimeout=15 wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c; grep -o "NF_SHIP_EE:[0-9]*" /sites/web/fox.phext.io/index.html | sort | uniq -c' 2>&1
echo "EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
