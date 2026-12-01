#!/bin/bash
D=~/nf-ship66/builds/demo66
echo "=== game3 5240-5340 ==="; sed -n '5240,5340p' $D/game3.js
echo "=== game3 5495-5560 ==="; sed -n '5495,5560p' $D/game3.js
echo "=== test imports/head ==="; sed -n '1,80p' $D/test3.mjs
echo "=== test monster section 300-660 ==="; sed -n '300,660p' $D/test3.mjs
