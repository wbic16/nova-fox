#!/bin/bash
set +e
cd ~/nf-repo || exit 1
D=builds/demo94
echo "=== went down / slopeOut in cdp_test3.mjs ==="
grep -n "went down\|slopeOut\|rift-slope\|nfWalkProbe\|walkProbe" $D/cdp_test3.mjs | head -60
echo "=== went down in game files ==="
grep -rn "went down" $D/game3.js $D/world.js $D/*.mjs 2>/dev/null | head -20
echo "=== slope check context in cdp ==="
N=$(grep -n "slope probe crosses on a standable rise" $D/cdp_test3.mjs | head -1 | cut -d: -f1); echo "check_line=$N"
if [ -n "$N" ]; then S=$((N-90)); E=$((N+25)); sed -n "${S},${E}p" $D/cdp_test3.mjs; fi
echo "=== diff demo93 vs demo94 file list (names only) ==="
diff -rq builds/demo93 $D 2>/dev/null | head -40
echo "=== thicket delta: files changed bbd9f32..07965ff ==="
git diff --stat bbd9f32..07965ff | tail -15
git diff --name-only bbd9f32..07965ff | grep -v "^builds/demo94/" | head
echo "non-demo94 files above (expect none outside tree adds)"
echo "=== does slope path touch thicket? grep thicket in probe-relevant code ==="
grep -n "thicket" $D/cdp_test3.mjs | head
grep -c "thicket" $D/game3.js $D/world.js
echo "=== realm of slope leg: which realm are probes in? grep context ==="
grep -n "crossHomeToNova\|slope" $D/cdp_test3.mjs | sed -n '1,60p'
