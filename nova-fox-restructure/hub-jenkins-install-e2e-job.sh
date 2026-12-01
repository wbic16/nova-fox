#!/bin/bash
set -eu
SPEC=$(date -d '+6 minutes' '+%M %H %d %m')
SPEC="$SPEC *"
echo "timer spec (one-shot dispatch): $SPEC  (fires $(date -d '+6 minutes' '+%F %T %Z'))"
JOBDIR=/var/lib/jenkins/jobs/nova-fox-e2e
if [ -e "$JOBDIR" ]; then echo "ERROR job dir already exists"; sudo ls "$JOBDIR"; exit 3; fi
sudo mkdir -p "$JOBDIR"
sed "s/__SPEC__/$SPEC/" /home/wbic16/jenkins-nova-fox-e2e-config.xml | sudo tee "$JOBDIR/config.xml" > /dev/null
sudo chown -R jenkins:jenkins "$JOBDIR"
sudo chmod 644 "$JOBDIR/config.xml"
echo "--- installed config (spec line) ---"
sudo grep -A1 TimerTrigger "$JOBDIR/config.xml" | head -n 4
echo "=== restarting jenkins (verified idle: queue empty, no build running) ==="
sudo systemctl restart jenkins
echo "restart issued at $(date -Is)"
for i in $(seq 1 36); do
  code=$(curl -s -o /dev/null -w '%{http_code}' --max-time 5 http://100.88.154.1:8080/login || true)
  echo "poll $i: /login -> $code"
  [ "$code" = "200" ] && break
  sleep 5
done
systemctl show jenkins -p SubState -p ActiveEnterTimestamp
sudo ls /var/lib/jenkins/jobs/ | grep nova || echo "nova job NOT in jobs dir listing"
echo "=== DONE ==="
