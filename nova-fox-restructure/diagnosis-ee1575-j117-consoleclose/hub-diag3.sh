#!/bin/bash
set +e
echo "=== DIAG3 GAME CODE demo110 pause/resume/movement ==="
cd ~/nf-repo || exit 1
G=builds/demo110/game3.js
W=builds/demo110/world.js
echo "--- console open/close in game3.js ---"
grep -n "consoleOpen\|conOpen\|console.*open\|isConsole\|devConsole\|conRun\|toggleConsole" "$G" | head -n 80
echo "--- pause / paused ---"
grep -n "paused\|pauseGame\|gamePaused" "$G" | head -n 80
echo "--- requestAnimationFrame / tick / main loop ---"
grep -n "requestAnimationFrame\|function tick\|function loop\|animate(" "$G" | head -n 40
echo "--- movement keys / velocity ---"
grep -n "state.vel\|keysDown\|keyState\|moveSpeed\|WALK_SPEED\|SPEED" "$G" | head -n 100
echo "--- Backquote handling ---"
grep -n "Backquote\|backquote\|grave" "$G" | head -n 40
grep -n "Backquote" builds/demo110/page3.html | head
echo "--- gravity / slide / idle wander ---"
grep -n "gravDir\|slide\|wander\|idle" "$G" | head -n 60
echo "=== DIAG3 DONE ==="
