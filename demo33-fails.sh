#!/bin/bash
# usage: demo33-fails.sh <job> <buildno>
LOG=$(sudo cat /var/lib/jenkins/jobs/$1/builds/$2/log 2>/dev/null)
echo "$LOG" | grep -E 'passed|PASSED' | tail -5
echo "--- FAIL lines:"
echo "$LOG" | grep -E 'FAIL' | head -30
