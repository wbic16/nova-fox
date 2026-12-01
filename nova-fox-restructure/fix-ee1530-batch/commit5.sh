#!/bin/bash
set -e
cd ~/nf-ee1522/builds/demo101
python3 ~/edit5c-ee1530.py
python3 build3.py >/dev/null
node test3.mjs 2>&1 | tail -2
cd ~/nf-ee1522
git add builds/demo101
git commit -q -m "F-GAME-72: Joy leans subtly toward the active waypoint (EE 1531)

world.js: joyGuidedAnchor + JOY_WAYPOINT_LEAN=0.35 +
JOY_GUIDE_MAX_OFF_AXIS_RAD=0.52 — joyAnchor's offset rotated toward
the waypoint bearing by 0.35 of the gap, clamped inside the F-GAME-62
cone; length/height preserved; null waypoint passes the anchor through
value-for-value. game3.js stepJoy applies it only under stepWaypoint's
showing condition (Nova, quest unfinished, outside the Hall).
Suite 1878/0."
git rev-parse HEAD
