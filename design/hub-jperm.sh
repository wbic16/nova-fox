#!/bin/bash
echo '=== jenkins identity/groups ==='
id jenkins
stat -c '%a %U:%G %n' /home/wbic16 /home/wbic16/nf-repo /home/wbic16/.cache/ms-playwright/chromium-1255/chrome-linux64/chrome
echo '=== jenkins-user read test ==='
sudo -u jenkins head -c 16 /home/wbic16/nf-repo/builds/demo24/index.html 2>&1 | head -2
sudo -u jenkins /home/wbic16/.cache/ms-playwright/chromium-1255/chrome-linux64/chrome --version 2>&1 | head -1
sudo -u jenkins node --version 2>&1
sudo -u jenkins ls /home/wbic16/nf-repo/builds/demo24/ 2>&1 | head -3
