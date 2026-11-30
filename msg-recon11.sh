#!/bin/bash
cd ~/nf-env/areas/demo43/builds/demo43 || exit 1
grep -n "read(\|_built_module3\|world.js\|game3.js" build3.py | head -25
echo "== how demo35 jenkins job is configured =="
sudo cat /var/lib/jenkins/jobs/nova-fox-e2e-demo35-probe/config.xml 2>/dev/null | head -40 || cat /var/lib/jenkins/jobs/nova-fox-e2e-demo35-probe/config.xml 2>/dev/null | head -40
