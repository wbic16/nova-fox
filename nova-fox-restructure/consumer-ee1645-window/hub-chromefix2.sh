#!/bin/bash
set +e
echo "=== CHROME PATH RESTORE (symlink 1254 tree at runner's hardcoded 1255 path) ==="
mkdir -p ~/.cache/ms-playwright
ln -sfn /home/wbic16/phext-walkthrough-capture/browsers/chromium-1254 ~/.cache/ms-playwright/chromium-1255
ls -la ~/.cache/ms-playwright/
/home/wbic16/.cache/ms-playwright/chromium-1255/chrome-linux64/chrome --version 2>&1
echo "runner_path_resolves=$([ -x /home/wbic16/.cache/ms-playwright/chromium-1255/chrome-linux64/chrome ] && echo YES || echo NO)"
echo "=== DONE ==="
