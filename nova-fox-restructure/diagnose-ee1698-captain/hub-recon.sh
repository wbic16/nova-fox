#!/bin/bash
set +e
cd ~/nf-repo || { echo "NO_NF_REPO"; exit 1; }
git fetch origin exo 2>&1 | tail -2
echo "HEAD=$(git rev-parse HEAD)"
echo "ORIGIN_EXO=$(git rev-parse origin/exo)"
echo "LSREMOTE=$(git ls-remote origin exo | awk '{print $1}')"
echo "--- status ---"
git status --porcelain | head -20
echo "--- demo160 in repo? ---"
ls builds/ 2>/dev/null | tail -5
ls builds/demo160/ 2>/dev/null | head -40
echo "--- diag idiom in demo160 ---"
ls builds/demo160/diag-*.mjs 2>/dev/null
ls builds/demo159/diag-*.mjs 2>/dev/null
echo "--- jenkins job config (how tree is used) ---"
sudo -n cat /var/lib/jenkins/jobs/nova-fox-e2e/config.xml 2>/dev/null | head -80 || cat /var/lib/jenkins/jobs/nova-fox-e2e/config.xml 2>/dev/null | head -80
echo "--- lastBuild / next ---"
cat /var/lib/jenkins/jobs/nova-fox-e2e/nextBuildNumber 2>/dev/null
ls /var/lib/jenkins/jobs/nova-fox-e2e/builds/ 2>/dev/null | tail -3
echo "=== RECON DONE ==="
