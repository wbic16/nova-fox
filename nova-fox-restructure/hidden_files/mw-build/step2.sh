#!/bin/bash
set -e
mkdir -p ~/nf-repo/audio/music
cp ~/nova-fox-music/01-nova-prime.ogg ~/nova-fox-music/02-ashfall-haven.ogg ~/nova-fox-music/03-ni-knight.ogg ~/nova-fox-music/04-logos-prime.ogg ~/nova-fox-music/05-elven-path.ogg ~/nova-fox-music/06-orchid-flow.ogg ~/nova-fox-music/07-halycon-vector.ogg ~/nova-fox-music/08-delta-wood.ogg ~/nova-fox-music/09-best-willow.ogg ~/nova-fox-music/10-plain-view.ogg ~/nova-fox-music/11-monster-fight.ogg ~/nova-fox-music/12-rift-traversal.ogg ~/nf-repo/audio/music/
ls -l ~/nf-repo/audio/music/ | tail -n 13
sha256sum ~/nf-repo/audio/music/*.ogg | head -n 3
python3 /tmp/patch_all.py
python3 /tmp/patch_test.py
cd ~/nf-repo/builds/demo73
node --check game3.js && echo "game3 syntax OK"
python3 build3.py 2>&1 | tail -n 8
sha256sum index.html; stat -c '%s' index.html; grep -o 'NF_SHIP_EE:[0-9]*' index.html | sort | uniq -c
node --check _built_module3.mjs && echo "built module syntax OK"
ls -l assets/1319/music/ | tail -n 14
cat assets/1319/music/manifest.json | head -n 20
