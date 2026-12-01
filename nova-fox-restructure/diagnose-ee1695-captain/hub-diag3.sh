#!/bin/bash
set +e
D=~/nf-build-ee1690/builds/demo159
echo "=== waitFor impl (275-310) ==="
sed -n '275,310p' $D/cdp_test3.mjs
echo "=== encounterState definition ==="
grep -rn "encounterState" $D/game3.js $D/world.js $D/*.js 2>/dev/null | grep -v cdp_ | head -20
echo "=== Jenkins build durations ==="
for n in 137 138; do
  B=/var/lib/jenkins/jobs/nova-fox-e2e/builds/$n
  echo "--- build $n ---"
  grep -o "<duration>[0-9]*</duration>" $B/build.xml 2>/dev/null | head -1
  grep -o "<result>[A-Z]*</result>" $B/build.xml 2>/dev/null | head -1
  grep -o "<startTime>[0-9]*</startTime>" $B/build.xml 2>/dev/null | head -1
done
echo "=== #137 log strike-hint section ==="
grep -n "strike hint" /var/lib/jenkins/jobs/nova-fox-e2e/builds/137/log 2>/dev/null | head -20
echo "=== #138 log strike-hint section ==="
grep -n "strike hint\|guardian encounter" /var/lib/jenkins/jobs/nova-fox-e2e/builds/138/log 2>/dev/null | head -20
echo "=== DIAG3 DONE ==="
