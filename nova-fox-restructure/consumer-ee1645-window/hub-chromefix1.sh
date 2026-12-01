#!/bin/bash
set +e
echo "=== PLAYWRIGHT DRY RUN ==="
~/gstack/node_modules/.bin/playwright install chromium --dry-run 2>&1 | head -20
/home/wbic16/phext-walkthrough-capture/browsers/chromium-1254/chrome-linux64/chrome --version 2>&1
ls /home/wbic16/phext-walkthrough-capture/browsers/
echo "=== DONE ==="
