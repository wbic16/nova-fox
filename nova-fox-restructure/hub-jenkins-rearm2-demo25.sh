#!/bin/bash
set -eu
CFG=/var/lib/jenkins/jobs/nova-fox-e2e-demo25/config.xml
SPEC=$(date -d '+4 minutes' '+%M %H %d %m'); SPEC="$SPEC *"
echo "new timer spec: $SPEC (fires $(date -d '+4 minutes' '+%F %T %Z'))"
sudo python3 - "$CFG" "$SPEC" <<'PYEOF'
import sys, re
path, spec = sys.argv[1], sys.argv[2]
s = open(path).read()
s = re.sub(r"<spec>[^<]*</spec>", f"<spec>{spec}</spec>", s, count=1)
open(path, "w").write(s)
print("spec set:", spec in s)
print("pin intact:", "assignedNode" in s and "<canRoam>false</canRoam>" in s)
PYEOF
sudo chown jenkins:jenkins "$CFG"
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
