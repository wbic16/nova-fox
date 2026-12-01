#!/bin/bash
set -u
D=~/nf-ship-ee1685/builds/demo158
echo "=== buildMonsterMesh 5040-5330 ==="; sed -n '5040,5330p' "$D/game3.js"
