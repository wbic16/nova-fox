#!/bin/bash
B=/var/lib/jenkins/jobs/nova-fox-e2e/builds
echo '=== #5 FAIL legs ==='
sudo grep 'FAIL ' $B/5/log | sed 's/^\[[^]]*\] //' | head -12
echo '=== #5 last sections + errors ==='
sudo grep -E '^== |Error|error|throw|abort|Timeout' $B/5/log | sed 's/^\[[^]]*\] //' | tail -12
sudo tail -5 $B/5/log | cut -c1-200
