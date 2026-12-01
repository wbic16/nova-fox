#!/bin/bash
B=/var/lib/jenkins/jobs/nova-fox-e2e/builds
echo '=== #3 failing leg ==='
sudo grep 'FAIL' $B/3/log | grep -v 'E2E' | head -4
echo '=== #5 log: size, head, tail ==='
sudo wc -l $B/5/log
sudo grep 'E2E-' $B/5/log
sudo tail -6 $B/5/log | cut -c1-160
