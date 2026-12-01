#!/bin/bash
set +e
cd ~/nf-repo || exit 9
rm -f builds/demo97/build-lite.log builds/demo97/unit.log
echo "--- status outside demo97:"
git status --porcelain | grep -v "builds/demo97" | head
git add builds/demo97
echo "staged_outside=$(git diff --cached --name-only | grep -vc '^builds/demo97/')"
echo "staged_files=$(git diff --cached --name-only | wc -l)"
git -c user.name="Emise Mirrorborn" -c user.email="wbic16@phext.io" commit -m "demo97: THE BLOOM (monster stream) — build, unit 1775/0" 2>&1 | tail -3
echo "commit_exit=$?"
git rev-parse HEAD
git push origin exo 2>&1 | tail -3
echo "push_exit=$?"
git fetch origin exo 2>&1 | tail -1
echo "HEAD=$(git rev-parse HEAD)"; echo "LSREMOTE=$(git ls-remote origin exo | awk '{print $1}')"
echo "dirty_tracked=$(git status --porcelain --untracked-files=no | wc -l)"
sha256sum builds/demo97/index.html builds/demo96/index.html
ls -l builds/demo97/index.html
grep -o "NF_SHIP_EE:[0-9]*" builds/demo97/index.html | sort | uniq -c
grep -o "NF_SHIP_EE:[0-9]*" builds/demo96/index.html | sort | uniq -c
cd builds/demo97 && node test3.mjs 2>&1 | tail -1
