#!/bin/bash
set -u
cd /home/wbic16/nf-repo/builds/demo36 || exit 99
sed -n '20,28p' cdp_test3.mjs
echo "----- 1688,1702 -----"; sed -n '1688,1702p' cdp_test3.mjs
echo "----- 1755,1775 measureTerrain mono -----"; sed -n '1755,1775p' cdp_test3.mjs
echo "----- 1810,1875 -----"; sed -n '1810,1875p' cdp_test3.mjs
