#!/bin/bash
echo '=== credentials file structure (values redacted) ==='
sed -E 's/(=|:|\s)[A-Za-z0-9_+\/-]{6,}/\1***/g' /var/lib/jenkins/admin-credentials.txt 2>/dev/null | head -8
echo '=== fleet tooling that talks to jenkins? ==='
ls /home/wbic16/ | grep -i 'jenkins\|exo' | head
grep -l '8080' /home/wbic16/*.sh 2>/dev/null | head -5
ls /var/lib/jenkins/*.txt /var/lib/jenkins/*.sh 2>/dev/null | head
