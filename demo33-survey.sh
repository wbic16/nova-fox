#!/bin/bash
echo "== nf-env =="
ls ~/nf-env/ 2>/dev/null
echo "== nf-repo =="
cd ~/nf-repo 2>/dev/null && git log --oneline -3 && git status --porcelain | head -5
echo "== origin/exo =="
git ls-remote origin exo 2>/dev/null | head -2
echo "== awsbox staging =="
ssh -o StrictHostKeyChecking=accept-new wbic16@100.78.221.38 'ls -la ~/fox-phext-launch/site/ | head -20; sha256sum ~/fox-phext-launch/site/index.html 2>/dev/null' 2>&1 | head -25
echo "== jenkins queue =="
TOKEN=$(sudo grep ^builders_api_token: /root/ldap-credentials.txt | cut -d' ' -f2)
curl -s -u "builders:$TOKEN" "http://100.88.154.1:8080/queue/api/json?tree=items[task[name],why]" | head -c 400
echo
echo "== hub disk/tmp =="
df -h /tmp | tail -1
