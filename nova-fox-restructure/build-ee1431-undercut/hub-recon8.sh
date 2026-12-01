#!/bin/bash
set +e
cd ~/nf-repo/builds/demo82 || exit 9
echo "=== worldSrc pins ==="; grep -n "worldSrc.includes\|worldSrc\.match\|WORLD_SRC\|world\.js.*includes" test3.mjs | head -40
echo "=== src pins mentioning kind lists ==="; grep -n "includes('.*kind ===" test3.mjs | head -40
echo "=== gameSrc pins with kind ==="; grep -n "gameSrc.includes" test3.mjs | head -40
