#!/bin/bash
cd /home/wbic16/nf-repo/builds/demo24 || exit 1
echo '=== cdp_scheme_test.mjs 55-150 ==='
sed -n '55,150p' cdp_scheme_test.mjs
echo '=== idea read-back tail (cdp_test3 1760-1805) ==='
sed -n '1760,1805p' cdp_test3.mjs
