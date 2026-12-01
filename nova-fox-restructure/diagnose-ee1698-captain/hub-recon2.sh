#!/bin/bash
set +e
echo "--- jenkins runner script ---"
cat /var/lib/jenkins/nova-fox-e2e-runner.sh 2>/dev/null
echo "--- nf-repo branch/head ---"
cd ~/nf-repo && git branch --show-current && git log --oneline -3 HEAD && git log --oneline -2 origin/exo
echo "--- consumer worktree demo160 ---"
ls ~/nf-consumer-ee1693/builds/demo160/ | head -50
echo "demo160_index_sha=$(sha256sum ~/nf-consumer-ee1693/builds/demo160/index.html | awk '{print $1}')"
echo "--- diag idiom anywhere ---"
ls ~/nf-consumer-ee1693/builds/demo160/diag-*.mjs 2>/dev/null
find ~/nf-consumer-ee1693/builds/demo160 ~/nf-build-ee1690/builds/demo159 -maxdepth 1 -name 'diag-*' 2>/dev/null
find ~/nf-repo/builds -maxdepth 2 -name 'diag-*.mjs' 2>/dev/null | head
echo "--- harness key sections (demo160 cdp_test3.mjs) ---"
cd ~/nf-consumer-ee1693/builds/demo160 || exit 1
wc -l cdp_test3.mjs
grep -n "meetShadow\|waitFor\|guardian encounter again" cdp_test3.mjs | head -40
echo "=== RECON2 DONE ==="
