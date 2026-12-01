#!/bin/bash
set -u
cd /home/wbic16/nf-repo || exit 99
echo "HEAD=$(git rev-parse HEAD)"
echo "ORIGIN_EXO=$(git rev-parse origin/exo 2>&1)"
cd builds/demo38 || exit 99
echo "=== FILES ==="
ls -l game3.js page3.html ideas.js world.js test3.mjs cdp_test3.mjs index.html 2>&1
wc -l game3.js page3.html ideas.js world.js test3.mjs cdp_test3.mjs index.html 2>&1

echo "=== Q7 index invariants ==="
sha256sum index.html
stat -c '%s %n' index.html
grep -o 'NF_SHIP_EE:[0-9]*' index.html | sort | uniq -c
echo "-- coords in index/game (gravity/form/idea) --"
grep -n -i 'gravityCoord\|formCoord\|ideaCoord\|boardCoord\|BACKEND' game3.js | head -120
grep -o 'NF_SHIP_EE[^"<]*' index.html | head

echo "=== Q1 board page3 ==="
grep -n -i 'board\|leaderboard\|hudpanel' page3.html
echo "-- page3 board panel excerpt (context around id=board) --"
grep -n 'id="board"\|id=.board' page3.html
awk '/id="board"/{s=NR-2} s&&NR>=s&&NR<=s+40{print NR": "$0}' page3.html | head -60

echo "=== Q1 board game3 ==="
grep -n -i 'board\|leaderboard' game3.js | head -160
echo "-- renderBoard function --"
awk '/function renderBoard|renderBoard *=|const renderBoard/{f=1} f{print NR": "$0; c++} f&&c>90{exit}' game3.js
echo "-- B key / toggleBoard --"
grep -n "'KeyB'\|\"KeyB\"\|KeyB\|toggleBoard\|boardOpen\|showBoard\|closeBoard" game3.js | head -80

echo "=== Q2 BACKEND full block ==="
awk '/BACKEND *=/{f=1} f{print NR": "$0; c++} f&&c>80{exit}' game3.js
grep -n 'BACKEND' game3.js | head -60

echo "=== Q2 ideas game3 ==="
grep -n 'ideaCoord\|ideaRows\|renderIdeas\|fetchIdeas\|loadIdeas\|parseIdea' game3.js | head -120
echo "-- renderIdeas function --"
awk '/function renderIdeas|renderIdeas *=/{f=1} f{print NR": "$0; c++} f&&c>100{exit}' game3.js

echo "=== Q2 ideas.js full grep ==="
grep -n 'function\|const .*=\|exports\|parse\|STATUS\|status\|shipEE\|ship_ee' ideas.js | head -200
echo "-- ideas.js parse functions excerpt --"
awk '/parse/{f=NR} END{}' ideas.js
grep -n 'parseIdea\|parseIdeas\|ideaLine\|ideaRow' ideas.js game3.js test3.mjs | head -120

echo "=== Q3 roadmap grep ==="
for f in game3.js page3.html ideas.js world.js test3.mjs cdp_test3.mjs index.html; do echo "--- $f"; grep -n -i 'roadmap' "$f" || echo "(no hits)"; done

echo "=== Q4 shipped/changelog/EEs ==="
for f in game3.js page3.html ideas.js world.js test3.mjs cdp_test3.mjs index.html; do echo "--- $f 1056"; grep -n '1056' "$f" | head -20; echo "--- $f 1065"; grep -n '1065' "$f" | head -20; echo "--- $f changelog"; grep -n -i 'changelog' "$f" | head -20; echo "--- $f shipped"; grep -n -i 'shipped' "$f" | head -40; done

echo "=== Q5 hudpanel idiom ==="
grep -n 'hudpanel' page3.html game3.js | head -200
echo "-- toggles / open / close panels --"
grep -n 'toggle\|openPanel\|closePanel\|closeAll\|hidePanel\|showPanel\|Escape\|keydown\|typing\|isTyping\|document.activeElement\|TEXTAREA\|INPUT' game3.js | head -240
echo "-- keydown handler excerpt(s) --"
grep -n 'addEventListener.*keydown\|onkeydown' game3.js page3.html
awk '/addEventListener\(.keydown/{f=1} f{print NR": "$0; c++} f&&c>140{exit}' game3.js

echo "=== Q6 board tests ==="
echo "-- test3 board count"; grep -c -i 'board' test3.mjs; grep -n -i 'board' test3.mjs | head -120
echo "-- cdp board count"; grep -c -i 'board' cdp_test3.mjs; grep -n -i 'board' cdp_test3.mjs | head -120
echo "-- ideas/roadmap tests counts"; grep -c -i 'idea' test3.mjs; grep -c -i 'idea' cdp_test3.mjs; grep -n -i 'idea' test3.mjs | head -60

echo "=== Q1/Q2 extra: marks/forms data in renderBoard context ==="
grep -n 'markRows\|boardRows\|formRows\|marksCoord\|leader' game3.js | head -120
echo "=== DONE ==="
