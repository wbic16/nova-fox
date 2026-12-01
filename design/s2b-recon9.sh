#!/bin/bash
# s2b-recon9.sh — every nova-phox-token touch + LS.clear sites.
set -u
D=~/nf-env/areas/s2bgate/engine/integration
grep -n 'nova-phox-token' "$D/game3.js" "$D/economy.js" "$D/world.js" "$D/scheme.js" "$D/forms.js" "$D/ideas.js" 2>/dev/null
echo "== LS clear/remove sites in game3.js =="
grep -n 'localStorage.clear\|localStorage.removeItem\|LS.remove\|LS.clear' "$D/game3.js" | head
echo "== what writes the token (intake) =="
grep -n 'np_token\|setItem.*token\|LS.set.*token' "$D/game3.js" | head
