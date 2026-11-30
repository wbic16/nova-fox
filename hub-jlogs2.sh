#!/bin/bash
B=/var/lib/jenkins/jobs/nova-fox-e2e/builds
echo '=== #2 params recorded + log tail ==='
sudo grep -A3 'parameters' $B/2/build.xml | head -8
sudo tail -4 $B/2/log
echo '=== #3 FAIL leg ==='
sudo grep '^FAIL' $B/3/log
echo '=== #5 summary + fails ==='
sudo grep -E 'E2E-SUMMARY' $B/5/log
sudo grep '^FAIL' $B/5/log | head -25
sudo grep -c '^FAIL' $B/5/log || true
