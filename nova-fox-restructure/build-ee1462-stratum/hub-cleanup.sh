#!/bin/bash
set +e
cd ~/nf-repo || exit 9
git rm -q builds/demo92/probe-stratum-tmp.mjs
echo "staged=$(git diff --cached --name-only)"
git -c user.name="nova-fox producer" -c user.email="producer@nova-fox.local" commit -m "demo92: remove stray probe scratch file left by the stratum pace probe"
echo "commit_exit=$?"
echo "new_head=$(git rev-parse HEAD)"
git push origin exo 2>&1 | tail -2
echo "ls_remote=$(git ls-remote origin exo)"
echo "tracked_dirty=$(git status --porcelain --untracked-files=no | wc -l)"
ls builds/demo92/probe-stratum-tmp.mjs 2>&1
sha256sum builds/demo92/index.html; grep -o 'NF_SHIP_EE:[0-9]*' builds/demo92/index.html | sort | uniq -c
cd builds/demo92 && node test3.mjs > /tmp/demo92-unit3.log 2>&1; echo "unit_exit=$?"; grep -E "passed, .* failed" /tmp/demo92-unit3.log | tail -1
