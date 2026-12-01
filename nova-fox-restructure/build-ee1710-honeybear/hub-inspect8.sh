#!/bin/bash
set -u
D=~/nf-ship-ee1705/builds/demo162
echo "=== test imports captain/whistler ==="; grep -n "CAPTAIN_\|WHISTLER_\|captain\|whistler" "$D/test3.mjs" | head -60
echo "=== surface fight pins ==="; grep -n "surface" "$D/test3.mjs" | head -60
