#!/bin/bash
cd /home/wbic16/nf-repo/builds/demo24 || exit 1
mkdir -p /home/wbic16/nf-everything
sed -e 's|/opt/meta-chromium/chrome|/home/wbic16/.cache/ms-playwright/chromium-1255/chrome-linux64/chrome|' \
    -e 's|const PORT = 9343;|const PORT = 9381;|' \
    -e 's|file:///home/hatch/workspace/nova-fox/demo13/index.html|file:///home/wbic16/nf-repo/builds/demo24/index.html|' \
    menu_e2e.mjs > /home/wbic16/nf-everything/menu_e2e_24.mjs
rm -rf /tmp/chrome-profile-* 2>/dev/null
node /home/wbic16/nf-everything/menu_e2e_24.mjs 2>&1 | tail -6
