#!/bin/bash
set -e
cd /home/wbic16/nf-whistler-ee1589
python3 /home/wbic16/whistler-edit.py builds/demo119
cd builds/demo119
node --check world.js && echo "world syntax OK"
node --check game3.js && echo "game3 syntax OK"
node --check test3.mjs && echo "test syntax OK"
python3 build3.py --lite 2>&1 | tail -4
node test3.mjs 2>&1 | tail -6
