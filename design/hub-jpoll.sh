#!/bin/bash
B=/var/lib/jenkins/jobs/nova-fox-e2e/builds
for n in 2 3 4 5; do
  if [ -d $B/$n ]; then
    r=$(sudo grep -o '<result>[^<]*</result>' $B/$n/build.xml 2>/dev/null | head -1)
    s=$(sudo grep -E 'E2E-BEGIN|E2E-SUMMARY' $B/$n/log 2>/dev/null | tr '\n' ' ')
    echo "#$n ${r:-RUNNING} $s"
  else
    echo "#$n not started"
  fi
done
