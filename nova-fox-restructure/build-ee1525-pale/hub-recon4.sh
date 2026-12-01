#!/bin/bash
set +e
cd ~/nf-repo/builds/demo98 || exit 9
sed -n '2435,2505p' world.js
echo "=== build invocation prior ==="
cat ~/nf-repo/builds/demo98/build3.py | head -n 60
ls builds 2>/dev/null; ls
grep -rn "guardianStrikeDamage" test3.mjs | head -3
grep -n "halycon" test3.mjs | head -n 20
# halycon density 0: check how scroll spawning works - does getScroll spawn monsters if density 0 trees? check monster rise code above riseKind
sed -n '1300,1355p' world.js
