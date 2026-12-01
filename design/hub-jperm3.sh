#!/bin/bash
cd /home/wbic16/nf-repo/builds/demo24 || exit 1
echo '=== cdp_scheme_test header + summary format ==='
grep -n 'PORT\|CHROME\|file://\|passed' cdp_scheme_test.mjs | head -8
echo '=== cdp_test3 summary print ==='
grep -n 'passed, ' cdp_test3.mjs menu_e2e.mjs cdp_scheme_test.mjs | head -5
echo '=== chmod cache traversal for the wbic16 group ==='
chmod 750 /home/wbic16/.cache /home/wbic16/.cache/ms-playwright
sudo -u jenkins /home/wbic16/.cache/ms-playwright/chromium-1255/chrome-linux64/chrome --version
