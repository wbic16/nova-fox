#!/bin/bash
set +e
cd ~/nf-xs1-ee1588/builds/demo117 || exit 9
python3 /home/wbic16/edit-xs1.py; echo "edit_exit=$?"
node --check world.js 2>&1 | head -5; echo "world_parse=$?"
python3 build3.py > /tmp/xs1-build3.txt 2>&1; echo "build3_exit=$?"; tail -5 /tmp/xs1-build3.txt
node test3.mjs > /tmp/xs1-unit.txt 2>&1; echo "unit_exit=$?"
grep -E "XS-1 pin" /tmp/xs1-unit.txt
tail -3 /tmp/xs1-unit.txt
