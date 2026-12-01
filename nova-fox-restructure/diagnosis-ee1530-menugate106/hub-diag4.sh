#!/bin/bash
set +e
cd ~/nf-repo || exit 1
G=builds/demo99/game3.js; C=builds/demo99/cdp_test3.mjs
echo "=== check() L29 + key() L135 + evalJs ==="; sed -n '25,45p' $C; sed -n '100,145p' $C
echo "=== game3 menu-newgame handler ~11000-11040 ==="; sed -n '11000,11045p' $G
echo "=== menuState expose ~13300-13330 ==="; sed -n '13300,13330p' $G
echo "=== standings: definition + recordStandings + interval ==="
grep -n "recordStandings\|nova-phox-standings\|standings *=\|let standings\|const standings" $G | head -30
echo "=== Escape/menu open handling ==="; grep -n "menuState\|toggleMenu\|Escape" $G | head -25
echo "=== splash-btn handler ==="; grep -n "splash-btn\|splashBtn" $G | head -10
echo "=== NEW_GAME_KEYS ==="; grep -n "NEW_GAME_KEYS" $G | head -5; sed -n "$(grep -n 'NEW_GAME_KEYS =' $G | head -1 | cut -d: -f1),+6p" $G
echo "=== confirm-yes handler (wipe) ==="; sed -n "$(grep -n 'menu-confirm-yes' $G | head -1 | cut -d: -f1),+25p" $G
echo "=== DONE ==="
