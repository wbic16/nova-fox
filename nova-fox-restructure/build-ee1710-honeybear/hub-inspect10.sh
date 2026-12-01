#!/bin/bash
set -u
D=~/nf-ship-ee1705/builds/demo162
echo "=== captain test block ==="; grep -n "captain:" "$D/test3.mjs" | head -40
sed -n '6260,6420p' "$D/test3.mjs"
