#!/bin/bash
grep -rl 'ldap-credentials' ~/nf-env/bin/ ~/*.sh 2>/dev/null | head
ls /usr/local/bin/ 2>/dev/null | grep -i 'japi\|jenkins' | head
find /home/wbic16 -maxdepth 2 -name '*japi*' -o -maxdepth 2 -name '*jenkins*' 2>/dev/null | grep -v nf-env/areas | head
