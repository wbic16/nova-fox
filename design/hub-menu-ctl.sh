#!/bin/bash
sed -e 's|const PORT = 9381;|const PORT = 9382;|' \
    -e 's|file:///home/wbic16/nf-repo/builds/demo24/index.html|file:///home/wbic16/nf-repo/builds/demo13/index.html|' \
    /home/wbic16/nf-everything/menu_e2e_24.mjs > /home/wbic16/nf-everything/menu_e2e_13control.mjs
rm -rf /tmp/chrome-profile-* 2>/dev/null
node /home/wbic16/nf-everything/menu_e2e_13control.mjs 2>&1 | tail -4
