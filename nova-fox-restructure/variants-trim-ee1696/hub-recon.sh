#!/bin/bash
# Recon for the variants trim (EE 1696): registry location, hub archive, wikibox.
set -u
cd ~/nf-repo || exit 1
git fetch origin exo 2>&1 | tail -2
echo "EXO_HEAD: $(git rev-parse origin/exo)"
echo "--- demo trees (last 6):"
ls builds/ | tail -6
echo "--- registry candidates in demo160:"
grep -ln "1405" builds/demo160/*.js builds/demo160/*.html builds/demo160/*.mjs 2>/dev/null
echo "--- 'Earlier Nova Foxes' / VARIANTS markers:"
grep -n "Earlier Nova Foxes" builds/demo160/*.js builds/demo160/*.html builds/demo160/*.mjs 2>/dev/null | head -5
grep -n "VARIANTS" builds/demo160/*.js builds/demo160/*.mjs 2>/dev/null | head -10
echo "--- hub archive:"
ls ~/nf-variants/
echo "--- manifest head:"
head -c 1200 ~/nf-variants/manifest.json; echo
echo "--- wikibox repo:"
ls ~/wikibox-repo/nova-fox/ 2>/dev/null
cd ~/wikibox-repo 2>/dev/null && git rev-parse HEAD && git status --porcelain | head -5
echo "--- wiki source mentions of earlier/variants:"
grep -n -i "earlier nova\|variant" ~/wikibox-repo/nova-fox/build-wiki.py | head -20
