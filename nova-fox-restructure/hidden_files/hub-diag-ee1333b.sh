#!/bin/bash
# Read-only follow-up EE1333b - economy convert/accrue mechanics + pre-ladder credit sources.
if [ "$(hostname)" != "aletheia-core" ]; then
  exec ~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash -s < "$0"
fi
set +e
D=~/nf-repo/builds/demo73
echo "=== economy.js convertTokens + accrue region (lines 270-360) ==="
sed -n '270,360p' "$D/economy.js" 2>&1
echo "=== economy.js buyRung tail (lines 696,730) ==="
sed -n '696,730p' "$D/economy.js" 2>&1
echo "=== grep accrue/convert/cap in economy.js ==="
grep -n -iE 'accrue|convert|cap|daily|perDay|MAX' "$D/economy.js" 2>&1 | head -60
echo "=== game3.js ecoAccrue + btn-convert handler ==="
grep -n -E 'ecoAccrue|btn-convert|convertTokens' "$D/game3.js" 2>&1 | head -30
for ln in $(grep -n 'ecoAccrue' "$D/game3.js" | head -3 | cut -d: -f1); do echo "--- game3 around $ln ---"; sed -n "$((ln-6)),$((ln+14))p" "$D/game3.js"; done
for ln in $(grep -n 'btn-convert' "$D/game3.js" | head -3 | cut -d: -f1); do echo "--- game3 btn-convert around $ln ---"; sed -n "$((ln-4)),$((ln+16))p" "$D/game3.js"; done
echo "=== cdp_test3.mjs BEFORE ladder (line<1164): credit/token-affecting calls ==="
sed -n '1,1163p' "$D/cdp_test3.mjs" 2>&1 | grep -n -iE 'ecoAccrue|ecoState|credits|convert|pickup|coin|quest.*credit|handdown|ecoBuy' | head -60
echo "=== cdp_test3.mjs ecoAccrue occurrences (all) ==="
grep -n 'ecoAccrue' "$D/cdp_test3.mjs" 2>&1
echo "=== game3.js: where credits are MINTED in play (credits += / creditsMinted / accrue call sites) ==="
grep -n -E 'credits \+=|creditsMinted|accrueEco|ecoAccrue\(|mintCredits' "$D/game3.js" 2>&1 | head -40
echo "=== economy.js accrue function body ==="
START=$(grep -n 'export function accrue' "$D/economy.js" | head -1 | cut -d: -f1); echo "accrue_start=$START"
[ -n "$START" ] && sed -n "${START},$((START+40))p" "$D/economy.js"
echo "=== unit test3.mjs ladder pins (names only) ==="
grep -n -i 'ladder' "$D/test3.mjs" 2>&1 | head -30
echo "=== DONE ==="
