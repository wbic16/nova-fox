#!/bin/bash
set -u
echo "=== queue ==="
sudo cat /var/lib/jenkins/queue.xml 2>/dev/null | grep -c '<item>' || echo "no queue file"
echo "=== any build currently building? (latest build.xml per job) ==="
for d in /var/lib/jenkins/jobs/*/builds; do
  latest=$(sudo ls -t "$d" 2>/dev/null | grep -E '^[0-9]+$' | head -n 1)
  [ -n "$latest" ] && echo "$(dirname $d | xargs basename) #$latest building=$(sudo grep -o '<building>[a-z]*</building>' "$d/$latest/build.xml" 2>/dev/null | head -n 1) result=$(sudo grep -o '<result>[A-Z]*</result>' "$d/$latest/build.xml" 2>/dev/null | head -n 1)"
done
echo "=== executors busy? node monitors ==="
pgrep -af 'java.*jenkins' | head -n 2
echo "=== jenkins service ==="
systemctl show jenkins -p ActiveEnterTimestamp -p SubState 2>/dev/null
echo "=== DONE ==="
