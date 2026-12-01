#!/bin/bash
set +e
echo "=== DIAG EE1445-2 FULL CONSOLE83 NUMBERED ==="
F=/tmp/nf1443-console.txt
if [ ! -s "$F" ]; then F=/var/lib/jenkins/jobs/nova-fox-e2e/builds/83/log; fi
echo "USING:$F"
wc -l "$F"; wc -c "$F"
echo "--- numbered full (cat -n) ---"
cat -n "$F"
echo "DIAG2_DONE"
