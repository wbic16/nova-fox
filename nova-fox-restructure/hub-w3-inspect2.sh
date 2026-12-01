#!/bin/bash
set -u
TOKEN=$(grep -oP 'builders_api_token:\s*\K\S+' /root/ldap-credentials.txt 2>/dev/null || sudo grep -oP 'builders_api_token:\s*\K\S+' /root/ldap-credentials.txt 2>/dev/null)
BASE="http://100.88.154.1:8080"
JOB="nova-fox-e2e-w3keys"
echo "=== JOB api raw head ==="
curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/api/json" | head -c 2000; echo
echo "=== JOB properties ==="
curl -s -u "builders:$TOKEN" "$BASE/job/$JOB/api/json?tree=property" | python3 -m json.tool 2>&1 | head -100
echo "=== full config.xml ==="
cat /tmp/w3-config.xml
echo "=== area tree ==="
ls -ld /home/wbic16/nf-env/areas/w3keys/builds/demo57 2>&1
sha256sum /home/wbic16/nf-env/areas/w3keys/builds/demo57/index.html 2>&1
ls -l /home/wbic16/nf-env/areas/w3keys/builds/demo57/probe-w3.mjs 2>&1
grep -n "URL" /home/wbic16/nf-env/areas/w3keys/builds/demo57/probe-w3.mjs 2>&1 | head -40
echo "=== w3-setup.py perms fix check ==="
grep -n "0644\|0o644\|chmod" /home/wbic16/w3-setup.py 2>&1 | head -20; ls -l /tmp/w3-setup.json 2>&1
echo "=== demo64 elsewhere? ==="
find /home/wbic16 -maxdepth 4 -type d -name demo64 2>/dev/null | head -20
ls /home/wbic16/nf-repo/builds/ 2>&1 | tail -20
cd /home/wbic16/nf-repo && git branch -a 2>&1 | head; git log --all --oneline --grep=3533 2>&1 | head; git cat-file -t 3533a9817b9a2f9953311440691f1f67b9f9f8df 2>&1; git log --oneline -3 3533a9817b9a2f9953311440691f1f67b9f9f8df 2>&1 | head
