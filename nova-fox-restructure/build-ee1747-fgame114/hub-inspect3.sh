#!/bin/bash
set -u
W=~/nf-build-ee1747/builds/demo171/world.js
T=~/nf-build-ee1747/builds/demo171/test3.mjs
echo "=== constants 495-600 ==="; sed -n '495,600p' "$W"
echo "=== guardianPhase ==="; sed -n '665,680p' "$W"
echo "=== test imports ==="; sed -n '1,60p' "$T"
echo "=== F-GAME-96 guardian block ==="; grep -n "F-GAME-96\|fgame96\|strike.*guardian\|guardian.*strike" "$T" | head -20
