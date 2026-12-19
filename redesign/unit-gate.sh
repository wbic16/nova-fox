#!/bin/bash
set -eo pipefail
cd /home/wbic16/nf-repo
echo "UNIT-GATE BEGIN $(date -Is)"
python3 redesign/merge-build.py
H1=$(sha256sum redesign/dist/nova-fox-merged.js | cut -d' ' -f1)
python3 redesign/merge-build.py >/dev/null
H2=$(sha256sum redesign/dist/nova-fox-merged.js | cut -d' ' -f1)
[ "$H1" = "$H2" ] && echo "PASS merge deterministic $H1" || { echo "FAIL merge nondeterministic"; exit 1; }
grep -cE "^// --- [0-9]+\.[0-9]+\.[0-9]+/" redesign/dist/nova-fox-merged.js | grep -qx 3575 && echo "PASS merged scroll sections 3575" || { echo "FAIL scroll sections"; exit 1; }
cp /tmp/nfstage4.mjs /tmp/nfstage4-run.mjs
sed -i "s|'./queues.mjs'|'/home/wbic16/nf-repo/redesign/kernel-1.8-queues.mjs'|" /tmp/nfstage4-run.mjs
node /tmp/nfstage4-run.mjs 2>&1 | tail -20
node redesign/nf-core-wasm/nfstage5-test.mjs redesign/nf-core-wasm/nf_core_wasm.wasm nova-fox.phext 2>&1 | tail -25
echo "UNIT-GATE PASS"
