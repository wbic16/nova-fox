#!/bin/bash
set -eu
CFG=/var/lib/jenkins/jobs/nova-fox-e2e/config.xml
echo "=== idle re-check ==="
sudo cat /var/lib/jenkins/queue.xml 2>/dev/null | grep -c '<item>' || echo "queue empty/absent"
for d in /var/lib/jenkins/jobs/*/builds; do
  latest=$(sudo ls -t "$d" 2>/dev/null | grep -E '^[0-9]+$' | head -n 1)
  [ -n "$latest" ] && sudo grep -q '<result>' "$d/$latest/build.xml" 2>/dev/null || echo "POSSIBLY RUNNING: $d #$latest"
done
echo "=== built-in node labels in config ==="
sudo grep -o '<label>[^<]*</label>' /var/lib/jenkins/config.xml | head -n 3 || true
sudo grep -o 'numExecutors>[0-9]*' /var/lib/jenkins/config.xml | head -n 2 || true
echo "=== pin job to built-in + new one-shot timer ==="
SPEC=$(date -d '+6 minutes' '+%M %H %d %m'); SPEC="$SPEC *"
echo "new timer spec: $SPEC (fires $(date -d '+6 minutes' '+%F %T %Z'))"
sudo python3 - "$CFG" "$SPEC" <<'PYEOF'
import sys, re
path, spec = sys.argv[1], sys.argv[2]
s = open(path).read()
s = s.replace("<canRoam>true</canRoam>", "<canRoam>false</canRoam>\n  <assignedNode>built-in</assignedNode>")
s = re.sub(r"<spec>[^<]*</spec>", f"<spec>{spec}</spec>", s, count=1)
open(path, "w").write(s)
print("canRoam pinned:", "<canRoam>false</canRoam>" in s)
print("assignedNode present:", "assignedNode" in s)
print("spec set:", spec in s)
PYEOF
sudo chown jenkins:jenkins "$CFG"
echo "=== restart jenkins ==="
sudo systemctl restart jenkins
echo "restart issued at $(date -Is)"
for i in $(seq 1 36); do
  code=$(curl -s -o /dev/null -w '%{http_code}' --max-time 5 http://100.88.154.1:8080/login || true)
  echo "poll $i: /login -> $code"
  [ "$code" = "200" ] && break
  sleep 5
done
systemctl show jenkins -p SubState -p ActiveEnterTimestamp
echo "=== DONE ==="
