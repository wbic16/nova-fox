#!/bin/bash
set -u
date '+hub time: %F %T %Z'
echo "=== jenkins service ==="; systemctl show jenkins -p SubState -p ActiveState 2>/dev/null || true
echo "=== running cdp_test3? ==="; pgrep -af 'cdp_test3' || echo "no cdp_test3 running"
echo "=== queue ==="; sudo cat /var/lib/jenkins/queue.xml 2>/dev/null | grep -c '<item>' || echo "queue empty/absent"
echo "=== job config spec/pin ==="; sudo grep -E 'canRoam|assignedNode|<spec>' /var/lib/jenkins/jobs/nova-fox-e2e-demo25/config.xml || true
echo "=== builds list ==="; sudo ls -lt /var/lib/jenkins/jobs/nova-fox-e2e-demo25/builds/ 2>/dev/null | head -n 20
for d in /var/lib/jenkins/jobs/nova-fox-e2e-demo25/builds/[0-9]*; do
  n=$(basename "$d")
  if sudo test -f "$d/build.xml"; then
    if sudo grep -q '<result>' "$d/build.xml" 2>/dev/null; then echo "build $n: $(sudo grep -o '<result>[A-Z]*</result>' $d/build.xml | head -n1) $(sudo grep -o '<duration>[0-9]*</duration>' $d/build.xml | head -n1)"
    else echo "build $n: RUNNING (no result)"; fi
  else echo "build $n: no build.xml"; fi
done
echo "=== other jobs running check (all jobs latest) ==="
for j in /var/lib/jenkins/jobs/*/; do jn=$(basename "$j"); latest=$(sudo ls -t "$j/builds" 2>/dev/null | grep -E '^[0-9]+$' | head -n1); if [ -n "$latest" ]; then if sudo grep -q '<result>' "$j/builds/$latest/build.xml" 2>/dev/null; then echo "$jn #$latest finished"; else echo "$jn #$latest RUNNING"; fi; fi; done
echo "=== DONE ==="
