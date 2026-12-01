#!/bin/bash
set +e
echo "=== CHROME CHECK ==="
ls -la ~/.cache/ms-playwright/ 2>&1
ls ~/.cache/ms-playwright/*/chrome-linux64/chrome 2>&1
ls ~/.cache/ms-playwright/*/chrome-linux/chrome 2>&1
find ~/.cache/ms-playwright -maxdepth 3 -name chrome -o -maxdepth 3 -name headless_shell 2>/dev/null | head
echo "--- other chromes ---"
ls ~/.cache/puppeteer 2>/dev/null; which chromium chromium-browser google-chrome google-chrome-stable 2>/dev/null
find / -maxdepth 6 -path /proc -prune -o -name "chrome" -type f -print 2>/dev/null | grep -v nf- | head -10
echo "--- harness browser resolution (demo148 cdp) ---"
grep -n "chromium-1255\|ms-playwright\|CHROME\|executablePath\|chrome-linux" ~/nf-repo/builds/demo148/cdp_test3.mjs | head -20
echo "--- runner script ---"
cat /var/lib/jenkins/nova-fox-e2e-runner.sh 2>/dev/null || sudo -n cat /var/lib/jenkins/nova-fox-e2e-runner.sh 2>/dev/null || echo RUNNER_UNREADABLE
echo "=== DONE ==="
