#!/bin/bash
set +e
cd ~/nf-repo || exit 9
echo "=== BEFORE ==="
echo "BRANCH=$(git rev-parse --abbrev-ref HEAD)"
echo "HEAD_BEFORE=$(git rev-parse HEAD)"
echo "DIRTY_BEFORE=$(git status --porcelain --untracked-files=no | wc -l)"
git fetch origin exo; echo "fetch_exit=$?"
echo "ORIGIN_EXO=$(git rev-parse origin/exo)"
echo "LSREMOTE=$(git ls-remote origin refs/heads/exo | awk '{print $1}')"
echo "EXPECT_NEW=0e48400902ca24066a3734a2876c165d091dbf56"
echo "EXPECT_OLD=ffa651fbcdaa98fec6abb36f869513a3a2e6fb33"
echo "=== LOG ffa651f..0e48400 ==="
git log --oneline ffa651fbcdaa98fec6abb36f869513a3a2e6fb33..0e48400902ca24066a3734a2876c165d091dbf56
echo "=== DIFF STAT ==="
git diff --stat ffa651fbcdaa98fec6abb36f869513a3a2e6fb33..0e48400902ca24066a3734a2876c165d091dbf56
echo "=== DIFF NAME-STATUS ==="
git diff --name-status ffa651fbcdaa98fec6abb36f869513a3a2e6fb33..0e48400902ca24066a3734a2876c165d091dbf56
echo "=== PER COMMIT ==="
for c in $(git rev-list --reverse ffa651fbcdaa98fec6abb36f869513a3a2e6fb33..0e48400902ca24066a3734a2876c165d091dbf56); do echo "--- $c $(git log -1 --oneline $c)"; git diff-tree --no-commit-id --name-status -r -m $c 2>/dev/null | head -n 100; git show --stat --oneline $c | head -n 60; done
echo "=== DEMO99 KEY FILES DIFF ==="
git diff --stat ffa651fbcdaa98fec6abb36f869513a3a2e6fb33..0e48400902ca24066a3734a2876c165d091dbf56 -- builds/demo99/
echo "demo99_diff_lines=$(git diff ffa651fbcdaa98fec6abb36f869513a3a2e6fb33..0e48400902ca24066a3734a2876c165d091dbf56 -- builds/demo99/ | wc -l)"
for f in builds/demo99/world.js builds/demo99/game3.js builds/demo99/test3.mjs builds/demo99/index.html builds/demo99/build3.py; do
  a=$(git rev-parse ffa651fbcdaa98fec6abb36f869513a3a2e6fb33:$f 2>/dev/null); b=$(git rev-parse 0e48400902ca24066a3734a2876c165d091dbf56:$f 2>/dev/null); echo "$f old_blob=$a new_blob=$b same=$([ "$a" = "$b" ] && echo YES || echo NO)"
done
echo "=== WORKTREE DEMO99 SHA BEFORE FF ==="
sha256sum builds/demo99/index.html builds/demo99/world.js builds/demo99/game3.js builds/demo99/test3.mjs
grep -o "NF_SHIP_EE:[0-9]*" builds/demo99/index.html | sort | uniq -c
ls -ld builds/demo100 2>&1 || echo "demo100 ABSENT"
echo "REBASE_NEEDED total:"; grep -c "REBASE-NEEDED" *.md 2>/dev/null | awk -F: '{s+=$2} END{print s}'; grep -c "REBASE-NEEDED" *.md 2>/dev/null
# Decision: only ff if demo99 diff empty
if [ "$(git diff ffa651fbcdaa98fec6abb36f869513a3a2e6fb33..0e48400902ca24066a3734a2876c165d091dbf56 -- builds/demo99/ | wc -l)" = "0" ]; then
  echo "VERDICT_DEMO99_UNCHANGED=YES"
  git merge --ff-only origin/exo; echo "ff_exit=$?"
else
  echo "VERDICT_DEMO99_UNCHANGED=NO"
  echo "ff_exit=SKIPPED"
fi
echo "=== AFTER ==="
echo "HEAD_AFTER=$(git rev-parse HEAD)"
echo "ORIGIN_EXO_AFTER=$(git rev-parse origin/exo)"
echo "LSREMOTE_AFTER=$(git ls-remote origin refs/heads/exo | awk '{print $1}')"
echo "DIRTY_AFTER=$(git status --porcelain --untracked-files=no | wc -l)"
git status --porcelain --untracked-files=no
ls -ld builds/demo100 2>&1 || echo "demo100 ABSENT"
echo "REBASE_NEEDED_AFTER:"; grep -c "REBASE-NEEDED" *.md 2>/dev/null | awk -F: '{s+=$2} END{print s}'
sha256sum builds/demo99/index.html
grep -o "NF_SHIP_EE:[0-9]*" builds/demo99/index.html | sort | uniq -c
python3 -c "import time; print('EE_NOW', int((time.time()-1795327200)//420)+1)"
git log --oneline -6
wc -l builds/demo99/world.js builds/demo99/game3.js builds/demo99/test3.mjs
