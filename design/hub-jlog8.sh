#!/bin/bash
B=/var/lib/jenkins/jobs/nova-fox-e2e/builds
echo '=== #8 (demo20 baseline) FAIL legs ==='
sudo grep 'FAIL ' $B/8/log | sed 's/^\[[^]]*\] //' | head -16
