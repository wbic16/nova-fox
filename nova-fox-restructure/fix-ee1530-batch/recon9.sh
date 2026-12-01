#!/bin/bash
cd ~/nf-ee1522/builds/demo101 || exit 1
sed -n '330,392p' build3.py
echo "=== F62 cone ==="; sed -n '11418,11535p' test3.mjs
echo "=== sky follow camera ==="; grep -n "skyGroup.position\|skyGroup" game3.js | head
echo "=== joy debug hook ==="; grep -n "joy" game3.js | sed -n '1,10p'; grep -n "joyState\|joy:" game3.js | head
