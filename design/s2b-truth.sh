#!/bin/bash
# s2b-truth.sh — the build's on-disk log + api record.
set -u
B=/var/lib/jenkins/jobs/nova-fox-e2e-s2bgate/builds/1
ls -la "$B" 2>/dev/null || sudo -n ls -la "$B"
LOG="$B/log"
[ -r "$LOG" ] || LOG="sudo -n cat $B/log"
echo "== line count =="
sudo -n wc -l "$B/log"
echo "== FAIL lines =="
sudo -n grep 'FAIL' "$B/log" || true
echo "== totals / abort =="
sudo -n grep -n 'passed\|aborted\|page exception' "$B/log" | head || true
echo "== tail =="
sudo -n tail -8 "$B/log"
echo "== build.xml result =="
sudo -n grep -o '<result>[A-Z]*</result>' "$B/build.xml" || true
