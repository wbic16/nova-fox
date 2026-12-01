#!/bin/bash
set +e
echo "=== CHROME FIND ==="
ls /opt/meta-chromium/ 2>&1 | head -3
ls ~/.cache/ 2>/dev/null
find /home/wbic16 -maxdepth 5 \( -name "chrome" -o -name "headless_shell" -o -name "chrome-headless-shell" \) -type f 2>/dev/null | head -20
find /home/wbic16 -maxdepth 4 -iname "*chrome-for-testing*" -o -maxdepth 4 -iname "*chromium*" 2>/dev/null | grep -v nf-repo/builds | head -20
ls /tmp/ | head -30
find /tmp -maxdepth 3 -name "chrome" -type f 2>/dev/null | head -5
echo "--- playwright pkgs ---"
ls ~/nf-everything 2>/dev/null | head; npm ls -g --depth=0 2>/dev/null | head
find /home/wbic16 -maxdepth 4 -name "playwright*" -not -path "*/builds/*" 2>/dev/null | head -10
echo "=== DONE ==="
