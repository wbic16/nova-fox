#!/bin/bash
set +e
cd ~/nf-repo || exit 1
for tree in demo73 demo77; do
 echo "######## $tree game3.js economy symbols ########"
 grep -n -E "ecoAccrue|ecoState|ecoBuyRung|btn-convert|convert|credits|tokens|flux" builds/$tree/game3.js | head -80
 echo "######## $tree world.js economy symbols ########"
 grep -n -E "ecoAccrue|ecoState|credits|convert" builds/$tree/world.js | head -40
done
