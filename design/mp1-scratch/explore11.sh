#!/bin/bash
D=/home/wbic16/nf-env/areas/mp1/builds/demo58
echo "=== key candidates ==="; grep -n "Backquote\|\"Slash\"\|\"Quote\"\|\"Equal\"" $D/game3.js | head -8
echo "=== nfConsole toggle key ==="; grep -n "nfConsoleToggle" $D/game3.js | head -4
echo "=== strike site A context 4400,4445 ==="; sed -n '4400,4445p' $D/game3.js
echo "=== purse html/css ==="; grep -n "#purse\b" $D/page3.html | head -4; sed -n '710,722p' $D/page3.html
echo "=== test3 tail ==="; tail -30 $D/test3.mjs
echo "=== test3 shiplog section ==="; sed -n '4200,4240p' $D/test3.mjs
