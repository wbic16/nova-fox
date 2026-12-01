#!/bin/bash
set -eu
JOB=nova-fox-e2e-demo25
JOBDIR=/var/lib/jenkins/jobs/$JOB
if [ -e "$JOBDIR" ]; then echo "ERROR $JOBDIR already exists"; exit 3; fi
SPEC=$(date -d '+6 minutes' '+%M %H %d %m'); SPEC="$SPEC *"
echo "job=$JOB timer spec: $SPEC (fires $(date -d '+6 minutes' '+%F %T %Z'))"
sudo mkdir -p "$JOBDIR"
# freestyle config pinned to the built-in node (canRoam=false + assignedNode);
# based on the EE 980 config, TREE fixed to demo25 (no parameters: simpler, no roam)
sed -e "s/__SPEC__/$SPEC/" /home/wbic16/jenkins-nova-fox-e2e-config.xml \
  | sed -e 's/<canRoam>true<\/canRoam>/<canRoam>false<\/canRoam>\n  <assignedNode>built-in<\/assignedNode>/' \
  > /tmp/nf-e2e-demo25-config.xml
sudo cp /tmp/nf-e2e-demo25-config.xml "$JOBDIR/config.xml"
sudo chown -R jenkins:jenkins "$JOBDIR"
sudo chmod 644 "$JOBDIR/config.xml"
echo "--- verify pin + spec ---"
sudo grep -E 'canRoam|assignedNode|<spec>' "$JOBDIR/config.xml"
echo "=== idle check ==="
sudo cat /var/lib/jenkins/queue.xml 2>/dev/null | grep -c '<item>' || echo "queue empty/absent"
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
sudo ls /var/lib/jenkins/jobs/ | grep nova
echo "=== DONE ==="
