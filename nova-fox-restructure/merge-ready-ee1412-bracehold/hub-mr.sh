#!/bin/bash
set +e
echo "=== MR EE1412 START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
git fetch origin exo 2>&1 | tail -5
echo "HEAD:$(git rev-parse HEAD)"
echo "ORIGIN_EXO:$(git rev-parse origin/exo)"
echo "LSREMOTE:$(git ls-remote origin exo | awk '{print $1}')"
echo "FEATURE:a8e152aba2ff0eb12135f1845c8b96f059cd914c"
echo "BASE:f753cdc1b33c8cbaaf8dc324b685b5ccf8285e4a"
git log --oneline -4
echo "--- merge-base / ancestor checks ---"
git merge-base HEAD a8e152aba2ff0eb12135f1845c8b96f059cd914c; echo "mb_exit=$?"
git merge-base --is-ancestor a8e152aba2ff0eb12135f1845c8b96f059cd914c HEAD; echo "feature_is_ancestor_of_HEAD_exit=$?"
git merge-base --is-ancestor f753cdc1b33c8cbaaf8dc324b685b5ccf8285e4a a8e152aba2ff0eb12135f1845c8b96f059cd914c; echo "base_is_ancestor_of_feature_exit=$?"
echo "commits_head_not_in_feature:$(git rev-list --count a8e152a..HEAD)"
echo "commits_feature_not_in_head:$(git rev-list --count HEAD..a8e152a)"
echo "--- delta footprint f753cdc..a8e152a ---"
git diff --stat f753cdc1b33c8cbaaf8dc324b685b5ccf8285e4a a8e152aba2ff0eb12135f1845c8b96f059cd914c
echo "--- name-status ---"
git diff --name-status f753cdc1b33c8cbaaf8dc324b685b5ccf8285e4a a8e152aba2ff0eb12135f1845c8b96f059cd914c
echo "--- tracked dirty ---"
git status --porcelain | grep -v '^??' | wc -l
git status --porcelain | head -20
echo "--- demo81 index ---"
sha256sum builds/demo81/index.html
grep -o "NF_SHIP_EE:[0-9]*" builds/demo81/index.html | sort | uniq -c
echo "=== MR EE1412 DONE ==="
