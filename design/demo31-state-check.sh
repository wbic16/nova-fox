#!/bin/bash
TOKEN=$(sudo grep ^builders_api_token: /root/ldap-credentials.txt | cut -d' ' -f2)
echo "== probe lastBuild =="
curl -s -u "builders:$TOKEN" "http://127.0.0.1:8080/job/nova-fox-e2e-demo31-probe/lastBuild/api/json?tree=number,result,building,duration"
echo
echo "== full-suite job exists? =="
curl -s -u "builders:$TOKEN" "http://127.0.0.1:8080/job/nova-fox-e2e-demo31/api/json?tree=name" | head -c 200
echo
echo "== nf-repo state =="
cd ~/nf-repo && git log --oneline -3 && git status --porcelain | head -5
echo "== demo31 tree =="
ls ~/nf-repo/builds/demo31/ | head
sha256sum ~/nf-repo/builds/demo31/index.html 2>/dev/null
echo "== queue =="
curl -s -u "builders:$TOKEN" "http://127.0.0.1:8080/queue/api/json?tree=items[task[name]]" | head -c 300
echo
