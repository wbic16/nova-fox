#!/bin/bash
set -e
cd /home/wbic16/nf-repo
mkdir -p /home/wbic16/nf-everything
echo '=== engine/integration == builds/demo20? ==='
diff -rq engine/integration builds/demo20 && echo IDENTICAL
echo '=== create demo24 from engine/integration ==='
if [ -e builds/demo24 ]; then echo 'demo24 EXISTS - abort'; exit 1; fi
cp -r engine/integration builds/demo24
sha256sum builds/demo24/index.html
echo '=== baseline unit on demo24 (expect 311/311) ==='
cd builds/demo24 && node test3.mjs 2>&1 | tail -3
