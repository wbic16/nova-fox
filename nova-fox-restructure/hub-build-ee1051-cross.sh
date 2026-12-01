#!/bin/bash
set -u
cd /home/wbic16/nf-repo/builds/demo35 || exit 99
grep -n 'crossToRealm\|walkUntilRealm\|async function walk\|function cross' cdp_test3.mjs | head -30
echo "=== crossToRealm + walkUntilRealm bodies ==="
sed -n '140,300p' cdp_test3.mjs
