#!/bin/bash
find ~/.cache/ms-playwright -maxdepth 3 -name 'chrome*' -o -maxdepth 3 -name 'headless_shell' 2>/dev/null | head -20
echo "---jenkins job config NF_CHROME---"
sudo grep -rn 'NF_CHROME\|CHROME' /var/lib/jenkins/jobs/nova-fox-e2e-demo27/config.xml 2>/dev/null | head
ls /var/lib/jenkins/jobs/ 2>/dev/null | head
