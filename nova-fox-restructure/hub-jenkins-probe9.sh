#!/bin/bash
set -u
echo "=== nf-b1.sh ==="
cat /home/wbic16/nf-b1.sh 2>/dev/null | head -n 80
echo "=== other nf-* scripts ==="
ls -lt /home/wbic16/nf-*.sh 2>/dev/null | head
echo "=== jenkins users ==="
sudo ls /var/lib/jenkins/users/ 2>/dev/null
echo "=== security realm ==="
sudo grep -o '<securityRealm[^>]*>' /var/lib/jenkins/config.xml 2>/dev/null | head -n 2
echo "=== DONE ==="
