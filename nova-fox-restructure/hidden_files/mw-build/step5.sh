#!/bin/bash
cd ~/nf-repo
echo "== commit files (non-demo73-copy deltas of interest) =="
git show --stat HEAD | grep -E "game3|page3|build3|test3|index.html|_built|audio/music|manifest" | head -n 30
echo "== files changed vs demo72 (source files) =="
for f in game3.js page3.html build3.py test3.mjs world.js; do
  if cmp -s builds/demo72/$f builds/demo73/$f; then echo "$f: identical"; else echo "$f: CHANGED ($(git diff --no-index --stat builds/demo72/$f builds/demo73/$f 2>/dev/null | tail -1))"; fi
done
echo "== final invariants =="
sha256sum builds/demo73/index.html builds/demo72/index.html; stat -c '%s %n' builds/demo73/index.html
grep -o 'NF_SHIP_EE:[0-9]*' builds/demo73/index.html | sort | uniq -c
grep -c 'MUSIC_MANIFEST' builds/demo73/index.html
echo "== preserved dirt =="; git status --porcelain
echo "== per-track =="; python3 -c "import json; m=json.load(open('builds/demo73/assets/1319/music/manifest.json')); [print(t['file'], t['bytes'], t['sha256'][:12]) for t in m['tracks']]; print('TOTAL', m['totalBytes'])"
