#!/bin/bash
set -u
T=~/nf-consumer-ee1352/builds/demo73
echo "=== runner script ==="
cat /var/lib/jenkins/nova-fox-e2e-runner.sh 2>&1
echo "=== jenkins job config (workspace/custom) ==="
grep -E "customWorkspace|builders|command|script" /var/lib/jenkins/jobs/nova-fox-e2e/config.xml 2>&1 | head -40
ls /var/lib/jenkins/workspace/nova-fox-e2e/ 2>&1 | head -30
echo "=== nf-repo local cdp correction grep (bb9ee49 tree) ==="
grep -n "correction\|G again is refused" ~/nf-repo/builds/demo73/cdp_test3.mjs 2>&1 | head -20
git -C ~/nf-repo log --oneline -3 -- builds/demo73/cdp_test3.mjs 2>&1
echo "=== consumer tree cdp lines 630-700 ==="
sed -n '630,700p' $T/cdp_test3.mjs
echo "=== consumer tree cdp lines 940,990 ==="
sed -n '940,990p' $T/cdp_test3.mjs
echo "=== consumer tree cdp lines 1455,1490 ==="
sed -n '1455,1490p' $T/cdp_test3.mjs
