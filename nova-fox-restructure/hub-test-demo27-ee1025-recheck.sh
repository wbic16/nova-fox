#!/bin/bash
date '+hub: %F %T %Z'
systemctl show jenkins -p ActiveEnterTimestamp -p MainPID --value 2>/dev/null | head
ENTER=$(systemctl show jenkins -p ActiveEnterTimestamp --value 2>/dev/null); NOW=$(date +%s); EP=$(date -d "$ENTER" +%s 2>/dev/null || echo 0); echo "up_seconds: $((NOW-EP)) up_minutes: $(( (NOW-EP)/60 ))"
pgrep -af 'cdp_test3' || echo "no cdp_test3 running"
sudo cat /var/lib/jenkins/queue.xml 2>/dev/null | head -c 500; echo
sudo ls -1 /var/lib/jenkins/jobs/nova-fox-e2e-demo27/builds/ 2>/dev/null | sort -n
