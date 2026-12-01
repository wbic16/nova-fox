#!/bin/bash
set -eu
cd /home/wbic16/nf-repo
echo "HEAD=$(git rev-parse HEAD)"
sha256sum builds/demo36/index.html; stat -c '%s' builds/demo36/index.html
grep -o 'NF_SHIP_EE:[0-9]*' builds/demo36/index.html | sort | uniq -c
if [ -e builds/demo37 ]; then echo DEMO37_EXISTS_ABORT; exit 3; fi
cp -a builds/demo36 builds/demo37
echo "=== demo37 verify ==="
sha256sum builds/demo37/index.html; stat -c '%s' builds/demo37/index.html
grep -o 'NF_SHIP_EE:[0-9]*' builds/demo37/index.html | sort | uniq -c
ls builds/demo37 | head -40
echo "=== forms.js lines 1-520 ==="
sed -n '1,520p' builds/demo37/forms.js
