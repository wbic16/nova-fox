#!/bin/bash
set +e
cd ~/nf-repo || exit 1
echo "--- final leg L945-995 (demo78) ---"
sed -n '945,995p' builds/demo78/cdp_test3.mjs
git fetch origin exo 2>&1; echo "fetch_exit=$?"
echo "head_before=$(git rev-parse HEAD) origin_exo=$(git rev-parse origin/exo)"
echo "tracked_dirty_before=$(git status --porcelain | grep -v '^??' | wc -l)"
git add builds/demo78 || { echo ADD_FAIL; exit 2; }
git status --porcelain | grep -v '^??' | head -5
echo "staged_files=$(git diff --cached --name-only | wc -l)"
git diff --cached --name-only | grep -v '^builds/demo78/' | head -5; echo "non_demo78_staged_above (blank=none)"
git -c user.name="nova-fox dev loop" -c user.email="builders@phext.tech" commit -m "demo78: #24 harness hardening — poll contactNoises via waitFor, one tested/reported value, dwell-contact damage-source attribution (cdp_test3.mjs only, copied from demo77)" 2>&1 | tail -3
echo "commit_exit=$?"
echo "head_after=$(git rev-parse HEAD)"
git log --oneline -3
git push origin exo 2>&1 | tail -4; echo "push_exit=${PIPESTATUS[0]}"
echo "lsremote=$(git ls-remote origin exo)"
echo "=== COMMIT DONE ==="
