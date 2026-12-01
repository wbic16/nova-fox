#!/bin/bash
set -u
cd ~/nf-wg8 || exit 1
git log -1 --format="commit=%H%nauthor=%an <%ae>%ndate=%ci%nsubject=%s"
git show --stat HEAD | tail -8
echo "parent=$(git rev-parse HEAD^)"
git status --short; echo "clean_check_done"
cd builds/demo72 && node test3.mjs > /tmp/wg8-suite-final.txt 2>&1; echo "suite_exit=$?"; tail -2 /tmp/wg8-suite-final.txt; grep -c "FAIL" /tmp/wg8-suite-final.txt || true
