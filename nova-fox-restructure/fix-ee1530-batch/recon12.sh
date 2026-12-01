#!/bin/bash
cd ~/nf-ee1522/builds/demo101 || exit 1
grep -n "gameToken()\|nova-phox-token" game3.js | head -30
sed -n '860,900p' economy.js
grep -n "GAME_HOME_URL" economy.js
echo "=== auth prompt decision ==="; grep -n "authPromptDecision" economy.js game3.js | head
sed -n '/export function authPromptDecision/,/^}/p' economy.js
echo "=== where token presented ==="; grep -n "Bearer" game3.js | head
echo "=== signed-in visible ==="; grep -n "signed in\|signed-in\|log out\|logout" game3.js page3.html | head -20
