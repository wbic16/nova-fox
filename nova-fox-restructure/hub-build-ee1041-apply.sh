#!/bin/bash
set -eu
cd /home/wbic16/nf-repo
python3 /home/wbic16/hub-edit-demo35-ee1041.py builds/demo35/cdp_test3.mjs
node --check builds/demo35/cdp_test3.mjs && echo SYNTAX_OK
grep -n '9415' builds/demo35/cdp_test3.mjs | head -2
cd builds/demo35 && node test3.mjs > /tmp/demo35-unit.log 2>&1; echo "unit_exit=$?"
tail -3 /tmp/demo35-unit.log
grep -c 'ok.*idea:' /tmp/demo35-unit.log || true
cd /home/wbic16/nf-repo
sha256sum builds/demo35/index.html; stat -c '%s' builds/demo35/index.html
grep -o 'NF_SHIP_EE:[0-9]*' builds/demo35/index.html | sort | uniq -c
git status --porcelain -- builds/demo35 builds/demo33 builds/demo34 | head
git diff --stat -- builds/demo35 | tail -2
