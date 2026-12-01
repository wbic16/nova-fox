#!/bin/bash
rm -rf /tmp/chrome-profile-* 2>/dev/null
node /home/wbic16/nf-everything/menu_e2e_13control.mjs 2>&1 | grep '^FAIL'
