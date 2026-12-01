#!/bin/bash
set -u
date '+hub time: %F %T %Z'
echo "=== jenkins service state ==="
systemctl show jenkins -p SubState -p ActiveEnterTimestamp -p ExecMainStartTimestamp
echo "=== journal: jenkins restarts today 18:00+ ==="
sudo journalctl -u jenkins --since '2026-11-26 18:00' --no-pager 2>/dev/null | grep -iE 'start|stop' | tail -n 10
echo "=== other job builds ==="
sudo ls /var/lib/jenkins/jobs/nova-fox-e2e/builds/ 2>/dev/null
for n in 1 2 3; do
  f=/var/lib/jenkins/jobs/nova-fox-e2e/builds/$n/build.xml
  sudo test -f "$f" && echo "nova-fox-e2e #$n: $(sudo grep -o '<result>[A-Z]*</result>' $f | head -n1) $(sudo grep -o '<duration>[0-9]*</duration>' $f | head -n1)"
done
echo "=== my build log: lines + any kill/error markers ==="
L=/var/lib/jenkins/jobs/nova-fox-e2e-demo25/builds/1/log
sudo wc -l "$L"
sudo grep -inE 'abort|kill|terminated|exception|error' "$L" | tail -n 8 | cut -c1-250
echo "=== tee log on hub /tmp ==="
ls -la /tmp/nova-fox-e2e-demo25.log 2>/dev/null; tail -n 3 /tmp/nova-fox-e2e-demo25.log 2>/dev/null | cut -c1-250
echo "=== DONE ==="
