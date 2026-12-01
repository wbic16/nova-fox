#!/bin/bash
set +e
echo "=== J37 build.xml fields ==="
grep -o '<result>[^<]*</result>' /var/lib/jenkins/jobs/nova-fox-e2e/builds/37/build.xml 2>&1 | head -3
grep -o '<duration>[^<]*</duration>' /var/lib/jenkins/jobs/nova-fox-e2e/builds/37/build.xml 2>&1 | head -3
ls -la /var/lib/jenkins/jobs/nova-fox-e2e/builds/37/ 2>&1
echo "=== J37 log tail ==="
tail -60 /var/lib/jenkins/jobs/nova-fox-e2e/builds/37/log 2>&1
echo "=== J37 log pass/fail grep ==="
grep -iE 'passed|failed|SUCCESS|FAILURE' /var/lib/jenkins/jobs/nova-fox-e2e/builds/37/log 2>&1 | tail -30
echo "=== /tmp/nf-e2e-37/e2e.log full ==="
cat /tmp/nf-e2e-37/e2e.log 2>&1
echo "=== consumer cdp_test3 vs harness ==="
sha256sum ~/nf-a2-consumer/builds/demo69/cdp_test3.mjs ~/nf-a2-harness/builds/demo69/cdp_test3.mjs 2>&1
stat -c '%s %y %n' ~/nf-a2-consumer/builds/demo69/cdp_test3.mjs ~/nf-a2-harness/builds/demo69/cdp_test3.mjs 2>&1
echo "=== load ==="; cat /proc/loadavg; date +%s; date -u
