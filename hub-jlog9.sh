#!/bin/bash
B=/var/lib/jenkins/jobs/nova-fox-e2e/builds
sudo grep 'FAIL ' $B/9/log | sed 's/^\[[^]]*\] //'
echo '=== context around first failure ==='
sudo grep -B2 -A2 'FAIL ' $B/9/log | sed 's/^\[[^]]*\] //' | head -20
