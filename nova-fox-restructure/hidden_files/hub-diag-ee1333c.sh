#!/bin/bash
# Read-only follow-up EE1333c - convertFromPanel body + token spend/gain sites in play.
if [ "$(hostname)" != "aletheia-core" ]; then
  exec ~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash -s < "$0"
fi
set +e
D=~/nf-repo/builds/demo73
echo "=== convertFromPanel (game3 around 8085-8110) ==="
sed -n '8080,8112p' "$D/game3.js" 2>&1
echo "=== game3 token debits (tokens -= / tokens = eco.tokens -) ==="
grep -n -E 'tokens -=|tokens -=|eco\.tokens -|tokens: eco\.tokens' "$D/game3.js" 2>&1 | head -30
echo "=== game3 material buy / place cost ==="
grep -n -iE 'buyMaterial|placeCost|cost.*flux|flux.*cost' "$D/game3.js" 2>&1 | head -30
echo "=== economy.js token debits ==="
grep -n -E 'tokens -=|tokens -=' "$D/economy.js" 2>&1 | head -20
echo "=== cdp before ladder: material/shop/solver/gift interactions ==="
sed -n '1,1163p' "$D/cdp_test3.mjs" 2>&1 | grep -n -iE 'data-sell|data-buy|btn-buy|btn-solver|btn-gift|sellMat|buyMat|material' | head -30
echo "=== ECO_RATES ==="
grep -n -A16 'ECO_RATES = ' "$D/economy.js" 2>&1 | head -24
echo "=== real-time accrual call site in game3 (around 10760-10785) ==="
sed -n '10755,10790p' "$D/game3.js" 2>&1
echo "=== DONE ==="
