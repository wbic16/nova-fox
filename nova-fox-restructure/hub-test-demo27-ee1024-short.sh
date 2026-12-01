#!/bin/bash
date '+hub: %F %T %Z'
python3 -c "import time; now=int(time.time()); print('EE', (now-1795327200)//420+1)"
systemctl show jenkins -p MainPID -p ActiveEnterTimestamp -p ExecMainStartTimestamp
ENTER=$(systemctl show jenkins -p ActiveEnterTimestamp --value); E=$(date -d "$ENTER" +%s); N=$(date +%s); echo "up_seconds: $((N-E))"
echo "systemd Started/Stopped pairs last 60m:"
sudo journalctl -u jenkins --since "60 minutes ago" --no-pager 2>/dev/null | grep -E 'systemd\[1\]: (Started|Stopped|Stopping) jenkins' 
echo "count_systemd_events_60m: $(sudo journalctl -u jenkins --since '60 minutes ago' --no-pager 2>/dev/null | grep -cE 'systemd\[1\]: (Started|Stopped) jenkins')"
echo "cdp_processes:"
pgrep -af 'cdp_test3' || echo "none"
echo "queue_item_count: $(sudo grep -c '<item>' /var/lib/jenkins/queue.xml 2>/dev/null)"
echo "queue_tasks:"
sudo grep -o '<task>[^<]*</task>' /var/lib/jenkins/queue.xml 2>/dev/null | head -20
sudo grep -o 'nova-fox[^<]*' /var/lib/jenkins/queue.xml 2>/dev/null | sort | uniq -c | head -20
echo "demo27_builds: $(sudo ls -1 /var/lib/jenkins/jobs/nova-fox-e2e-demo27/builds/ 2>/dev/null | grep -E '^[0-9]+$' | sort -n | tr '\n' ' ')"
cd /home/wbic16/nf-repo; echo "HEAD: $(git rev-parse HEAD)"; echo "status_demo: $(git status --porcelain -- builds/demo20 builds/demo23 builds/demo25 builds/demo27 | wc -l) lines; demo21: $(git status --porcelain -- builds/demo21)"
