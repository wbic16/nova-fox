#!/bin/bash
set +e
find / -maxdepth 5 -type d -name "ms-playwright" 2>/dev/null | head -5
sudo -n true 2>/dev/null && echo "sudo_nopass=YES" || echo "sudo_nopass=NO"
ls /var/lib/jenkins/.cache 2>/dev/null | head -3
grep -a "CHROME_BIN\|meta-chromium\|chrome" /var/lib/jenkins/jobs/nova-fox-e2e/builds/129/log 2>/dev/null | head -5
head -30 /tmp/nova-fox-e2e-demo43.log 2>/dev/null
grep -a "ms-playwright" /var/lib/jenkins/jobs/nova-fox-e2e/config.xml | head -3
sed -n '1,60p' /var/lib/jenkins/jobs/nova-fox-e2e/config.xml | grep -a -A2 -B2 "CHROME\|command" | head -30
