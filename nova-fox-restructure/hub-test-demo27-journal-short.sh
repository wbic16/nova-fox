#!/bin/bash
set -u
date '+hub time: %F %T %Z'
systemctl show jenkins -p ActiveEnterTimestamp -p ExecMainStartTimestamp
echo "up_seconds: $(( $(date +%s) - $(date -d "$(systemctl show jenkins -p ActiveEnterTimestamp --value)" +%s) ))"
echo "=== systemd stop/start 22:50-23:15 ==="
sudo journalctl -u jenkins --since '2026-11-26 22:50:00' --no-pager 2>/dev/null | grep -E 'systemd\[1\]: (Stopped|Started|Stopping|Starting) jenkins' || echo none
echo "=== cdp ==="; pgrep -af 'cdp_test3' || echo "no cdp_test3 running"
echo "=== queue items ==="; sudo grep -c '<item>' /var/lib/jenkins/queue.xml 2>/dev/null || echo 0
echo "=== demo27 timer spec ==="; sudo grep -A2 '<spec>' /var/lib/jenkins/jobs/nova-fox-e2e-demo27/config.xml | head
echo "=== demo27 builds ==="; sudo ls -lt /var/lib/jenkins/jobs/nova-fox-e2e-demo27/builds/ | head
echo "=== DONE ==="
