#!/bin/bash
set -u
cd ~/nf-repo || exit 9
echo "=== PWD ==="; pwd
echo "=== FETCH ==="
git fetch origin exo 2>&1
echo "fetch_exit=$?"
echo "=== HEAD BEFORE ==="
git rev-parse HEAD
git log --oneline -5 HEAD
echo "=== ORIGIN EXO ==="
git rev-parse origin/exo
echo "=== STATUS PORCELAIN ==="
git status --porcelain
echo "=== DEMO43 SCOPED STATUS ==="
git status --porcelain -- builds/demo43
echo "=== DEMO43 DIFFSTAT ==="
git diff --stat -- builds/demo43
echo "=== DEMO43 FILES HASHES BEFORE ==="
for f in cdp_test3.mjs world.js game3.js test3.mjs _built_module3.mjs index.html; do sha256sum builds/demo43/$f; wc -c builds/demo43/$f; done
grep -o "NF_SHIP_EE:[0-9]*" builds/demo43/index.html | head
echo "=== ANCESTOR CHECKS (0=yes ancestor of origin/exo) ==="
for c in c95775f3016531ef4449867ff761e2281d3d488f adf9769 11d19cd173e9f2c0f7718a37778f955b0da9062b 6ce1c5a 1ff851b f3ddd35 97f6f670cc15cb3dab4ecc7e4c95e46e263007b0 0fe4aa39bd731d12724547b9c53225b7253d28f9 7faf5dd6d38e1a661c3282a1d96eaffc8eccbd35 9543acb837f00f20fcda7d679cca5fe4ae1c652a 6f4b373 29f0c06bc890d4cc0242684844347ccc0db2048c 5d278f560ac8ab00917117f6506ce03cd1d06bd7 edbc7ac1388a1102d8fe8855e6e28b316f87b5d1 38235657e596c9f6f1d22f8067eb40b28bbdf086 31629b8 a14cbeb; do
  if git cat-file -e $c^{commit} 2>/dev/null; then
    full=$(git rev-parse $c)
    if git merge-base --is-ancestor $c origin/exo; then echo "$c $full ANCESTOR"; else echo "$c $full NOT-ANCESTOR"; fi
  else echo "$c MISSING-OBJECT"; fi
done
echo "=== DEMO43 LOG 7faf5dd..origin/exo ==="
git log --oneline 7faf5dd6d38e1a661c3282a1d96eaffc8eccbd35..origin/exo -- builds/demo43
echo "--- count ---"
git log --oneline 7faf5dd6d38e1a661c3282a1d96eaffc8eccbd35..origin/exo -- builds/demo43 | wc -l
echo "=== DEMO43 DIFF 7faf5dd vs origin/exo ==="
git diff --stat 7faf5dd6d38e1a661c3282a1d96eaffc8eccbd35 origin/exo -- builds/demo43
echo "=== HEAD vs origin/exo ==="
git rev-parse HEAD origin/exo
git log --oneline HEAD..origin/exo | head -n 30
echo "=== BRANCH ==="
git branch --show-current; git status -sb | head -n 5
