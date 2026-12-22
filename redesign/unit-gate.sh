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
# F1 step 4 assembly leg (EE 5788): the pinned assembler
# (redesign/assemble.py) assembles the phext's component bodies into
# their host structure -- the 27 loadable module files plus one whole
# file (nova-fox-assembled.js). Every module and the whole file must
# parse under node --check. This leg REPLACES the EE 5609 F2
# data-skeleton-only parse leg it supersedes: fragment code bodies are
# no longer excluded by design -- the assembly step completes them in
# their host structure (split groups + world placement rule), and the
# data scrolls ride as data inside the assembled modules (F2 form).
NF_ASM=$(mktemp -d)
python3 redesign/assemble.py "$REPO" "$NF_ASM" > "$NF_ASM/assemble.log"
NF_NMOD=0; NF_MODFAIL=0
for NF_F in "$NF_ASM"/*.js; do
  [ "$(basename "$NF_F")" = "nova-fox-assembled.js" ] && continue
  NF_NMOD=$((NF_NMOD+1))
  cp "$NF_F" "$NF_ASM/check.mjs"
  node --check "$NF_ASM/check.mjs" 2>/dev/null || { echo "FAIL assembled module does not parse: $(basename "$NF_F")"; NF_MODFAIL=1; }
done
[ "$NF_MODFAIL" = 0 ] && echo "PASS assembled modules parse (node --check, $NF_NMOD modules)" || { rm -rf "$NF_ASM"; exit 1; }
cp "$NF_ASM/nova-fox-assembled.js" "$NF_ASM/whole.mjs"
node --check "$NF_ASM/whole.mjs" && echo "PASS whole assembled file parses (node --check whole-monolith)" || { echo "FAIL whole assembled file does not parse (node --check)"; rm -rf "$NF_ASM"; exit 1; }
# EE 5899 WASM core embed leg: the whole file must carry the
# NOVA_CORE_WASM_B64 definition (emitted by assemble.py from
# builds/demo369/nova_core_b64.js) BEFORE its first use in game3.js.
python3 - "$NF_ASM/nova-fox-assembled.js" <<'NFPYEOF'
import sys
t = open(sys.argv[1], encoding="utf-8").read()
d = t.find("const NOVA_CORE_WASM_B64")
u = t.find("atob(NOVA_CORE_WASM_B64)")
if d < 0 or u < 0 or d > u:
    print("FAIL wasm core embed: definition missing or after first use (def=%d use=%d)" % (d, u)); sys.exit(1)
print("PASS wasm core embed (NOVA_CORE_WASM_B64 defined at %d, first use at %d)" % (d, u))
k = t.find("const kernels")
ki = t.find("kernels.init(")
if k < 0 or ki < 0 or k > ki:
    print("FAIL load order: world.js kernels definition missing or after game3.js kernels.init (def=%d use=%d)" % (k, ki)); sys.exit(1)
print("PASS load order (kernels defined at %d, kernels.init at %d)" % (k, ki))
d3 = t.find("const THREE = {")
# First use is measured inside game3.js: the three library's own
# body (which precedes its namespace const, exactly as in build3.py's
# construction) contains inert "new THREE." text of its own.
g3 = t.find("// ===== game3.js =====")
u3 = t.find("new THREE.", g3) if g3 >= 0 else -1
if d3 < 0 or u3 < 0 or d3 > u3:
    print("FAIL three namespace: definition missing or after first use (def=%d use=%d)" % (d3, u3)); sys.exit(1)
print("PASS three namespace (THREE defined at %d, first use at %d)" % (d3, u3))
dd = t.find("const DIAL_LS_KEY")
du = t.find("LS.get(DIAL_LS_KEY")
if dd < 0 or du < 0 or dd > du:
    print("FAIL load order: gdial DIAL_LS_KEY definition missing or after game3.js use (def=%d use=%d)" % (dd, du)); sys.exit(1)
print("PASS load order gdial (DIAL_LS_KEY defined at %d, first use at %d)" % (dd, du))
ds = t.find("const SHIP_LOG =")
su = t.find("shipLogHeadline(SHIP_LOG)")
if ds < 0 or su < 0 or ds > su:
    print("FAIL ship log data: SHIP_LOG definition missing or after game3.js use (def=%d use=%d)" % (ds, su)); sys.exit(1)
print("PASS ship log data (SHIP_LOG defined at %d, first use at %d)" % (ds, su))
NFPYEOF
[ $? = 0 ] || { rm -rf "$NF_ASM"; exit 1; }
rm -rf "$NF_ASM"
EXPECTED=$(grep '^scrolls_nonempty=' redesign/dist/merged-manifest.txt | cut -d= -f2)
# Section count counts code sections ("// --- c ---") and data sections
# ("// --- c data ---") together: the pattern anchors on the coordinate
# prefix both forms share, against the derived manifest expectation.
grep -cE "^// --- [0-9]+\.[0-9]+\.[0-9]+/" redesign/dist/nova-fox-merged.js | grep -qx "$EXPECTED" && echo "PASS merged scroll sections $EXPECTED" || { echo "FAIL scroll sections"; exit 1; }
python3 redesign/merge-fidelity.py
node redesign/merge-build.mjs
node redesign/kernel-1.8-queues-test.mjs 2>&1 | tail -20
# Dragon of Light leg (EE 6250): the daily world boss, run as the assembled build carries it; every mutant must fail its own pin.
node redesign/dragon-pins.mjs --mutants 2>&1 | grep -v "^KILLED"
node redesign/nf-core-wasm/nfstage5-test.mjs redesign/nf-core-wasm/nf_core_wasm.wasm nova-fox.phext "$EXPECTED" 2>&1 | tail -25
# F8 cull shape leg (EE 5655): no per-frame allocation, no dist2 recompute in cull_batch.
python3 redesign/nf-core-wasm/f8-cull-check.py
# R2 CLF field leg (EE 5666): field storage + lamp/spark deposits, phase, decay - executed against the WASM.
python3 redesign/nf-core-wasm/clf-field-check.py
# R3 CLF probe leg (EE 5668): probe tracer + bounded budget + bridge buffer - executed against the WASM.
python3 redesign/nf-core-wasm/clf-probe-check.py
# R4 CLF cull/batch leg (EE 5670): field-aware cull on precomputed keys + field-cell batching - executed against the WASM.
python3 redesign/nf-core-wasm/clf-cull-batch-check.py
# R5 CLF sampling leg (EE 5673): materials + glass sample the field, 4.9 evidence - executed against the WASM.
python3 redesign/nf-core-wasm/clf-sample-check.py
# F9 board escape leg (EE 5659): leaderboard name interpolations must pass through fkeyEsc.
python3 redesign/f9-board-escape-check.py
# F10 residue reconciliation leg (EE 5661): phext residue set == manifest, bodies == demo369 source slices, v2 dispositions recompute.
python3 redesign/f10-residue-check.py
# F12 skeleton-families leg (EE 5675): phext inscribed families == manifest, must-not-rise counter printed.
python3 redesign/f12-skeleton-check.py
# Renderer design leg (EE 5663): the CLF design doc is grounded in the phext it cites.
python3 redesign/renderer-design-check.py
# F6 doc-consistency leg (EE 5623): regenerate the F6-GENERATED block of
# MODULES.md from nova-fox.phext in a scratch copy and compare against the
# committed MODULES.md, normalizing only the "Generated at EE" stamp line
# (the one line docs-gen.py is allowed to change on a no-drift run).
# Any other difference is doc-vs-phext drift and fails the gate loudly.
# The committed tree is never mutated by this leg.
NF_DOC_TMP=$(mktemp -d)
mkdir -p "$NF_DOC_TMP/redesign"
cp redesign/docs-gen.py "$NF_DOC_TMP/redesign/docs-gen.py"
cp nova-fox.phext "$NF_DOC_TMP/nova-fox.phext"
cp MODULES.md "$NF_DOC_TMP/MODULES.md"
python3 "$NF_DOC_TMP/redesign/docs-gen.py" >/dev/null
sed -E 's/Generated at EE [0-9]+/Generated at EE N/' MODULES.md > "$NF_DOC_TMP/committed.norm"
sed -E 's/Generated at EE [0-9]+/Generated at EE N/' "$NF_DOC_TMP/MODULES.md" > "$NF_DOC_TMP/regen.norm"
if cmp -s "$NF_DOC_TMP/committed.norm" "$NF_DOC_TMP/regen.norm"; then
  echo "PASS doc consistency (MODULES.md generated block matches phext; EE stamp line normalized)"
else
  echo "FAIL doc consistency (MODULES.md drifted from phext; regenerate with redesign/docs-gen.py)"
  diff "$NF_DOC_TMP/committed.norm" "$NF_DOC_TMP/regen.norm" | head -40
  rm -rf "$NF_DOC_TMP"; exit 1
fi
rm -rf "$NF_DOC_TMP"

# F1 step 5 consumer leg (EE 5889): the ONE real consumer of the merged
# build, form (A) ruled by Lumora EE 5791 -- the demo page shell
# (builds/demo369/page3.html) with its module token replaced directly by
# the pinned assembler's whole file. The leg builds the consumer into a
# scratch dir, verifies the report names the assembled sha256, that the
# built page carries no leftover module token, and that the page differs
# from the bare shell (the assembled module actually rode in).
NF_CONS=$(mktemp -d)
python3 redesign/consumer-build.py "$REPO" "$NF_CONS" > "$NF_CONS/consumer.log" || { echo "FAIL consumer build (redesign/consumer-build.py)"; cat "$NF_CONS/consumer.log"; rm -rf "$NF_CONS"; exit 1; }
grep -q '"assembled_sha256"' "$NF_CONS/consumer-report.json" || { echo "FAIL consumer report carries no assembled_sha256"; rm -rf "$NF_CONS"; exit 1; }
if grep -q '__BUILT_MODULE__' "$NF_CONS/index.html"; then echo "FAIL consumer page still carries the module token"; rm -rf "$NF_CONS"; exit 1; fi
cmp -s "$NF_CONS/index.html" builds/demo369/page3.html && { echo "FAIL consumer page is identical to the bare shell"; rm -rf "$NF_CONS"; exit 1; }
echo "PASS consumer build (form A: page3 shell + assembled module; assembled sha256 in consumer-report.json)"
rm -rf "$NF_CONS"

echo "UNIT-GATE PASS"
