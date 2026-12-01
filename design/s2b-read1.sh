#!/bin/bash
# s2b-read1.sh — print the console machinery region of game3.js.
set -u
D=~/nf-env/areas/s2bgate/builds/demo49
sed -n '7960,8060p' "$D/game3.js"
echo "----- LEGS + COMMANDS + RUN -----"
sed -n '8140,8360p' "$D/game3.js"
