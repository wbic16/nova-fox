#!/bin/bash
set +e
echo "exo_lsremote:"; git -C ~/nf-repo ls-remote origin exo
echo "nf_repo_head=$(git -C ~/nf-repo rev-parse HEAD)"
echo "ship_wt_head=$(git -C ~/nf-ship-ee1356 rev-parse HEAD)"
git -C ~/nf-ship-ee1356 status --porcelain
echo "assets1357_count=$(find ~/nf-ship-ee1356/builds/demo73/assets/1357 -type f | wc -l)"
ls ~/nf-ship-ee1356/builds/demo73/assets/1357/
echo "PART_NAMES count check:"
python3 - <<'PY'
names=["three", "wasm-core", "narration", "intro", "world","economy", "solver", "forms", "speedrun", "banter","scheme", "ideas", "gdial", "feedback", "shiplog", "mp", "game"]
print(len(names), names)
PY
grep -n "collectibles.js\|xfactor.js" ~/nf-ship-ee1356/builds/demo73/build3.py | head
# awsbox staging untouched check via hub ssh
ssh -o BatchMode=yes -o ConnectTimeout=15 wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html; grep -o "NF_SHIP_EE:[0-9]*" ~/fox-phext-launch/site/index.html | sort | uniq -c' 2>&1 | head -20
