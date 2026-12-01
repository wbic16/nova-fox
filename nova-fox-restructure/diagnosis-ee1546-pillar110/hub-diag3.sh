#!/bin/bash
set +e
cd ~/nf-repo/builds/demo101 || exit 1
echo "=== HARNESS ANATOMY demo101 cdp_test3.mjs ==="
grep -n "strike hint\|fox vision" cdp_test3.mjs
for pat in "strike hint: the Shadow falls" "strike hint: the vanquish" "out of phase, the Keeper"; do ln=$(grep -n "$pat" cdp_test3.mjs | head -1 | cut -d: -f1); echo "### $pat line=$ln"; sed -n "$((ln-90)),$((ln+40))p" cdp_test3.mjs | cat -n; done
echo "=== check/sleep/waitFor/evalJs helpers ==="
sed -n '1,160p' cdp_test3.mjs
grep -n "waitFor\|sleep(" cdp_test3.mjs | sed -n '1,200p'
echo "=== DONE ==="
