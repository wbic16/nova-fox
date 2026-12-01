#!/bin/bash
set -eu
# Idle guard: refuse if any cdp_test3 running or any Jenkins build has no result
if pgrep -f 'cdp_test3' >/dev/null; then echo "ABORT: cdp_test3 running"; exit 4; fi
for j in /var/lib/jenkins/jobs/*/; do latest=$(sudo ls -t "$j/builds" 2>/dev/null | grep -E '^[0-9]+$' | head -n1); if [ -n "$latest" ]; then if ! sudo grep -q '<result>' "$j/builds/$latest/build.xml" 2>/dev/null; then echo "ABORT: job $(basename $j) #$latest appears RUNNING"; exit 5; fi; fi; done
echo "idle verified at $(date -Is)"
CFG=/var/lib/jenkins/jobs/nova-fox-e2e-demo27/config.xml
SPEC=$(date -d '+4 minutes' '+%M %H %d %m'); SPEC="$SPEC *"
echo "new timer spec: $SPEC (fires $(date -d '+4 minutes' '+%F %T %Z'))"
sudo python3 - "$CFG" "$SPEC" <<'PYEOF'
import sys, re
path, spec = sys.argv[1], sys.argv[2]
s = open(path).read()
trig = ("<triggers>\n"
        "    <hudson.triggers.TimerTrigger>\n"
        f"      <spec>{spec}</spec>\n"
        "    </hudson.triggers.TimerTrigger>\n"
        "  </triggers>")
if "<spec>" in s:
    s2 = re.sub(r"<spec>[^<]*</spec>", f"<spec>{spec}</spec>", s, count=1)
elif "<triggers/>" in s:
    s2 = s.replace("<triggers/>", trig, 1)
else:
    raise SystemExit("no triggers anchor found")
assert s2 != s, "trigger edit failed"
open(path, "w").write(s2)
print("spec set:", spec in s2)
print("pin intact:", "assignedNode" in s2 and "<canRoam>false</canRoam>" in s2)
PYEOF
sudo chown jenkins:jenkins "$CFG"
sudo systemctl restart jenkins
echo "restart issued at $(date -Is)"
for i in $(seq 1 36); do code=$(curl -s -o /dev/null -w '%{http_code}' --max-time 5 http://100.88.154.1:8080/login || true); echo "poll $i: /login -> $code"; [ "$code" = "200" ] && break; sleep 5; done
systemctl show jenkins -p SubState -p ActiveEnterTimestamp
echo "=== DONE ==="
