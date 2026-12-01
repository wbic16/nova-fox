#!/bin/bash
set +e
cd ~/nf-repo || exit 9
T=builds/demo99
echo "===REALMS list==="
grep -n "export const REALMS\|const REALMS" "$T/world.js" | head
sed -n '80,135p' "$T/world.js"
echo "===GUMMY / muffin realms==="
grep -n "GUMMY_REALMS\|gummy" "$T/world.js" | head -20
echo "===delta river / channel==="
grep -n "delta\|river\|channel" "$T/world.js" | head -60
echo "===baseBlockAt branches==="
grep -n "realmId ===\|realmId==\|case \"" "$T/world.js" | sed -n '1,80p'
sed -n '3860,3960p' "$T/world.js"
echo "===game3 pale mesh==="
grep -n "pale" "$T/game3.js" | head -60
echo "===game3 reach/pale mesh sections==="
sed -n '4820,4920p' "$T/game3.js"
