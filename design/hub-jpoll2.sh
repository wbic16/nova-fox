#!/bin/bash
B=/var/lib/jenkins/jobs/nova-fox-e2e/builds
for n in "$@"; do
  if sudo grep -q 'Finished:' $B/$n/log 2>/dev/null; then
    r=$(sudo grep -o '<result>[^<]*</result>' $B/$n/build.xml | head -1)
    s=$(sudo grep -E 'E2E-SUMMARY' $B/$n/log | tail -1 | sed 's/.*E2E-SUMMARY/E2E-SUMMARY/')
    echo "#$n DONE $r $s"
  else
    echo "#$n RUNNING (log lines: $(sudo wc -l < $B/$n/log 2>/dev/null))"
  fi
done
