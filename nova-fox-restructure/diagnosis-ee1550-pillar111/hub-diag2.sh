#!/bin/bash
set +e
cd ~/nf-repo || exit 1
echo "=== DIFF demo101 -> demo102 cdp_test3.mjs ==="
diff -u builds/demo101/cdp_test3.mjs builds/demo102/cdp_test3.mjs | cat -n
echo "=== diff stat all files demo101 vs demo102 (names) ==="
diff -rq builds/demo101 builds/demo102 2>&1 | head -20
echo "=== git show f3aaf6d stat ==="
git show --stat HEAD | head -40
echo "=== fox-vision out-of-phase leg demo102 full ==="
grep -n "fox vision\|out of phase" builds/demo102/cdp_test3.mjs
ln=$(grep -n "out of phase, the Keeper" builds/demo102/cdp_test3.mjs | head -1 | cut -d: -f1); echo "check_line=$ln"
start=$((ln-120)); [ $start -lt 1 ] && start=1
sed -n "${start},$((ln+60))p" builds/demo102/cdp_test3.mjs | cat -n | sed "s/^/REL /"
echo "--- absolute numbered leg region ---"
sed -n "${start},$((ln+60))p" builds/demo102/cdp_test3.mjs > /tmp/leg.txt
awk -v s=$start '{printf "%d: %s\n", s+NR-1, $0}' /tmp/leg.txt
echo "=== glimpses sibling leg ==="
grep -n "glimpses\|A2-HARNESS\|engaged = false" builds/demo102/cdp_test3.mjs
for g in $(grep -n "engaged" builds/demo102/cdp_test3.mjs | cut -d: -f1); do echo "--- engaged at line $g ---"; sed -n "$((g-15)),$((g+15))p" builds/demo102/cdp_test3.mjs | awk -v s=$((g-15)) '{printf "%d: %s\n", s+NR-1, $0}'; done
echo "=== DONE ==="
