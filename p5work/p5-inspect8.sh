#!/bin/bash
grep -l "154.1:8080" ~/*.sh 2>/dev/null | grep -v p5-inspect | head -8
echo ---
F=$(grep -l "154.1:8080" ~/*.sh 2>/dev/null | grep -v p5-inspect | head -1)
echo "== $F"
cat "$F" 2>/dev/null | head -60
