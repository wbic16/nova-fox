#!/bin/bash
set -eu
python3 /tmp/hub-edit.py
cd ~/nf-build-ee1721/builds/demo165
node --check world.js 2>&1 || true
grep -n "approachProgress" world.js game3.js test3.mjs | head -n 30
