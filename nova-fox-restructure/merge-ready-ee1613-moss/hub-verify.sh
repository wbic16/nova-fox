#!/bin/bash
set +e
MOSS=58215d2bea0c8df92a6dcf014c529081948ba3db
BASE=e0d4a6702e30dc715cc02b3fa868ee9129982868
echo "===TIME EE START==="
date -Is; echo "unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
echo "===NF-REPO FETCH/HEAD==="
cd ~/nf-repo || exit 9
git remote -v; echo "remote_exit=$?"
git fetch origin exo; echo "fetch_exit=$?"
echo "branch=$(git rev-parse --abbrev-ref HEAD)"
echo "head=$(git rev-parse HEAD)"
echo "origin_exo=$(git rev-parse origin/exo)"
echo "lsremote_exo:"; git ls-remote origin exo; echo "lsremote_exit=$?"
echo "expected_base=$BASE"
git log --oneline -5; echo "log_exit=$?"
echo "tracked_dirty_nfrepo=$(git status --porcelain --untracked-files=no | wc -l)"
echo "status_porcelain_nfrepo:"; git status --porcelain | head -40
echo "===REBASE-NEEDED top-level *.md in ~/nf-repo==="
ls *.md 2>&1 | head -20
grep -l "REBASE-NEEDED" *.md 2>/dev/null; echo "grep_files_exit=$?"
echo "rebase_total=$(grep -h 'REBASE-NEEDED' *.md 2>/dev/null | wc -l)"
grep -h "REBASE-NEEDED" *.md 2>/dev/null | head -20
echo "===PRODUCER WORKTREE ~/nf-moss-ee1608==="
cd ~/nf-moss-ee1608 || exit 9
git fetch origin exo; echo "producer_fetch_exo_exit=$?"
git fetch origin ee1608-moss; echo "producer_fetch_branch_exit=$?"
echo "producer_branch=$(git rev-parse --abbrev-ref HEAD)"
echo "producer_head=$(git rev-parse HEAD)"
echo "expected_producer_head=$MOSS"
echo "producer_origin_exo=$(git rev-parse origin/exo 2>&1)"
echo "lsremote_moss:"; git ls-remote origin ee1608-moss; echo "lsremote_moss_exit=$?"
echo "lsremote_exo_from_producer:"; git ls-remote origin exo; echo "lsremote_exo_exit=$?"
echo "producer_tracked_dirty=$(git status --porcelain --untracked-files=no | wc -l)"
echo "status_porcelain_producer:"; git status --porcelain | head -40
echo "===DEMO127 VERIFY (producer worktree)==="
ls -d builds/demo127 2>&1
echo "index_sha=$(sha256sum builds/demo127/index.html | cut -d' ' -f1)"
echo "index_size=$(stat -c %s builds/demo127/index.html)"
echo "expected_index_sha=69ffeeb7e6e27aec1cc11a5f554853d1eaa355f29a7eb83e56bf55dcd9aa57cc"
echo "expected_index_size=6488951"
echo "stamp_count_1603=$(grep -o 'NF_SHIP_EE:1603' builds/demo127/index.html | wc -l)"
echo "stamp_all:"; grep -o "NF_SHIP_EE:[0-9]*" builds/demo127/index.html | head -5
echo "stamp_total_valued=$(grep -o 'NF_SHIP_EE:[0-9][0-9]*' builds/demo127/index.html | wc -l)"
echo "demo127_status:"; git status --porcelain -- builds/demo127/
echo "===STACK DETERMINATION==="
cd ~/nf-repo || exit 9
echo "moss_commit_type:"; git cat-file -t $MOSS 2>&1; echo "cat_moss_exit=$?"
echo "merge_base=$(git merge-base $MOSS HEAD 2>&1)"
echo "merge_base_exit=$?"
echo "intervening_count_moss_to_head=$(git rev-list --count $MOSS..HEAD 2>&1)"
echo "intervening_moss_to_head:"; git log $MOSS..HEAD --oneline 2>&1 | head -20
echo "commits_head_to_moss_count=$(git rev-list --count HEAD..$MOSS 2>&1)"
echo "commits_head_to_moss:"; git log HEAD..$MOSS --oneline 2>&1 | head -20
echo "moss_parent:"; git log -1 --pretty=%P $MOSS 2>&1
echo "moss_log:"; git log -1 --oneline $MOSS 2>&1
git merge-base --is-ancestor $BASE $MOSS; echo "base_is_ancestor_of_moss_exit=$? (0=yes)"
git merge-base --is-ancestor $BASE HEAD; echo "base_is_ancestor_of_head_exit=$? (0=yes)"
echo "head_equals_base:"; if [ "$(git rev-parse HEAD)" = "$BASE" ]; then echo YES; else echo NO; fi
echo "===OTHER MR BRANCHES LS-REMOTE (queue behind MOSS)==="
git ls-remote origin ee1609-exosand-presence ee1611-fgame45-account ee1611-hum-bound ee1608-moss; echo "lsremote_others_exit=$?"
echo "===DELTA FOOTPRINT demo127 vs demo126 (producer worktree)==="
cd ~/nf-moss-ee1608 || exit 9
ls -d builds/demo126 builds/demo127 2>&1
echo "--- diff -rq ---"
diff -rq builds/demo126 builds/demo127 2>&1 | head -100; echo "diff_rq_exit=${PIPESTATUS[0]}"
echo "diff_rq_count=$(diff -rq builds/demo126 builds/demo127 2>&1 | wc -l)"
echo "diff_rq_only126=$(diff -rq builds/demo126 builds/demo127 2>&1 | grep -c '^Only in builds/demo126')"
echo "diff_rq_only127=$(diff -rq builds/demo126 builds/demo127 2>&1 | grep -c '^Only in builds/demo127')"
echo "diff_rq_differ=$(diff -rq builds/demo126 builds/demo127 2>&1 | grep -c 'differ$')"
echo "--- per-file sizes and diff lines ---"
for f in world.js game3.js test3.mjs build3.py index.html _built_module3.mjs; do
  if [ -f builds/demo126/$f ] && [ -f builds/demo127/$f ]; then
    s126=$(stat -c %s builds/demo126/$f); s127=$(stat -c %s builds/demo127/$f)
    if cmp -s builds/demo126/$f builds/demo127/$f; then ident=YES; dl=0; else ident=NO; dl=$(diff builds/demo126/$f builds/demo127/$f 2>/dev/null | wc -l); fi
    echo "file $f size126=$s126 size127=$s127 identical=$ident diff_lines=$dl"
    echo "file $f sha126=$(sha256sum builds/demo126/$f | cut -d' ' -f1) sha127=$(sha256sum builds/demo127/$f | cut -d' ' -f1)"
  else
    echo "file $f MISSING126=$([ -f builds/demo126/$f ] && echo no || echo yes) MISSING127=$([ -f builds/demo127/$f ] && echo no || echo yes)"
  fi
done
echo "--- git show --stat MOSS tail ---"
git show --stat $MOSS | tail -30; echo "show_exit=$?"
echo "git_show_nameonly_count=$(git show --pretty=format: --name-only $MOSS | grep -v '^$' | wc -l)"
echo "===TIME EE END==="
date -Is; echo "unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
echo "===DONE==="
