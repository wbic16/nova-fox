#!/bin/bash
set -u
cd /home/wbic16/nf-repo || exit 99
echo "HEAD=$(git rev-parse HEAD) origin=$(git rev-parse origin/exo)"
git fetch origin exo; echo "after_fetch HEAD=$(git rev-parse HEAD) origin=$(git rev-parse origin/exo)"
git status --porcelain | head -30; echo "(status end)"
sha256sum builds/demo42/index.html; stat -c '%s' builds/demo42/index.html; grep -o 'NF_SHIP_EE:[0-9]*' builds/demo42/index.html | sort | uniq -c
grep -n 'gravityCoord\|1.1.1/1.1.5\|1.1.1/1.1.6\|1.1.1/1.1.7' builds/demo42/game3.js | head
ls builds/demo36/cdp_test3.mjs && sha256sum builds/demo36/cdp_test3.mjs builds/demo42/cdp_test3.mjs
echo "ports used:"; grep -h 'NF_PORT ||' builds/demo*/cdp_test3.mjs | grep -o '[0-9]\{4\}' | sort -n | uniq | tr '\n' ' '; echo
grep -rn '9463' builds/*/cdp_test3.mjs | head; echo "9463 grep done"
echo "demo42 port line:"; grep -n 'NF_PORT' builds/demo42/cdp_test3.mjs; grep -n 'NF_PORT' builds/demo36/cdp_test3.mjs
echo "=== line counts ==="; wc -l builds/demo36/cdp_test3.mjs builds/demo42/cdp_test3.mjs
