#!/bin/bash
set +e
cd ~/nf-repo || exit 1
echo "=== demo77 game3.js 12240,12270 (first ecoState) context header ==="; sed -n '12215,12265p' builds/demo77/game3.js
echo "=== demo77 game3.js 12360,12410 (second ecoState/ecoAccrue/ecoBuyRung) ==="; sed -n '12355,12415p' builds/demo77/game3.js
echo "=== same regions demo73 ==="; sed -n '12187,12237p' builds/demo73/game3.js; echo ---; sed -n '12327,12387p' builds/demo73/game3.js
echo "=== game3 diff remaining (after line 250 of diff) ==="; diff -u builds/demo73/game3.js builds/demo77/game3.js | tail -120
