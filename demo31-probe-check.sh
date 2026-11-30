#!/bin/bash
for n in 2 3 4; do
  d=/var/lib/jenkins/jobs/nova-fox-e2e-demo31-probe/builds/$n
  echo "== build $n =="
  grep -E '<result>' $d/build.xml 2>/dev/null | head -1
  grep -E 'passed|failed' $d/log 2>/dev/null | tail -2
  grep -E '^FAIL|✗|not ok' $d/log 2>/dev/null | head -10
done
echo "== build 1 failures =="
grep -E '^FAIL|✗|not ok' /var/lib/jenkins/jobs/nova-fox-e2e-demo31-probe/builds/1/log | head -10
echo "== build 4 log tail =="
tail -15 /var/lib/jenkins/jobs/nova-fox-e2e-demo31-probe/builds/4/log 2>/dev/null
