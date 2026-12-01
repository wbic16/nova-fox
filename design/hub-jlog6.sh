#!/bin/bash
B=/var/lib/jenkins/jobs/nova-fox-e2e/builds
echo '=== #6 (demo24) FAIL legs ==='
sudo grep 'FAIL ' $B/6/log | sed 's/^\[[^]]*\] //' | head -12
echo '=== #6 sections reached ==='
sudo grep -E '^== ' $B/6/log | sed 's/^\[[^]]*\] //' | tail -5
