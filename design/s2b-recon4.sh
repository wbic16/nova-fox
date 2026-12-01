#!/bin/bash
# s2b-recon4.sh — how engine/integration relates to builds/demo49.
set -u
A=~/nf-env/areas/s2bgate
echo "== gate present in s2bgate engine/integration game3.js? =="
grep -c 'gated: true' "$A/engine/integration/game3.js" || true
grep -c 'gated: true' "$A/builds/demo49/game3.js" || true
echo "== diff engine/integration vs builds/demo49 (names only) =="
diff -rq "$A/engine/integration" "$A/builds/demo49" 2>/dev/null | head -20
echo "== s2money: does its builds/ hold demo49? does its engine/integration hold the gate? =="
ls ~/nf-env/areas/s2money/builds/ | tail -4
grep -c 'gated: true' ~/nf-env/areas/s2money/engine/integration/game3.js || true
diff -q ~/nf-env/areas/s2money/engine/integration/game3.js ~/nf-env/areas/s2money/builds/demo49/game3.js && echo SAME || echo DIFFER
echo "== build3.py usage =="
sed -n '1,60p' "$A/builds/demo49/build3.py"
