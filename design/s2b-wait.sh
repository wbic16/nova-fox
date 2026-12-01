#!/bin/bash
# s2b-wait.sh — wait for the s2bgate full-suite build to COMPLETE,
# keyed on Jenkins' own completion record (build.xml), not the
# API's transient responses. Prints the verdict + failure names.
set -u
B=/var/lib/jenkins/jobs/nova-fox-e2e-s2bgate/builds/1
t0=$(date +%s)
while :; do
  if sudo -n test -f "$B/build.xml"; then
    echo "COMPLETE after $(( $(date +%s) - t0 ))s"
    sudo -n grep -o '<result>[A-Z]*</result>' "$B/build.xml" || true
    break
  fi
  if ! pgrep -f 'timeout 2400 node cdp_test3' > /dev/null; then
    echo "suite process gone after $(( $(date +%s) - t0 ))s (build.xml may lag)"
    sleep 20
    sudo -n test -f "$B/build.xml" && sudo -n grep -o '<result>[A-Z]*</result>' "$B/build.xml" || echo "no build.xml yet"
    break
  fi
  [ $(( $(date +%s) - t0 )) -gt 2700 ] && { echo "WAIT TIMEOUT"; break; }
  sleep 45
done
echo "== FAIL lines =="
sudo -n grep 'FAIL' "$B/log" || true
echo "== totals / abort =="
sudo -n grep -n 'passed\|aborted\|page exception' "$B/log" | head || true
echo "== console section =="
sudo -n grep 'console:' "$B/log" || true
echo "== tail =="
sudo -n tail -5 "$B/log"
