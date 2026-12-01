#!/bin/bash
set -u
date '+hub local: %F %T %Z'
python3 -c "import time; now=int(time.time()); print('EE_calc', (now-1795327200)//420+1)"
systemctl show jenkins -p MainPID -p ActiveEnterTimestamp -p ExecMainStartTimestamp
ENTER=$(systemctl show jenkins -p ActiveEnterTimestamp --value); NOW=$(date +%s); EP=$(date -d "$ENTER" +%s); echo "up_seconds: $((NOW-EP))"
for W in 30 60; do
  echo "--- systemd Started/Stopped lines last ${W}min ---"
  sudo journalctl -u jenkins --since "$W minutes ago" --no-pager 2>/dev/null | grep -E 'systemd\[1\]: (Started|Stopped|Stopping|Starting) jenkins' || echo none
  echo "systemd_started_count_${W}min: $(sudo journalctl -u jenkins --since "$W minutes ago" --no-pager 2>/dev/null | grep -c 'systemd\[1\]: Started jenkins' || true)"
  echo "systemd_stopped_count_${W}min: $(sudo journalctl -u jenkins --since "$W minutes ago" --no-pager 2>/dev/null | grep -c 'systemd\[1\]: Stopped jenkins' || true)"
done
echo "--- cdp ---"; pgrep -af cdp_test3 || echo "no cdp_test3 running"
echo "--- queue ---"; sudo cat /var/lib/jenkins/queue.xml
echo "--- builds ---"; sudo ls -1 /var/lib/jenkins/jobs/nova-fox-e2e-demo27/builds/ | sort -n
echo "--- invariants after ---"
cd /home/wbic16/nf-repo; echo "HEAD: $(git rev-parse HEAD)"; git status --porcelain | head -n 20
cd builds/demo27; echo "sha: $(sha256sum index.html | awk '{print $1}') size: $(stat -c '%s' index.html)"; grep -o 'NF_SHIP_EE:[0-9]*' index.html | sort | uniq -c
