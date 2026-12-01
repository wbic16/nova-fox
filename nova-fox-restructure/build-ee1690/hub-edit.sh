#!/bin/bash
set -eu
cd ~/nf-build-ee1690
python3 /tmp/hub-edit-world-1690.py
python3 /tmp/hub-edit-game-1690.py
python3 /tmp/hub-edit-test-1690.py
node --check builds/demo159/world.js && echo "world syntax ok" || true
node --check builds/demo159/game3.js && echo "game syntax ok" || true
node --check builds/demo159/test3.mjs && echo "test syntax ok" || true
