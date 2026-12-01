#!/bin/bash
set -u
cd /home/wbic16/nf-repo || exit 99
echo "=== EXISTING demo22 (untracked) ==="
ls -la builds/demo22 2>&1 | head -n 30
stat -c '%y %n' builds/demo22 2>&1 | head -n 3
find builds/demo22 -newer builds/demo20/index.html -type f 2>/dev/null | head
echo "--- demo22 index sha (if any) ---"
sha256sum builds/demo22/index.html 2>&1
grep -o 'NF_SHIP_EE:[0-9]*' builds/demo22/index.html 2>&1 | head -n 3
grep -n 'ideaCoord' builds/demo22/game3.js 2>&1 | head
ls builds/demo22/ideas.js 2>&1
diff -q builds/demo22/index.html builds/demo20/index.html 2>&1
diff -q builds/demo22/game3.js builds/demo20/game3.js 2>&1

echo ""
echo "=== PURE IDEA DIFFS vs 59fd028 base (demo21 lineage base) ==="
mkdir -p /tmp/d22base
for f in game3.js page3.html test3.mjs cdp_test3.mjs build3.py; do
  git show "59fd028:builds/demo20/$f" > "/tmp/d22base/$f" 2>/dev/null || echo "MISSING in 59fd028: $f"
done
for f in game3.js page3.html test3.mjs build3.py; do
  diff -u "/tmp/d22base/$f" "builds/demo21/$f" > "/tmp/d22-pure-$f.diff" 2>&1
  echo "$f pure-diff: lines=$(wc -l < /tmp/d22-pure-$f.diff) added=$(grep -c '^+[^+]' /tmp/d22-pure-$f.diff) removed=$(grep -c '^-[^-]' /tmp/d22-pure-$f.diff)"
done
echo "--- cdp: committed demo21 (round-A) vs base ---"
git show "HEAD:builds/demo21/cdp_test3.mjs" > /tmp/d22base/cdp21-committed.mjs
diff -u /tmp/d22base/cdp_test3.mjs /tmp/d22base/cdp21-committed.mjs > /tmp/d22-pure-cdpA.diff 2>&1
echo "cdpA: lines=$(wc -l < /tmp/d22-pure-cdpA.diff) added=$(grep -c '^+[^+]' /tmp/d22-pure-cdpA.diff) removed=$(grep -c '^-[^-]' /tmp/d22-pure-cdpA.diff)"
echo "--- cdp: round-B uncommitted (HEAD vs worktree demo21) ---"
git diff HEAD -- builds/demo21/cdp_test3.mjs > /tmp/d22-roundB.diff
echo "roundB: lines=$(wc -l < /tmp/d22-roundB.diff)"
cat /tmp/d22-roundB.diff

echo ""
echo "=== demo20 EE974 cdp harness head (port/chrome/url/policy) ==="
sed -n '1,80p' builds/demo20/cdp_test3.mjs
echo "--- demo20 cdp: viewport context ---"
sed -n '200,225p' builds/demo20/cdp_test3.mjs
echo "=== DONE ==="
