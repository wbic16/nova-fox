#!/bin/bash
set -eu
cd /home/wbic16/nf-repo
echo "HEAD: $(git rev-parse HEAD)"
if [ -e builds/demo25 ]; then echo "ERROR demo25 already exists"; exit 3; fi
cp -a builds/demo23 builds/demo25
echo "--- verify copy ---"
sha256sum builds/demo25/index.html builds/demo23/index.html
diff -rq builds/demo23 builds/demo25 && echo "demo25 == demo23 at copy"
grep -o 'NF_SHIP_EE:[0-9]*' builds/demo25/index.html | sort | uniq -c
grep -n 'NF_PORT' builds/demo25/cdp_test3.mjs | head
echo "=== DONE ==="
