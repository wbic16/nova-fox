#!/bin/bash
set +e
echo "=== timeout-wait lines across Jenkins history ==="
for d in /var/lib/jenkins/jobs/nova-fox-e2e/builds/*/; do
  n=$(basename $d); case "$n" in *[!0-9]*) continue;; esac
  [ -f "$d/log" ] || continue
  t=$(grep "timeout waiting for" $d/log 2>/dev/null | sed 's/.*timeout waiting for: //' | tr '\n' ';')
  [ -n "$t" ] && echo "build $n: $t"
done
echo "=== FAIL lines in failed builds 109-136 (names) ==="
for n in 109 110 111 113 115 116 117 121 128 129 130; do
  echo "--- $n ---"
  grep "FAIL " /var/lib/jenkins/jobs/nova-fox-e2e/builds/$n/log 2>/dev/null | sed 's/.*FAIL */FAIL /' | head -5
done
echo "=== DIAG24 DONE ==="
