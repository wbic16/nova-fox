#!/bin/bash
set +e
echo "=== PRODUCER FIX EE1357 VERIFY START ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
echo "--- emit tail lines 520-560 ---"
sed -n '520,560p' ~/nf-partnames/builds/demo73/build3.py
echo "--- create throwaway verify worktree from producer commit ---"
if [ -d ~/nf-partnames-verify ]; then git -C ~/nf-repo worktree remove --force ~/nf-partnames-verify 2>&1; echo "remove_exit=$?"; fi
git -C ~/nf-repo worktree add --detach ~/nf-partnames-verify b2e8cffea2326c287881227b7f26a25d255c922c 2>&1; echo "wt_exit=$?"
cd ~/nf-partnames-verify || exit 1
echo "verify_head=$(git rev-parse HEAD)"
SHIP_EE=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))
echo "VERIFY_SHIP_EE_TEMP=$SHIP_EE"
cd builds/demo73 || exit 1
echo "before:"; grep -rn "NF_SHIP_EE" game3.js page3.html | head -5
sed -i "s/NF_SHIP_EE:1333/NF_SHIP_EE:$SHIP_EE/g; s/Nova Fox (EE1333)/Nova Fox (EE$SHIP_EE)/g" game3.js page3.html
echo "after:"; grep -rn "NF_SHIP_EE" game3.js page3.html | head -5
echo "=== BUILD --lite (stamped verify copy) ==="
python3 build3.py --lite > /tmp/lite-verify-1357.log 2>&1; echo "build_exit=$?"
tail -30 /tmp/lite-verify-1357.log
echo "--- emitted artifacts ---"
ls -la index.html lite.html 2>&1 | head
find assets/$SHIP_EE -type f | head -40; echo "assets_count=$(find assets/$SHIP_EE -type f 2>/dev/null | wc -l)"
ls -lh *.gz assets/$SHIP_EE/*.gz 2>/dev/null; find . -maxdepth 3 -name "*.gz" -newer build3.py 2>/dev/null | head -20
find assets/$SHIP_EE -type f -exec ls -l {} \; 2>/dev/null | head -40
# locate phext.gz wherever emitted
for f in $(find . -name "*.phext.gz" 2>/dev/null | head -20); do echo "GZ $f size=$(stat -c%s "$f") sha256=$(sha256sum "$f" | cut -d' ' -f1)"; done
sha256sum index.html lite.html 2>/dev/null; stat -c "%n %s" index.html lite.html 2>/dev/null
echo "=== UNIT (stamped verify copy) ==="
node test3.mjs > /tmp/unit-verify-1357.log 2>&1; echo "unit_exit=$?"
tail -20 /tmp/unit-verify-1357.log
grep -E "passed|failed" /tmp/unit-verify-1357.log | tail -5
echo "--- producer worktree untouched check ---"
git -C ~/nf-partnames status --porcelain | head; echo "producer_status_count=$(git -C ~/nf-partnames status --porcelain | wc -l)"
echo "producer_head=$(git -C ~/nf-partnames rev-parse HEAD)"
echo "producer_diff_vs_base:"; git -C ~/nf-partnames diff f8edfcdb26f454953335c2c23695323317648f8f HEAD --stat
echo "origin_exo_final=$(git -C ~/nf-repo rev-parse origin/exo)"
echo "repo_head_final=$(git -C ~/nf-repo rev-parse HEAD)"
echo "=== VERIFY DONE ==="
