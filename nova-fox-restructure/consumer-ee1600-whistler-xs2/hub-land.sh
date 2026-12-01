#!/bin/bash
set +e
echo "=== CONSUMER EE1600 LAND START (demo126 = demo124 + WHISTLER + XS-2) ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
git fetch origin 2>&1 | tail -1
HEAD=$(git rev-parse origin/exo); echo "exo_head=$HEAD"
[ "$HEAD" = "6e2711819975ee156f268f74ce577e1043761aa2" ] || { echo "HEAD_MOVED_ABORT"; exit 1; }
FOUND=0
for wt in $(git worktree list --porcelain | awk '/^worktree /{print $2}'); do [ -d "$wt/builds/demo126" ] && { echo "demo126 EXISTS in $wt"; FOUND=1; }; done
[ -d ~/nf-repo/builds/demo126 ] && { echo "demo126 EXISTS in nf-repo/builds"; FOUND=1; }
[ "$FOUND" = "0" ] && echo "demo126 FREE everywhere" || { echo "DEMO126_TAKEN_ABORT"; exit 1; }
WT=~/nf-consumer-ee1600
if [ -d "$WT" ]; then git worktree remove --force "$WT" 2>&1; git branch -D consumer-ee1600 2>&1; fi
git worktree add -b consumer-ee1600 "$WT" origin/exo 2>&1; echo "wt_exit=$?"
cd "$WT" || exit 1
echo "wt_head=$(git rev-parse HEAD) status_count=$(git status --porcelain | wc -l)"
cp -a builds/demo124 builds/demo126; echo "cp_exit=$?"
echo "demo126_files=$(find builds/demo126 -type f | wc -l)"

WHBASE=e80a801fff42f893792ab9974c368d66479e51d4
WHPROD=2a6f19172965bbfacf941ce6ec51af8713ab25c2
XS2BASE=d5d22ce2e6e32fe626054283107d2d9cb40f716b
XS2PROD=284c78051b6a4da3ebe055f21ae558ab3486a086
mkdir -p /tmp/c1600-whbase /tmp/c1600-whprod /tmp/c1600-xs2base /tmp/c1600-xs2prod
for f in world.js game3.js test3.mjs; do
  git show $WHBASE:builds/demo116/$f > /tmp/c1600-whbase/$f 2>/dev/null; echo "whbase $f bytes=$(wc -c < /tmp/c1600-whbase/$f)"
  git show $WHPROD:builds/demo119/$f > /tmp/c1600-whprod/$f 2>/dev/null; echo "whprod $f bytes=$(wc -c < /tmp/c1600-whprod/$f)"
done
for f in world.js economy.js game3.js test3.mjs; do
  git show $XS2BASE:builds/demo117/$f > /tmp/c1600-xs2base/$f 2>/dev/null; echo "xs2base $f bytes=$(wc -c < /tmp/c1600-xs2base/$f)"
  git show $XS2PROD:builds/demo118/$f > /tmp/c1600-xs2prod/$f 2>/dev/null; echo "xs2prod $f bytes=$(wc -c < /tmp/c1600-xs2prod/$f)"
done

merge_one() {
  local f="$1" base="$2" other="$3" label="$4"
  cp "builds/demo126/$f" /tmp/c1600-cur
  git merge-file -p --marker-size=7 /tmp/c1600-cur "$base" "$other" > "/tmp/c1600-merged-$label-$f" 2>/tmp/c1600-merge.err
  local rc=$?
  local markers=$(grep -c '^<<<<<<<' "/tmp/c1600-merged-$label-$f")
  echo "MERGE[$label] $f rc=$rc conflict_markers=$markers err=$(cat /tmp/c1600-merge.err)"
  if [ "$rc" = "0" ] && [ "$markers" = "0" ]; then cp "/tmp/c1600-merged-$label-$f" "builds/demo126/$f"; echo "MERGE[$label] $f APPLIED_CLEAN"; return 0; fi
  echo "MERGE[$label] $f CONFLICTED — merged output saved at /tmp/c1600-merged-$label-$f, current file NOT overwritten"
  return 2
}

FAIL=""
echo "--- STEP 1: WHISTLER delta (base=demo116@e80a801, other=demo119@2a6f191) ---"
for f in world.js game3.js test3.mjs; do
  merge_one "$f" /tmp/c1600-whbase/$f /tmp/c1600-whprod/$f WH || FAIL="$FAIL WH:$f"
done
echo "WH_STEP_FAIL='$FAIL'"
echo "--- STEP 2: XS-2 delta (base=demo117@d5d22ce, other=demo118@284c780) onto post-Whistler tree ---"
for f in world.js economy.js game3.js test3.mjs; do
  merge_one "$f" /tmp/c1600-xs2base/$f /tmp/c1600-xs2prod/$f XS2 || FAIL="$FAIL XS2:$f"
done
echo "TOTAL_FAIL='$FAIL'"
if [ -n "$FAIL" ]; then echo "LANDING_RESULT=CONFLICTS_PRESENT"; else echo "LANDING_RESULT=ALL_CLEAN"; fi
echo "--- pin / marker spot counts ---"
grep -c "WHISTLER\|Whistler\|whistler" builds/demo126/test3.mjs | head -1
grep -c "XS-2\|MELT\|SAND SKILL\|sandskill\|sandSkill" builds/demo126/test3.mjs | head -1
echo "--- node --check (current tree state) ---"
for f in game3.js world.js economy.js test3.mjs; do node --check builds/demo126/$f 2>&1 && echo "check $f OK"; done
echo "status_count=$(git status --porcelain | wc -l)"
echo "=== LAND DONE (no build, no commit yet) ==="
