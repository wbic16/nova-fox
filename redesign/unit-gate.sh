#!/bin/bash
# Nova Fox redesign unit gate.
# Self-contained (panel fix F5): every leg runs from inside the repo,
# all paths derived from this script's location, nothing is read from
# /tmp, and the gate passes from any working directory.
# Pins (panel fix F7): the expected scroll count is read from the merge
# builder's manifest - computed from the phext at build time - and the
# phext hash pin lives only in redesign/phext.pin.
set -eo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO="$(dirname "$HERE")"
cd "$REPO"
echo "UNIT-GATE BEGIN $(date -Is)"
python3 redesign/merge-build.py
H1=$(sha256sum redesign/dist/nova-fox-merged.js | cut -d' ' -f1)
python3 redesign/merge-build.py >/dev/null
H2=$(sha256sum redesign/dist/nova-fox-merged.js | cut -d' ' -f1)
[ "$H1" = "$H2" ] && echo "PASS merge deterministic $H1" || { echo "FAIL merge nondeterministic"; exit 1; }
EXPECTED=$(grep '^scrolls_nonempty=' redesign/dist/merged-manifest.txt | cut -d= -f2)
grep -cE "^// --- [0-9]+\.[0-9]+\.[0-9]+/" redesign/dist/nova-fox-merged.js | grep -qx "$EXPECTED" && echo "PASS merged scroll sections $EXPECTED" || { echo "FAIL scroll sections"; exit 1; }
python3 redesign/merge-fidelity.py
node redesign/merge-build.mjs
node redesign/kernel-1.8-queues-test.mjs 2>&1 | tail -20
node redesign/nf-core-wasm/nfstage5-test.mjs redesign/nf-core-wasm/nf_core_wasm.wasm nova-fox.phext "$EXPECTED" 2>&1 | tail -25
echo "UNIT-GATE PASS"
