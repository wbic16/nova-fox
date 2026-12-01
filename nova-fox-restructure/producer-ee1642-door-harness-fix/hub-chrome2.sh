#!/bin/bash
set +e
grep -h "CHROME_BIN=" /var/lib/jenkins/jobs/nova-fox-e2e/config.xml ~/jenkins-nova-fox-e2e-config.xml 2>/dev/null | head -5
ls -la /home/wbic16/.cache/ms-playwright 2>/dev/null | head
ls /home/wbic16/.cache/puppeteer 2>/dev/null | head
find /home/wbic16 -maxdepth 6 -name "chrome" -type f 2>/dev/null | head -5
find /var/lib/hatch-browser -maxdepth 5 -name "chrome" -type f 2>/dev/null | head -5
ls /var/lib/hatch-browser/ 2>/dev/null
