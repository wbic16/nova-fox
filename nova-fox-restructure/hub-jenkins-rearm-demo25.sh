#!/bin/bash
set -u
date '+hub time: %F %T %Z'
echo "=== running builds right now? ==="
pgrep -af 'cdp_test3' | head -n 3 || echo "no cdp_test3 running"
sudo cat /var/lib/jenkins/queue.xml 2>/dev/null | grep -c '<item>' || echo "queue empty/absent"
for j in nova-fox-e2e nova-fox-e2e-demo25; do
  d=/var/lib/jenkins/jobs/$j/builds
  latest=$(sudo ls -t "$d" 2>/dev/null | grep -E '^[0-9]+$' | head -n 1)
  if [ -n "$latest" ]; then
    if sudo grep -q '<result>' "$d/$latest/build.xml" 2>/dev/null; then echo "$j #$latest: finished $(sudo grep -o '<result>[A-Z]*</result>' $d/$latest/build.xml | head -n1)"
    else echo "$j #$latest: RUNNING (no result yet)"; fi
  fi
done
echo "=== DONE ==="
