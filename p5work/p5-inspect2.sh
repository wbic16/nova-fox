#!/bin/bash
cd ~/nf-repo/builds/demo46 || exit 1
ls -la
echo ---SIZES---
wc -l world.js game3.js test3.mjs 2>/dev/null
echo ---REALMS---
grep -n "REALMS\|const REALM\|realmId" world.js | head -40
