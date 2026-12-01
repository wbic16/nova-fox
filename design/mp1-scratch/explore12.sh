#!/bin/bash
D=/home/wbic16/nf-env/areas/mp1/builds/demo58
echo "=== top-level mp identifier ==="; grep -n "^const mp \|^let mp \|^var mp \|^const mp=\|^function mp" $D/game3.js $D/world.js $D/economy.js $D/solver.js $D/forms.js $D/speedrun.js $D/banter.js $D/scheme.js $D/ideas.js $D/gdial.js $D/shiplog.js | head
echo "=== Equal dispatch ==="; grep -n '"Equal"' $D/game3.js
echo "=== hurtPlayer body ==="; sed -n '3904,3950p' $D/game3.js
echo "=== heartTexture exists ==="; grep -n "function heartTexture" $D/game3.js
echo "=== LS.get def ==="; sed -n '843,855p' $D/game3.js
