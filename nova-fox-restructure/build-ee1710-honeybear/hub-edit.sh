#!/bin/bash
set -eu
cd ~/nf-build-ee1710
python3 /tmp/hub-edit-world-1710.py
python3 /tmp/hub-edit-game-1710.py
python3 /tmp/hub-edit-test-1710.py
node --check builds/demo163/world.js && echo "world syntax ok"
node --check builds/demo163/game3.js && echo "game syntax ok"
node --check builds/demo163/test3.mjs && echo "test syntax ok"
