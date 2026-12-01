#!/bin/bash
set +e
cd ~/nf-repo || exit 1
echo "=== HEAD + log ==="
git rev-parse HEAD
git log --oneline -3
echo "=== ls-remote ==="
git ls-remote origin exo
echo "=== status demo79 ==="
git status --porcelain -- builds/demo79 | head
echo "=== commit.out local partial (if any) ==="
echo "=== demo79 present? ==="
ls -d builds/demo79 2>&1
node --check builds/demo79/cdp_test3.mjs; echo "check_exit=$?"
