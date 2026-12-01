#!/bin/bash
set +e
cd ~/nf-repo || exit 9
echo "=== top-level MR-ENTRY.md ==="
cat MR-ENTRY.md 2>&1 | head -120
echo "=== top-level BUILD-QUEUE.md (head) ==="
head -120 BUILD-QUEUE.md 2>&1
echo "=== worktree MR-ENTRY.md heads ==="
for d in ~/nf-hallname ~/nf-portal52 ~/nf-accel; do echo "--- $d/MR-ENTRY.md ---"; head -60 "$d/MR-ENTRY.md" 2>&1; echo "--- $d/BUILD-QUEUE.md head ---"; head -30 "$d/BUILD-QUEUE.md" 2>&1; done
diff_tree() {
  C="$1"; A="$2"; B="$3"; LABEL="$4"
  echo "=== $LABEL : files in $B differing from $A at commit $C ==="
  git ls-tree -r --name-only "$C" "builds/$B" | sed "s|^builds/$B/||" > /tmp/cf-b.txt
  git ls-tree -r --name-only "$C" "builds/$A" | sed "s|^builds/$A/||" > /tmp/cf-a.txt
  > /tmp/cf-diff.txt
  while IFS= read -r f; do
    hb=$(git rev-parse -q --verify "$C:builds/$B/$f" 2>/dev/null)
    ha=$(git rev-parse -q --verify "$C:builds/$A/$f" 2>/dev/null)
    if [ "$hb" != "$ha" ]; then echo "$f" >> /tmp/cf-diff.txt; fi
  done < /tmp/cf-b.txt
  cat /tmp/cf-diff.txt; echo "count:"; wc -l < /tmp/cf-diff.txt
  echo "files only in $A:"; comm -23 <(sort /tmp/cf-a.txt) <(sort /tmp/cf-b.txt)
}
diff_tree e198dd71cf2f4be68a9b522068e8dfff53575f52 demo82 demo83 "F-GAME-50 e198dd7 demo83-vs-demo82"
diff_tree 7825b2c6468176ed674fc941e2f00967b0f98941 demo82 demo83 "F-GAME-52 tip 7825b2c demo83-vs-demo82"
diff_tree e1bd2d5ffd386e9807f57060685879be89829fbb demo83 demo84 "F-GAME-51 tip e1bd2d5 demo84-vs-demo83"
echo "=== portal-routing-f52 remote status ==="
git ls-remote origin portal-routing-f52; echo "lsremote_exit=$? (empty means branch NOT pushed)"
git ls-remote origin purge-barrow-name accel-motion
