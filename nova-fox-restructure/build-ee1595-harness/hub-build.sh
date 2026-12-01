#!/bin/bash
set -e
echo "=== PRODUCER HARNESS BUILD EE1595 START ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo
# re-verify head before proceeding
HEAD=$(git rev-parse HEAD)
echo "head=$HEAD"
if [ "$HEAD" != "3f396ea1862615beb0f24f82f411e009e8d45131" ]; then echo "STOP_HEAD_MOVED"; exit 2; fi
if [ -e builds/demo123 ]; then echo "STOP_DEMO123_EXISTS_IN_NF_REPO"; exit 3; fi
# fresh worktree on new branch
BR="ee1595-harness-d1-fix"
if git show-ref --verify --quiet refs/heads/$BR; then echo "STOP_BRANCH_EXISTS"; exit 4; fi
git worktree add -b $BR ~/nf-harness-ee1595 3f396ea1862615beb0f24f82f411e009e8d45131
cd ~/nf-harness-ee1595
cp -a builds/demo120 builds/demo123
echo "copied demo120 -> demo123"
ls builds/demo123/cdp_test3.mjs
# edit ONLY that one check via python exact replace
python3 - <<'PY'
import pathlib
p = pathlib.Path("builds/demo123/cdp_test3.mjs")
t = p.read_text()
old = """  check("clean UI: quest, score and sync lines are optional, off by default",
    await evalJs("getComputedStyle(document.getElementById('questline')).display") === "none" &&
    await evalJs("getComputedStyle(document.getElementById('scoreline')).display") === "none" &&
    await evalJs("getComputedStyle(document.getElementById('syncline')).display") === "none");"""
new = """  check("clean UI: quest and score lines render by default, sync line is optional, off by default",
    await evalJs("getComputedStyle(document.getElementById('questline')).display") !== "none" &&
    await evalJs("getComputedStyle(document.getElementById('scoreline')).display") !== "none" &&
    await evalJs("getComputedStyle(document.getElementById('syncline')).display") === "none");"""
assert t.count(old) == 1, f"old count {t.count(old)}"
t = t.replace(old, new)
assert "clean UI: quest, score and sync lines are optional, off by default" not in t
assert t.count("clean UI: quest and score lines render by default, sync line is optional, off by default") == 1
p.write_text(t)
print("EDIT_OK")
PY
echo "--- diff stat vs demo120 ---"
diff -u ~/nf-repo/builds/demo120/cdp_test3.mjs builds/demo123/cdp_test3.mjs || true
echo "--- node check ---"
node --check builds/demo123/cdp_test3.mjs && echo "NODE_CHECK_OK"
echo "--- diff -rq demo120 vs demo123 ---"
diff -rq ~/nf-repo/builds/demo120 builds/demo123 || true
echo "--- byte-identical game files check ---"
for f in game3.js page3.html world.js economy.js test3.mjs index.html _built_module3.mjs; do
  if cmp -s ~/nf-repo/builds/demo120/$f builds/demo123/$f; then echo "$f IDENTICAL"; else echo "$f DIFFERS"; fi
done
echo "--- stamp in demo123 ---"
grep -o "NF_SHIP_EE:[0-9]*" builds/demo123/index.html | sort | uniq -c
echo "--- unit ---"
cd builds/demo123
node test3.mjs > /tmp/unit-ee1595.log 2>&1; echo "unit_exit=$?"
tail -5 /tmp/unit-ee1595.log
grep -E "passed|failed" /tmp/unit-ee1595.log | tail -5
cd ~/nf-harness-ee1595
echo "--- git status ---"
git status --porcelain | head -20
echo "=== BUILD DONE (pre-commit) ==="
