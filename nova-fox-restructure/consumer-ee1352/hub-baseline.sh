#!/bin/bash
set -u
for n in 49 50 51 52 53; do
  L=/var/lib/jenkins/jobs/nova-fox-e2e/builds/$n/log
  echo "--- build $n ---"
  grep -E "E2E-SUMMARY" $L 2>/dev/null | tail -1
  grep -E "^.*FAIL  " $L 2>/dev/null | sed 's/.*FAIL  //' | head -12
done
