#!/bin/bash
set +e
P=~/nf-producer-ee1640-f98fresh/builds/demo146
echo "=== probe-1034: guide/tune/rift usage ==="
grep -n "guide\|Digit1\|Digit4\|Digit9\|splash\|teleportTo\|invuln" $P/probe-1034.mjs | head -40
echo "=== game3: what gates tune->rift ==="
grep -n "guideCurrent\|tune\|playedNotes\|noteSeq" $P/game3.js | grep -i "rift\|open" | head -20
grep -n "function.*[Tt]une\|onNote\|playNote" $P/game3.js | head -20
