#!/bin/bash
# Poll Jenkins stability: stable = ActiveEnterTimestamp unchanged for >=600s,
# no cdp_test3 running, queue empty. Timeout 1200s. Prints verdict line.
set -u
START=$(date +%s)
LAST_ENTER=""
STABLE_SINCE=$START
while true; do
  NOW=$(date +%s)
  ENTER=$(systemctl show jenkins -p ActiveEnterTimestamp --value 2>/dev/null)
  ENTER_EPOCH=$(date -d "$ENTER" +%s 2>/dev/null || echo 0)
  CDP=$(pgrep -f 'cdp_test3' 2>/dev/null | wc -l)
  Q=$(sudo grep -c '<item>' /var/lib/jenkins/queue.xml 2>/dev/null); Q=${Q:-0}
  echo "[$(date '+%T')] enter=$ENTER enter_epoch=$ENTER_EPOCH cdp=$CDP queue_items=$Q uptime_of_jenkins=$((NOW-ENTER_EPOCH))s"
  if [ "$CDP" = "0" ] && [ "$Q" = "0" ] && [ $((NOW-ENTER_EPOCH)) -ge 600 ]; then
    echo "VERDICT: STABLE jenkins_up_for=$((NOW-ENTER_EPOCH))s no_cdp queue_empty"
    exit 0
  fi
  if [ $((NOW-START)) -ge 1200 ]; then
    echo "VERDICT: NOT_STABLE_WITHIN_1200S last_enter=$ENTER jenkins_up_for=$((NOW-ENTER_EPOCH))s cdp=$CDP queue=$Q"
    exit 2
  fi
  sleep 60
done
