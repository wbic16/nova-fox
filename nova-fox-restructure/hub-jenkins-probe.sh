#!/bin/bash
set -u
echo "=== API job list ==="
curl -s --max-time 10 'http://100.88.154.1:8080/api/json?tree=jobs[name,color,url]' | head -c 3000; echo
echo "=== whoami anonymous ==="
curl -s --max-time 10 'http://100.88.154.1:8080/me/api/json' | head -c 500; echo
echo "=== recent hub home scripts mentioning jenkins ==="
ls -lt /home/wbic16/*.sh /home/wbic16/*.py 2>/dev/null | head -n 25
grep -l 'jenkins\|8080' /home/wbic16/*.sh /home/wbic16/*.py 2>/dev/null | head
echo "=== nf-repo jenkins files? ==="
ls /home/wbic16/nf-repo/Jenkinsfile /home/wbic16/nf-repo/jenkins* 2>/dev/null; find /home/wbic16/nf-repo -maxdepth 2 -iname '*jenkins*' 2>/dev/null | head
echo "=== exo job config (template, first 60 lines) ==="
head -n 60 /var/lib/jenkins/jobs/exo/config.xml 2>/dev/null || echo "cannot read exo config"
echo "=== can wbic16 write jobs dir? ==="
ls -ld /var/lib/jenkins/jobs; touch /var/lib/jenkins/jobs/.wtest 2>/dev/null && echo "jobs dir writable" && rm /var/lib/jenkins/jobs/.wtest || echo "jobs dir NOT writable by wbic16"
echo "=== sudo passwordless? ==="
sudo -n true 2>/dev/null && echo "sudo -n OK" || echo "sudo -n NO"
echo "=== DONE ==="
