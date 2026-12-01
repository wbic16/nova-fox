#!/bin/bash
set -eu
cd /home/wbic16/nf-repo
python3 /home/wbic16/hub-edit-demo35-ee1041c.py builds/demo35/cdp_test3.mjs
node --check builds/demo35/cdp_test3.mjs && echo SYNTAX_OK
cd builds/demo35 && node test3.mjs > /tmp/demo35-unit3.log 2>&1; echo "unit_exit=$?"
tail -2 /tmp/demo35-unit3.log
cd /home/wbic16/nf-repo
sha256sum builds/demo35/index.html; grep -o 'NF_SHIP_EE:[0-9]*' builds/demo35/index.html | sort | uniq -c
