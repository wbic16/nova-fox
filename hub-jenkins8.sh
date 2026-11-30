#!/bin/bash
echo '=== sshd / cli config ==='
sudo grep -o '<sshDPort>[0-9]*</sshDPort>\|<slaveAgentPort>[0-9]*</slaveAgentPort>' /var/lib/jenkins/config.xml
ss -tlnp 2>/dev/null | grep -E ':2222|:22 ' | head -3
echo '=== init.groovy.d ==='
sudo ls -la /var/lib/jenkins/init.groovy.d/ 2>/dev/null
echo '=== builds currently running? (build.xml without result) ==='
for b in /var/lib/jenkins/jobs/*/builds/*/build.xml; do sudo grep -L '<result>' "$b" 2>/dev/null; done | head -5
echo '(none above = queue idle)'
echo '=== how were jobs created on Nov 22? ==='
grep -l 'createItem\|jenkins.*8080.*job\|buildWithParameters' /home/wbic16/*.sh /home/wbic16/*.py 2>/dev/null | head -5
sudo ls /var/lib/jenkins/jobs/exo/ | head; sudo stat -c '%y' /var/lib/jenkins/jobs/exo/config.xml
