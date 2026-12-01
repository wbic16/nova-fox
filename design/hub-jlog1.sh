#!/bin/bash
LOG=/var/lib/jenkins/jobs/nova-fox-e2e/builds/1/log
sudo grep -E 'E2E-SUMMARY|passed, [0-9]+ failed' $LOG | tail -3
echo '=== FAIL legs ==='
sudo grep '^FAIL' $LOG | head -30
echo '=== total FAIL count ==='
sudo grep -c '^FAIL' $LOG
