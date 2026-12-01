#!/bin/bash
set +e
cd ~/nf-repo/builds/demo73 || exit 1
echo "=== cdp_test3.mjs 1300-1500 (touch section start) ==="
sed -n '1300,1500p' cdp_test3.mjs
