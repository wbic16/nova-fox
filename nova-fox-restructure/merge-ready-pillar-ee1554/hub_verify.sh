#!/bin/bash
set +e
cd ~/nf-repo || { echo "NO_REPO"; exit 1; }
OUT=/tmp/pillar_verify_out.txt
exec > "$OUT" 2>&1
echo "=== TIMESTAMP ==="
date -u; date; NOW=$(date +%s); echo "unix=$NOW"; echo "EE_NOW=$(( (NOW - 1795327200) / 420 + 1 ))"
echo "=== FETCH ==="
git fetch origin exo 2>&1
echo "fetch_exit=$?"
echo "=== BRANCH/HEAD ==="
git branch --show-current
git rev-parse HEAD
git rev-parse origin/exo
echo "=== LS-REMOTE ==="
git ls-remote origin refs/heads/exo 2>&1
echo "=== LOG -10 HEAD ==="
git log --oneline -10 HEAD
echo "=== LOG -10 origin/exo ==="
git log --oneline -10 origin/exo
echo "=== DIRTY TRACKED COUNT ==="
git status --porcelain | grep -v '^??' | wc -l
git status --porcelain | head -30
echo "=== REBASE-NEEDED GREP top-level *.md ==="
grep -c "REBASE-NEEDED" ./*.md 2>/dev/null
echo "--- total ---"
grep -h "REBASE-NEEDED" ./*.md 2>/dev/null | wc -l
grep -rn "REBASE-NEEDED" ./*.md 2>/dev/null | head -20
echo "=== DEMO103 VERIFY ==="
ls -l builds/demo103/index.html builds/demo103/cdp_test3.mjs 2>&1
sha256sum builds/demo103/index.html builds/demo103/cdp_test3.mjs 2>&1
stat -c '%s %n' builds/demo103/index.html 2>&1
grep -c "NF_SHIP_EE:1532" builds/demo103/index.html 2>&1
grep -o "NF_SHIP_EE:[0-9]*" builds/demo103/index.html 2>&1 | head -5
echo "=== DEMO103 WT DIFF vs HEAD ==="
git diff --stat HEAD -- builds/demo103/ | tail -5
echo "diff_lines=$(git diff HEAD -- builds/demo103/ | wc -l)"
git status --porcelain -- builds/demo103/ | head -20
echo "=== COMMITS EXIST ==="
for c in 0cc9027b9e1162e278384f63aa605745214ad86e 0e48400902ca24066a3734a2876c165d091dbf56 615cbf1b1b7c3a53a1b8b448841a82e0a9c01d37 f3aaf6dd530ab4ba20d0cbd69ab45a40de526813 2bb1abd5dc7d884f5f117f6d5cc306b073bcd68b 17256c9be6a85ff90c3555e73a642e07ef8d30ac; do
  echo "--- $c ---"
  git cat-file -t $c 2>&1
  git log --oneline -1 $c 2>&1
  git log -1 --format='parent=%P' $c 2>&1
done
echo "=== HEAD vs 2bb1abd ==="
git rev-parse 2bb1abd5dc7d884f5f117f6d5cc306b073bcd68b 2>&1
echo "is_2bb1abd_eq_HEAD:"; [ "$(git rev-parse HEAD)" = "$(git rev-parse 2bb1abd5dc7d884f5f117f6d5cc306b073bcd68b 2>/dev/null)" ] && echo YES || echo NO
echo "commits HEAD not in 2bb1abd:"; git log --oneline 2bb1abd5dc7d884f5f117f6d5cc306b073bcd68b..HEAD 2>&1 | head -20
echo "commits 2bb1abd not in HEAD:"; git log --oneline HEAD..2bb1abd5dc7d884f5f117f6d5cc306b073bcd68b 2>&1 | head -20
echo "=== PER-COMMIT FILES OUTSIDE TREE ==="
for spec in "0cc9027b9e1162e278384f63aa605745214ad86e:demo100" "615cbf1b1b7c3a53a1b8b448841a82e0a9c01d37:demo101" "f3aaf6dd530ab4ba20d0cbd69ab45a40de526813:demo102" "2bb1abd5dc7d884f5f117f6d5cc306b073bcd68b:demo103" "17256c9be6a85ff90c3555e73a642e07ef8d30ac:demo104"; do
  c="${spec%%:*}"; t="${spec##*:}"
  echo "--- $c tree=$t ---"
  total=$(git diff-tree --no-commit-id --name-only -r $c 2>/dev/null | wc -l)
  outside=$(git diff-tree --no-commit-id --name-only -r $c 2>/dev/null | grep -v "^builds/$t/" | wc -l)
  echo "total_files=$total outside_tree=$outside"
  git diff-tree --no-commit-id --name-only -r $c 2>/dev/null | grep -v "^builds/$t/" | head -10
done
echo "=== DEMO100 vs PARENT 0e48400 ==="
git diff --shortstat 0e48400902ca24066a3734a2876c165d091dbf56 0cc9027b9e1162e278384f63aa605745214ad86e 2>&1
echo "--- numstat hand-edited ---"
git diff --numstat 0e48400902ca24066a3734a2876c165d091dbf56 0cc9027b9e1162e278384f63aa605745214ad86e 2>&1 | grep -E "world\.js|game3\.js|test3\.mjs" 
echo "--- numstat totals ---"
git diff --numstat 0e48400902ca24066a3734a2876c165d091dbf56 0cc9027b9e1162e278384f63aa605745214ad86e 2>&1 | awk '{a+=$1; d+=$2; n++} END {print "files="n" insertions="a" deletions="d}'
echo "--- pillar checks in demo100 test3 ---"
grep -c "pillar:" builds/demo100/test3.mjs 2>&1
grep -c "pillar:" builds/demo103/test3.mjs 2>&1
ls builds/ 2>&1 | tail -20
echo "=== GAME BYTES demo100->demo103 (excluding cdp_test3) ==="
for f in index.html world.js game3.js test3.mjs; do
  for d in demo100 demo101 demo102 demo103; do
    if [ -f "builds/$d/$f" ]; then sha256sum "builds/$d/$f"; fi
  done
  echo "---"
done
echo "=== BRANCH ee1551-audio-cues ==="
git ls-remote origin "refs/heads/ee1551-audio-cues" 2>&1
git branch -a 2>&1 | grep -i audio
git fetch origin ee1551-audio-cues 2>&1 | head -5
git rev-parse origin/ee1551-audio-cues 2>&1
echo "audio ahead of HEAD:"; git log --oneline HEAD..origin/ee1551-audio-cues 2>&1 | head -10
echo "HEAD ahead of audio:"; git log --oneline origin/ee1551-audio-cues..HEAD 2>&1 | head -10
echo "demo104 on HEAD?"; git ls-tree --name-only HEAD builds/ 2>&1 | grep demo104; echo "grep_exit=$?"
echo "demo104 on audio branch?"; git ls-tree --name-only origin/ee1551-audio-cues builds/ 2>&1 | grep demo104; echo "grep_exit=$?"
echo "17256c9 parent:"; git log -1 --format='%H parent=%P' 17256c9be6a85ff90c3555e73a642e07ef8d30ac 2>&1
echo "=== NEW HEAD COMMITS TOUCH CHECK (if any beyond 2bb1abd) ==="
git log --name-only --oneline 2bb1abd5dc7d884f5f117f6d5cc306b073bcd68b..HEAD 2>&1 | head -60
echo "=== END ==="
NOW2=$(date +%s); echo "unix_end=$NOW2 EE_END=$(( (NOW2 - 1795327200) / 420 + 1 ))"
