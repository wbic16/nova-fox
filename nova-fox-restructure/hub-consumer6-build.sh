#!/bin/bash
set -u
echo "=== TIME ==="; date -Is; echo "EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd /home/wbic16/nf-repo && git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "origin_exo=$(git rev-parse origin/exo)"
if [ -d /home/wbic16/nf-consumer-item6 ]; then
  echo "consumer worktree exists"
  cd /home/wbic16/nf-consumer-item6 && git status --porcelain=v1 -b | head -20; echo "HEAD=$(git rev-parse HEAD)"
else
  git -C /home/wbic16/nf-repo worktree add --detach /home/wbic16/nf-consumer-item6 origin/exo 2>&1; echo "worktree_add_exit=$?"
  cd /home/wbic16/nf-consumer-item6 && echo "HEAD=$(git rev-parse HEAD)"; git status --porcelain=v1 -b | head
fi
cd /home/wbic16/nf-consumer-item6
if [ -e builds/demo68 ]; then echo "DEMO68_ALREADY_EXISTS"; ls builds/demo68 | head; else
  cp -a builds/demo66 builds/demo68; echo "cp_exit=$?"; ls builds/demo68 | head -20
fi
for f in world.js game3.js test3.mjs; do cp /home/wbic16/nf-item6/builds/demo67/$f builds/demo68/$f; echo "copied $f"; done
echo "=== SHA VERIFY demo68 ==="
sha256sum builds/demo68/world.js builds/demo68/game3.js builds/demo68/test3.mjs
echo "expected world 09adc5605bbf40729de39515b0f81e61e61df1d2bf8be9aeaf19bdc34e094683"
echo "expected game3 be5ea3d707dad9b84dacf2a80bac7fa2c5d7120320ccf621bc361193295eec22"
echo "expected test3 38be5c086f5064fe32a5a19b4c0954a1609bf0624ca788727b52710418202dea"
grep -n "NF_SHIP_EE" builds/demo68/game3.js | head -3
echo "=== BUILD ==="
cd builds/demo68 && python3 build3.py --lite 2>&1 | tail -40; echo "build_exit=${PIPESTATUS[0]}"
echo "=== BUILD ARTIFACTS ==="
ls -la index.html lite.html 2>&1; ls assets/ 2>&1; grep -c "NF_SHIP_EE:1198" index.html lite.html 2>&1 || true
grep -o "narration" index.html | head -1 || true
python3 -c "import re; t=open('index.html').read(); print('intro_film_embedded=', 'phext-intro' in t or '__INTRO_VIDEO' in t); print('len=', len(t))"
echo "=== UNIT ==="
node test3.mjs 2>&1 | tail -20; echo "unit_pipe_exit=${PIPESTATUS[0]}"
node test3.mjs 2>&1 | grep -E "passed|failed" | tail -5
