#!/bin/bash
echo '=== anonymous API: job list ==='
curl -s --max-time 10 'http://100.88.154.1:8080/api/json?tree=jobs[name,color]' | head -c 2000; echo
echo '=== exo-jobs-status ==='
cat /var/lib/jenkins/exo-jobs-status.txt 2>/dev/null | head -30
echo '=== jobs dir ==='
ls /var/lib/jenkins/jobs/ 2>/dev/null
echo '=== fleet dir ==='
ls /var/lib/jenkins/fleet 2>/dev/null | head
