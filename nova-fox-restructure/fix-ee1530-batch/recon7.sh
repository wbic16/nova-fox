#!/bin/bash
cd ~/nf-ee1522/builds/demo101 || exit 1
head -120 test3.mjs
echo "=== how tests import ==="; grep -n "import\|_built_module\|readFileSync" test3.mjs | head -40
echo "=== F-GAME-62 pins ==="; grep -n "F-GAME-62\|joyAnchor\|JOY_" test3.mjs | head -40
echo "=== galaxy pins ==="; grep -n "galaxyView\|skyGalaxies\|SKY_GAL" test3.mjs | head -40
echo "=== sword pins ==="; grep -n "ITEM_DEFS\|damage" test3.mjs | head -60
