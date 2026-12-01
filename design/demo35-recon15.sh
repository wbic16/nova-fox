#!/bin/bash
A=~/nf-env/areas/demo35/engine/integration
echo "===== KeyX / KeyJ / KeyK usage ====="
grep -n '"KeyX"\|"KeyJ"\|"KeyK"' $A/game3.js | head
echo "===== monsterSpeed ====="
grep -n 'monsterSpeed()' $A/world.js | head -3
sed -n "$(grep -n 'monsterSpeed()' $A/world.js | head -1 | cut -d: -f1),+4p" $A/world.js
echo "===== ITEM_DEFS weapons ====="
grep -n 'sword:\|lance:' $A/world.js | head -4
sed -n "$(grep -n 'ITEM_DEFS = ' $A/world.js | head -1 | cut -d: -f1),+30p" $A/world.js | grep -A3 'sword\|lance'
echo "===== REALM_PALETTES fields ====="
sed -n "$(grep -n 'REALM_PALETTES' $A/world.js | head -1 | cut -d: -f1),+12p" $A/world.js
echo "===== audio MANIFEST format ====="
head -12 ~/nf-env/areas/demo35/audio/narration-audio-joy/MANIFEST.md
grep -n 'guardian-kill\|guardian-contact\|strike-kill\|BEAT-death' ~/nf-env/areas/demo35/audio/narration-audio-joy/MANIFEST.md
