#!/bin/bash
set -u
cd ~/nf-repo/builds/demo20 || exit 1
sed -n 1,90p cdp_test3.mjs
echo "=== NF env handling ==="
grep -n "NF_URL\|NF_PORT\|NF_CHROME\|NF_POLICY" cdp_test3.mjs | head
echo "=== console command defs ==="
grep -n "gravity:\|purse:\|version:\|state:\|where:" game3.js | head
