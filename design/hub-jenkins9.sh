#!/bin/bash
echo '=== fetch origin (narration landed @ 7052b69?) ==='
cd /home/wbic16/nf-repo && git fetch origin 2>&1 | tail -2; git log --oneline -3 origin/exo
echo '=== 02-controller-agent.groovy ==='
sudo cat /var/lib/jenkins/init.groovy.d/02-controller-agent.groovy
echo '=== nodes ==='
sudo ls /var/lib/jenkins/nodes/ 2>/dev/null
echo '=== 10-exo-jobs.groovy (house pattern, first 60 lines) ==='
sudo head -60 /var/lib/jenkins/init.groovy.d/10-exo-jobs.groovy
