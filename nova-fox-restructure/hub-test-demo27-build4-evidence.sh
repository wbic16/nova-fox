#!/bin/bash
set -u
B=/var/lib/jenkins/jobs/nova-fox-e2e-demo27/builds/4
date '+hub time: %F %T %Z'
echo "=== build4 dir ==="; sudo ls -la "$B" || echo "no build4 dir"
echo "=== build4 log FULL ==="; sudo cat "$B/log" 2>/dev/null || echo "no log"
echo "=== jenkins service ==="; systemctl show jenkins -p SubState -p ActiveState -p ActiveEnterTimestamp -p ExecMainStartTimestamp || true
echo "=== jenkins journal 21:30-21:45 ==="; sudo journalctl -u jenkins --since '2026-11-26 21:30:00' --until '2026-11-26 21:45:00' --no-pager 2>/dev/null | tail -n 60 || echo "no journal access"
echo "=== running cdp_test3? ==="; pgrep -af 'cdp_test3' || echo "no cdp_test3 running"
echo "=== all jobs latest ==="
for j in /var/lib/jenkins/jobs/*/; do jn=$(basename "$j"); latest=$(sudo ls -t "$j/builds" 2>/dev/null | grep -E '^[0-9]+$' | head -n1); if [ -n "$latest" ]; then if sudo grep -q '<result>' "$j/builds/$latest/build.xml" 2>/dev/null; then echo "$jn #$latest finished: $(sudo grep -o '<result>[A-Z]*</result>' $j/builds/$latest/build.xml | head -n1)"; else echo "$jn #$latest NO-RESULT"; fi; fi; done
echo "=== demo27 builds ==="; sudo ls -lt /var/lib/jenkins/jobs/nova-fox-e2e-demo27/builds/
echo "=== config triggers now ==="; sudo grep -A4 -i triggers /var/lib/jenkins/jobs/nova-fox-e2e-demo27/config.xml | head -n 10
echo "=== DONE ==="
