#!/bin/bash
set +e
cd ~/nf-repo || exit 1
G=builds/demo99/game3.js
echo "=== standings + recordStandings L3560-3580 ==="; sed -n '3560,3580p' $G
echo "=== toggleMenu L10367-10400 ==="; sed -n '10367,10400p' $G
echo "=== startNewGame ==="; L=$(grep -n "function startNewGame" $G | cut -d: -f1); sed -n "${L},$((L+20))p" $G
echo "=== LS wrapper ==="; grep -n "const LS\|LS = {" $G | head -3; sed -n "$(grep -n 'const LS' $G | head -1 | cut -d: -f1),+12p" $G
echo "=== recordStandings call sites context 5795/9035 ==="; sed -n '5790,5800p' $G; sed -n '9030,9040p' $G
echo "=== NOVA_FOX3.standings expose ==="; grep -n "standings" $G | grep -i "NOVA\|expose\|standings," | head; grep -n "standings:" $G | head -5
grep -n "get standings\|standings()" $G | head -5
echo "=== DONE ==="
