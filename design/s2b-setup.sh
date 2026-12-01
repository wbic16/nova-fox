#!/bin/bash
# s2b-setup.sh — seed the s2bgate working tree: builds/demo49 over
# engine/integration (the S-2 precedent), then verify the copy.
set -eu
A=~/nf-env/areas/s2bgate
cp -a "$A/builds/demo49/." "$A/engine/integration/"
cd "$A/engine/integration"
echo "== gate marker counts (expect 1 in game3.js) =="
grep -c 'gated: true' game3.js
echo "== hashes: engine/integration vs builds/demo49 =="
for f in game3.js test3.mjs cdp_test3.mjs probe-s2.mjs; do
  h1=$(sha256sum "$f" | cut -d' ' -f1)
  h2=$(sha256sum "$A/builds/demo49/$f" | cut -d' ' -f1)
  [ "$h1" = "$h2" ] && echo "SAME $f" || echo "DIFFER $f"
done
echo "== 127.0.0.5 free? =="
ss -tlnp 2>/dev/null | grep '127.0.0.5' || echo "127.0.0.5 not listening — free"
ss -tlnp 2>/dev/null | grep '127.0.0.' | head -8 || true
