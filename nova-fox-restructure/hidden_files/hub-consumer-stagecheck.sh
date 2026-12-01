#!/bin/bash
if [ "$(hostname)" != "aletheia-core" ]; then
  exec ~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash -s < "$0"
fi
set +e
echo "EE=$(( ($(date +%s) - 1795327200)/420 + 1 ))"
ssh -o BatchMode=yes -o ConnectTimeout=20 wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html; wc -c ~/fox-phext-launch/site/index.html; grep -o NF_SHIP_EE:[0-9]* ~/fox-phext-launch/site/index.html | head -1; ls -d ~/fox-phext-launch/site.bak-* 2>/dev/null | tail -5' </dev/null 2>&1
echo "--- jenkins 52 building? ---"
grep -a '<result>' /var/lib/jenkins/jobs/nova-fox-e2e/builds/52/build.xml | head -3
ls -l /var/lib/jenkins/workspace/nova-fox-e2e@tmp/durable-bbbbd9e9/jenkins-result.txt 2>&1
ps aux | grep nova-fox-e2e-runner | grep -v grep
