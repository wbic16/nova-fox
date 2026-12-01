#!/bin/bash
cd ~/nf-repo || exit 1
echo "== top level =="
ls
echo "== demo42 tree =="
ls builds/demo42/ | head -60
echo "== sizes =="
du -sh builds/demo42
ls -la builds/demo42/*.js builds/demo42/*.html builds/demo42/*.py 2>/dev/null | head -30
echo "== unit tests =="
find builds/demo42 -name '*test*' -o -name '*unit*' | head -20
echo "== BACKEND consts =="
grep -rn "tunnelCoord\|gravityCoord" builds/demo42 --include='*.js' -l
grep -rn "1.1.8" builds/demo42 --include='*.js' | head -5
