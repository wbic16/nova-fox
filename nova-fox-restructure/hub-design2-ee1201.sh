#!/bin/bash
set -u
for d in /home/wbic16/nf-repo /home/wbic16/nf-ship66 /home/wbic16/nf-consumer42; do echo "=== $d ==="; [ -d "$d" ] && { cd "$d"; git rev-parse HEAD 2>&1; git status --porcelain=v1 -b 2>&1 | head -5; ls builds/ 2>/dev/null | tail -20; }; done
D=/home/wbic16/nf-ship66/builds/demo66
echo "=== demo66 files $D ==="; ls "$D" | head -80
echo "=== monster grep ==="; grep -n -i "monster" "$D/game3.js" | head -140
echo "=== world monster/realm ==="; grep -n -i "monster\|realm" "$D/world.js" | head -120
