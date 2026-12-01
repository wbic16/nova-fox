#!/bin/bash
set +e
cd ~/nf-repo || exit 1
F=builds/demo99/cdp_test3.mjs
echo "=== menu gate checks full block ==="
grep -n "asks first\|keeping playing\|confirming starts over\|keeps the machine" $F
echo "--- sed block around them ---"
START=$(grep -n "quit closes the menu" $F | head -1 | cut -d: -f1); echo "quit_line=$START"
sed -n "$((START-5)),$((START+120))p" $F | cat -n | sed "s/^/REL /"
echo "=== helpers: check/waitFor/key definitions ==="
grep -n "function check\|const check\|async function waitFor\|function waitFor\|const waitFor\|function key\|pressKey\|sendKey" $F | head -20
echo "=== PALE DELTA demo98 vs demo99 (hand files) ==="
for f in world.js game3.js test3.mjs cdp_test3.mjs build3.py page3.html; do echo "--- $f diff_lines=$(diff builds/demo98/$f builds/demo99/$f 2>/dev/null | wc -l) ---"; done
echo "--- world.js hunks headers ---"; diff builds/demo98/world.js builds/demo99/world.js | grep -E "^[0-9]" | head -40
echo "--- game3.js hunks headers ---"; diff builds/demo98/game3.js builds/demo99/game3.js | grep -E "^[0-9]" | head -40
echo "--- menu/storage/newgame keyword hits in delta ---"
diff builds/demo98/world.js builds/demo99/world.js | grep -iE "menu|newGame|new.game|localStorage|wipe|keepPlaying|confirm" ; echo "world_delta_menu_hits_exit=$?"
diff builds/demo98/game3.js builds/demo99/game3.js | grep -iE "menu|newGame|new.game|localStorage|wipe|keepPlaying|confirm" ; echo "game3_delta_menu_hits_exit=$?"
diff builds/demo98/test3.mjs builds/demo99/test3.mjs | grep -iE "menu|newGame|localStorage|wipe" | head -5; echo "test_delta_menu_hits done"
echo "--- cdp identical? ---"; cmp builds/demo98/cdp_test3.mjs builds/demo99/cdp_test3.mjs && echo CDP_IDENTICAL
echo "=== game-side gate code (game3.js) ==="
grep -n "newGame\|asks first\|keepPlaying\|confirmNew\|wipe" builds/demo99/game3.js | head -30
grep -n "newGame\|confirmNew\|wipe" builds/demo99/world.js builds/demo99/page3.html 2>/dev/null | head -20
echo "=== DONE ==="
