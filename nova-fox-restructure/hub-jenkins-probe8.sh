#!/bin/bash
set -u
echo "=== jenkins users ==="
sudo ls /var/lib/jenkins/users/ 2>/dev/null
echo "=== security realm in config.xml ==="
sudo grep -o 'securityRealm[^>]*' /var/lib/jenkins/config.xml 2>/dev/null | head -n 3
sudo grep -A2 'securityRealm' /var/lib/jenkins/config.xml 2>/dev/null | head -n 8
echo "=== token-ish files in home ==="
ls -la /home/wbic16/ | grep -i 'token\|jenkins\|cred' || true
find /home/wbic16 -maxdepth 2 -iname '*token*' 2>/dev/null | head
echo "=== scripts referencing Authorization/apiToken ==="
grep -l 'apiToken\|Authorization' /home/wbic16/*.sh /home/wbic16/*.py 2>/dev/null | head
echo "=== exo-jobs tooling? ==="
which exo-jobs jenkins-trigger 2>/dev/null; ls /usr/local/bin | grep -i 'jenkins\|exo' | head
echo "=== recent job builds (did anything run today?) ==="
sudo ls -lt /var/lib/jenkins/jobs/*/builds 2>/dev/null | head -n 20
echo "=== DONE ==="
