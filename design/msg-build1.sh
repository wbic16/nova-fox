#!/bin/bash
cd ~/nf-env/areas/demo43/engine/integration || exit 1
node --check world.js && echo "world.js syntax ok"
python3 build3.py 2>&1 | tail -3
node --check _built_module3.mjs && echo "built module syntax ok"
python3 build3.py --lite 2>&1 | tail -3
ls -la index.html lite.html
stat -c '%n %s' lite.html
