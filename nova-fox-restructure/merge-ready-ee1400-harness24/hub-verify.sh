#!/bin/bash
set +e
echo "=== META ==="
date -u; date +%s; hostname; whoami
python3 -c "import time; now=int(time.time()); print('EE', (now-1795327200)//420+1)"
echo "=== STEP1 nf-repo ==="
cd ~/nf-repo || { echo "NO_NF_REPO"; exit 0; }
git fetch origin 2>&1
echo "HEAD=$(git rev-parse HEAD)"
echo "ORIGIN_EXO=$(git rev-parse origin/exo 2>&1)"
echo "LSREMOTE:"; git ls-remote origin exo 2>&1
echo "DIRTY_TRACKED_COUNT=$(git status --porcelain | grep -v '^??' | wc -l)"
echo "STATUS_PORCELAIN:"; git status --porcelain | head -n 50
for c in 92682420128ac7fb9410793a499fb5cd679754cf 9b41c256db8159f1dd8ba7be5f439fcadcf98a4c; do
  if git merge-base --is-ancestor $c HEAD; then echo "ANCESTOR $c YES"; else echo "ANCESTOR $c NO_or_equal_check"; fi
  if [ "$(git rev-parse HEAD)" = "$c" ]; then echo "EQUAL_HEAD $c YES"; fi
done
echo "BRANCH=$(git branch --show-current)"
git log --oneline -5 2>&1
echo "=== STEP2 REBASE-NEEDED grep ==="
echo "nf-repo top-level md:"; grep -l "REBASE-NEEDED" ~/nf-repo/*.md 2>/dev/null; grep -c "REBASE-NEEDED" ~/nf-repo/*.md 2>/dev/null; echo "hits_nfrepo_md=$(grep -h "REBASE-NEEDED" ~/nf-repo/*.md 2>/dev/null | wc -l)"
echo "hub home md:"; grep -c "REBASE-NEEDED" ~/*.md 2>/dev/null; echo "hits_home_md=$(grep -h "REBASE-NEEDED" ~/*.md 2>/dev/null | wc -l)"
echo "=== STEP3 Workshop ==="
git cat-file -t 00a1f638b432c11b46246c5381a076700976d544 2>&1
git show --stat --oneline 00a1f638b432c11b46246c5381a076700976d544 2>&1 | head -n 100
echo "--- diff name-status vs a253445 ---"
git diff --name-status a2534458aba858d91873594c7a94fb23b1ae6de2 00a1f638b432c11b46246c5381a076700976d544 2>&1
echo "--- diff name-only ---"
git diff --name-only a2534458aba858d91873594c7a94fb23b1ae6de2 00a1f638b432c11b46246c5381a076700976d544 2>&1
echo "CDP_IN_WORKSHOP_DIFF_COUNT=$(git diff --name-only a2534458aba858d91873594c7a94fb23b1ae6de2 00a1f638b432c11b46246c5381a076700976d544 2>&1 | grep -c cdp_test3)"
echo "ls nf-workshop:"; ls -d ~/nf-workshop 2>&1; git -C ~/nf-workshop rev-parse HEAD 2>&1; git -C ~/nf-workshop branch --show-current 2>&1
echo "=== STEP4 delta footprint ==="
ls -d builds/demo77 builds/demo78 builds/demo79 2>&1
echo "--- diff -rq demo77 demo79 ---"; diff -rq builds/demo77 builds/demo79 2>&1
echo "--- diff -rq demo78 demo79 ---"; diff -rq builds/demo78 builds/demo79 2>&1
echo "--- diff -rq demo77 demo78 ---"; diff -rq builds/demo77 builds/demo78 2>&1
echo "--- numstat cdp 77 vs 79 ---"
diff builds/demo77/cdp_test3.mjs builds/demo79/cdp_test3.mjs > /tmp/cdp-diff.txt 2>&1; echo "diff_exit=$?"
wc -l /tmp/cdp-diff.txt builds/demo77/cdp_test3.mjs builds/demo79/cdp_test3.mjs
echo "added_lines=$(grep -c '^>' /tmp/cdp-diff.txt) removed_lines=$(grep -c '^<' /tmp/cdp-diff.txt)"
sha256sum builds/demo77/cdp_test3.mjs builds/demo78/cdp_test3.mjs builds/demo79/cdp_test3.mjs
echo "=== STEP5 stack check scratch ==="
BEFORE=$(sha256sum builds/demo79/cdp_test3.mjs | awk '{print $1}'); echo "CDP79_SHA_BEFORE=$BEFORE"
SCRATCH=$(mktemp -d /tmp/nf-stack-XXXXXX); echo "SCRATCH=$SCRATCH"
# Clone scratch from local repo (no checkout of builds? do full clone local)
git clone --no-hardlinks ~/nf-repo "$SCRATCH/repo" 2>&1 | tail -5
cd "$SCRATCH/repo" || exit 0
git checkout 9b41c256db8159f1dd8ba7be5f439fcadcf98a4c 2>&1 | tail -5
echo "SCRATCH_HEAD=$(git rev-parse HEAD)"
sha256sum builds/demo79/cdp_test3.mjs 2>&1
echo "--- cherry-pick workshop (no commit) attempt ---"
# Try cherry-pick -n; if fails due to tree layout, fallback to diff apply
git cherry-pick -n 00a1f638b432c11b46246c5381a076700976d544 2>&1; echo "CHERRYPICK_EXIT=$?"
git status --porcelain 2>&1 | head -n 100
echo "--- after cherry-pick cdp check ---"
# cdp file in the relevant demo tree(s): check any cdp_test3 changed in status
git status --porcelain 2>&1 | grep -i cdp; echo "cdp_in_status_count=$(git status --porcelain | grep -ci cdp)"
sha256sum builds/demo79/cdp_test3.mjs builds/demo78/cdp_test3.mjs 2>&1
AFTER79=$(sha256sum builds/demo79/cdp_test3.mjs | awk '{print $1}'); echo "CDP79_SHA_AFTER_CHERRYPICK=$AFTER79"
echo "MATCH79=$([ "$BEFORE" = "$AFTER79" ] && echo YES || echo NO)"
# Also if cherry-pick applied to a different demo dir, check all cdp files unchanged vs HEAD versions
for f in $(git ls-files | grep cdp_test3); do echo "file $f head=$(git show HEAD:$f | sha256sum) work=$(sha256sum $f)"; done
cd ~/nf-repo
rm -rf "$SCRATCH"; echo "SCRATCH_REMOVED=$SCRATCH exists=$(test -d $SCRATCH && echo yes || echo no)"
echo "=== DONE ==="
