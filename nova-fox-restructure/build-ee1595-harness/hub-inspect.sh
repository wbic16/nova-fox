#!/bin/bash
set +e
cd ~/nf-repo || exit 1
sed -n '1330,1400p' builds/demo120/cdp_test3.mjs
echo "---URL PORT lines---"
grep -n "demo120\|NF_PORT\|936\|935\|PORT" builds/demo120/cdp_test3.mjs | head -30
