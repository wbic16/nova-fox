#!/bin/bash
if [ "$(hostname)" != "aletheia-core" ]; then
  exec ~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash -s < "$0"
fi
set +e
echo "EE=$(( ($(date +%s) - 1795327200)/420 + 1 )) now=$(date -u +%FT%TZ)"
J=/var/lib/jenkins/jobs/nova-fox-e2e/builds/52
ls -la $J 2>&1
echo "--- build.xml head ---"
grep -a -E '<result>|<timestamp>|<duration>|<building>' $J/build.xml 2>/dev/null | head
grep -a -A3 '<name>TREE</name>' $J/build.xml 2>/dev/null | head -20
grep -a -A3 '<name>PORT</name>' $J/build.xml 2>/dev/null | head -20
echo "--- log tail ---"
tail -n 100 $J/log 2>/dev/null
echo "--- workspace runner ps ---"
ps aux | grep -E 'nova-fox|cdp_test|chrome' | grep -v grep | head -40
echo "--- jenkins queue/api via on-disk ---"
ls /var/lib/jenkins/jobs/nova-fox-e2e/builds/52/ 2>/dev/null
cat /var/lib/jenkins/jobs/nova-fox-e2e/nextBuildNumber
