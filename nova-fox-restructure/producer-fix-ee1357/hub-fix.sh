#!/bin/bash
set +e
echo "=== PRODUCER FIX EE1357 FIX+COMMIT START ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "repo_head=$(git rev-parse HEAD)"
if [ "$(git rev-parse HEAD)" != "f8edfcdb26f454953335c2c23695323317648f8f" ]; then echo "STOP_HEAD_MISMATCH"; exit 1; fi
echo "--- lite emit lines 435-520 ---"
sed -n '435,520p' builds/demo73/build3.py
echo "--- create producer worktree ---"
if [ -d ~/nf-partnames ]; then echo "EXISTS_nf-partnames"; git -C ~/nf-repo worktree list | grep partnames; else
git -C ~/nf-repo worktree add -b producer-partnames-ee1357 ~/nf-partnames f8edfcdb26f454953335c2c23695323317648f8f 2>&1; echo "wt_exit=$?"
fi
cd ~/nf-partnames || exit 1
echo "wt_head=$(git rev-parse HEAD) branch=$(git branch --show-current) status=$(git status --porcelain | wc -l)"
echo "--- before PART_NAMES ---"
grep -n -A2 "PART_NAMES = " builds/demo73/build3.py
python3 - <<'PY'
import pathlib
p=pathlib.Path("builds/demo73/build3.py")
t=p.read_text()
old='''    PART_NAMES = ["three", "wasm-core", "narration", "intro", "world",
                  "economy", "solver", "forms", "speedrun", "banter",
                  "scheme", "ideas", "gdial", "feedback", "shiplog", "mp", "game"]'''
new='''    PART_NAMES = ["three", "wasm-core", "narration", "intro", "world",
                  "economy", "solver", "forms", "speedrun", "banter",
                  "scheme", "ideas", "collectibles", "xfactor", "gdial",
                  "feedback", "shiplog", "mp", "game"]'''
assert t.count(old)==1, f"old count {t.count(old)}"
p.write_text(t.replace(old,new))
print("EDIT_OK")
PY
echo "edit_exit=$?"
echo "--- after PART_NAMES ---"
grep -n -A3 "PART_NAMES = " builds/demo73/build3.py
echo "--- diff ---"
git diff
echo "diff_files:"; git diff --name-only
echo "--- commit ---"
git add builds/demo73/build3.py 2>&1
git -c user.name="nova-fox producer" -c user.email="producer@nova-fox.local" commit -m "fix(demo73): extend Lite PART_NAMES with collectibles+xfactor (EE1356 defect)" -m "Landed legs added collectibles.js and xfactor.js to parts in build3.py but did not extend the Lite section PART_NAMES (17 names for 19 content parts), causing IndexError at build3.py:430 during python3 build3.py --lite in the EE1356 stamp rebuild. Insert collectibles and xfactor after ideas, matching parts order, before gdial. Producer fix for next consumer window; no stamp, no push." 2>&1; echo "commit_exit=$?"
echo "producer_commit=$(git rev-parse HEAD)"
git log --oneline -2
git show --stat HEAD | head -20
echo "status_after=$(git status --porcelain | wc -l)"; git status --porcelain | head
echo "origin_exo_now=$(git -C ~/nf-repo rev-parse origin/exo)"
echo "=== FIX DONE ==="
