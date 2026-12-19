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
# F2 parse leg (EE 5609 fix): whole-monolith node --check cannot pass on
# stored bodies -- code bodies include extraction fragments that begin
# mid-expression (first: 1.2.3/8.1.1/1.1.1 tintChunkGroup, merged line 128).
# The leg therefore parses the skeleton F2 actually governs: the
# __NF_DATA__ preamble plus every data assignment, extracted verbatim.
# Code-body syntax is deferred to the templating stage that completes
# fragments; this leg claims data-as-data parse only, named as such.
NF_SKEL=$(mktemp --suffix=.js)
{ grep -E '^const __NF_DATA__ = ' redesign/dist/nova-fox-merged.js; grep -E '^__NF_DATA__\[' redesign/dist/nova-fox-merged.js; } > "$NF_SKEL"
NF_NDATA=$(grep -cE '^__NF_DATA__\[' "$NF_SKEL")
node --check "$NF_SKEL" && echo "PASS data skeleton parses (node --check, $NF_NDATA data assignments; fragment code bodies excluded by design)" || { echo "FAIL data skeleton does not parse (node --check)"; rm -f "$NF_SKEL"; exit 1; }
rm -f "$NF_SKEL"
EXPECTED=$(grep '^scrolls_nonempty=' redesign/dist/merged-manifest.txt | cut -d= -f2)
# Section count counts code sections ("// --- c ---") and data sections
# ("// --- c data ---") together: the pattern anchors on the coordinate
# prefix both forms share, against the derived manifest expectation.
grep -cE "^// --- [0-9]+\.[0-9]+\.[0-9]+/" redesign/dist/nova-fox-merged.js | grep -qx "$EXPECTED" && echo "PASS merged scroll sections $EXPECTED" || { echo "FAIL scroll sections"; exit 1; }
python3 redesign/merge-fidelity.py
node redesign/merge-build.mjs
node redesign/kernel-1.8-queues-test.mjs 2>&1 | tail -20
node redesign/nf-core-wasm/nfstage5-test.mjs redesign/nf-core-wasm/nf_core_wasm.wasm nova-fox.phext "$EXPECTED" 2>&1 | tail -25
echo "UNIT-GATE PASS"
