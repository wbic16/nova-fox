#!/bin/bash
# s2b-read2.sh — S-2 pin block + harness console section.
set -u
D=~/nf-env/areas/s2bgate/builds/demo49
echo "----- test3.mjs S-2 pin block -----"
sed -n '2975,3010p' "$D/test3.mjs"
echo "----- cdp_test3.mjs console section -----"
sed -n '1330,1460p' "$D/cdp_test3.mjs"
