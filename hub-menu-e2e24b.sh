#!/bin/bash
echo 'fox.phext.io' > /home/wbic16/nf-everything/dummy-policy.txt
sed -i 's|const POLICY = "/var/lib/hatch-browser/rootfs-base/usr/share/hatch/chromium/webgl-allowed-domains.txt";|const POLICY = "/home/wbic16/nf-everything/dummy-policy.txt";|' /home/wbic16/nf-everything/menu_e2e_24.mjs
rm -rf /tmp/chrome-profile-* 2>/dev/null
node /home/wbic16/nf-everything/menu_e2e_24.mjs 2>&1 | tail -6
