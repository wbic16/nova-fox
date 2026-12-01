#!/bin/bash
set -u
date '+hub time: %F %T %Z'
echo "=== jenkins service ==="
systemctl show jenkins -p SubState -p ActiveState -p ActiveEnterTimestamp -p ExecMainStartTimestamp -p MainPID || true
ENTER=$(systemctl show jenkins -p ActiveEnterTimestamp --value 2>/dev/null)
ENTER_EPOCH=$(date -d "$ENTER" +%s 2>/dev/null || echo 0)
NOW=$(date +%s)
echo "jenkins_up_seconds: $((NOW-ENTER_EPOCH))"
echo "=== journal stops/starts since 19:00 ==="
sudo journalctl -u jenkins --since '2026-11-26 19:00:00' --no-pager 2>/dev/null | grep -E 'Stopped|Started|Stopping|Starting' || echo "none"
echo "=== journal last 40 lines ==="
sudo journalctl -u jenkins -n 40 --no-pager 2>/dev/null | tail -n 40
echo "=== cdp processes ==="
pgrep -af 'cdp_test3' || echo "no cdp_test3 running"
pgrep -af 'jenkins' | head -n 20 || true
echo "=== queue ==="
sudo grep -c '<item>' /var/lib/jenkins/queue.xml 2>/dev/null || echo "queue unreadable"
echo "=== demo27 builds 4/5 finished lines ==="
for n in 4 5; do echo "--- build $n ---"; sudo grep '^Finished:' /var/lib/jenkins/jobs/nova-fox-e2e-demo27/builds/$n/log 2>/dev/null || echo "no Finished line"; sudo ls -l /var/lib/jenkins/jobs/nova-fox-e2e-demo27/builds/$n/ 2>/dev/null; done
echo "=== demo28-touch latest ==="
sudo ls -lt /var/lib/jenkins/jobs/nova-fox-e2e-demo28-touch/builds/ 2>/dev/null | head
for d in /var/lib/jenkins/jobs/nova-fox-e2e-demo28-touch/builds/[0-9]*; do n=$(basename "$d"); echo "touch build $n: result=$(sudo grep -o '<result>[A-Z]*</result>' $d/build.xml 2>/dev/null | head -n1) finished=$(sudo grep -c '^Finished:' $d/log 2>/dev/null) logmtime=$(sudo stat -c '%y' $d/log 2>/dev/null)"; done
echo "=== all jobs no-result check with Finished fallback ==="
for j in /var/lib/jenkins/jobs/*/; do jn=$(basename "$j"); latest=$(sudo ls -t "$j/builds" 2>/dev/null | grep -E '^[0-9]+$' | head -n1); if [ -n "$latest" ]; then if sudo grep -q '<result>' "$j/builds/$latest/build.xml" 2>/dev/null; then echo "$jn #$latest finished-result"; elif sudo grep -q '^Finished:' "$j/builds/$latest/log" 2>/dev/null; then echo "$jn #$latest finished-log-only (no build.xml)"; else echo "$jn #$latest NO-RESULT NO-FINISHED -- possibly running"; sudo ls -l "$j/builds/$latest/log" 2>/dev/null; sudo tail -n 5 "$j/builds/$latest/log" 2>/dev/null; fi; fi; done
echo "=== DONE ==="
