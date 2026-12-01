#!/bin/bash
set +e
cd ~/nf-repo || exit 1
G=builds/demo99/game3.js
echo "=== enclosing function of L9035 recordStandings ==="; awk 'NR>=8950 && NR<=9040 && /^function |^  function |recordStandings/' $G; grep -n "^function syncHud\|function syncHud" $G | head -2
awk 'NR<9035 && /^function [A-Za-z]/{f=$0; ln=NR} END{print "last function before 9035:", ln, f}' $G
awk 'NR<5795 && /^function [A-Za-z]/{f=$0; ln=NR} END{print "last function before 5795:", ln, f}' $G
echo "=== totalScore def ==="; L=$(grep -n "function totalScore" $G builds/demo99/world.js 2>/dev/null | head -1); echo "$L"
grep -rn "totalScore" builds/demo99/*.js | head -8
echo "=== where is L9035 function called from ==="; sed -n '9020,9036p' $G
echo "=== DONE ==="
