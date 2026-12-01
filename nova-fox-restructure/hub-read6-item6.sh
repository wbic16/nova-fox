#!/bin/bash
D=~/nf-ship66/builds/demo66
echo "=== test snare/pack sections ==="; grep -n "snare\|pack\|PACK\|_noteSeen\|search" $D/test3.mjs | head -n 60
echo "=== summary tail ==="; tail -n 40 $D/test3.mjs
echo "=== build3.py head ==="; sed -n '1,120p' $D/build3.py
