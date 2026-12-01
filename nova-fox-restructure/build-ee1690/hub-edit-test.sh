#!/bin/bash
set -eu
cd ~/nf-build-ee1690
python3 /tmp/hub-edit-test-1690.py
node --check builds/demo159/world.js && echo "world syntax ok"
node --check builds/demo159/game3.js && echo "game syntax ok"
node --check builds/demo159/test3.mjs && echo "test syntax ok"
