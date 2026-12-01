#!/bin/bash
echo "== hub-japi.sh =="
cat ~/hub-japi.sh 2>/dev/null || find / -maxdepth 4 -name 'hub-japi.sh' 2>/dev/null | head -3
echo "== jenkins processes/ports =="
ss -tlnp 2>/dev/null | grep -E '808|jenkins' | head -5
ps aux | grep -i jenkins | grep -v grep | head -2
echo "== demo31 index =="
stat -c '%s bytes' ~/nf-repo/builds/demo31/index.html
grep -c 'NF_SHIP_EE' ~/nf-repo/builds/demo31/index.html
grep -o 'NF_SHIP_EE:[0-9]*' ~/nf-repo/builds/demo31/index.html | head -1
echo "== origin/exo head =="
cd ~/nf-repo && git ls-remote origin exo | head -2
echo "== demo31 probe build dir =="
ls /var/lib/jenkins/jobs/nova-fox-e2e-demo31-probe/builds/ 2>/dev/null
cat /var/lib/jenkins/jobs/nova-fox-e2e-demo31-probe/builds/1/build.xml 2>/dev/null | grep -E '<result>|<duration>' | head -3
tail -5 /var/lib/jenkins/jobs/nova-fox-e2e-demo31-probe/builds/1/log 2>/dev/null
