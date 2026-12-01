#!/bin/bash
set +e
cd ~/nf-repo || exit 9
rm -f builds/demo99/demo99-build.log builds/demo99/demo99-unit.log
echo "=== diff demo98 demo99 (names) ==="
diff -rq builds/demo98 builds/demo99 | head -n 30
echo "=== stage ==="
git add builds/demo99
echo "staged_outside=$(git diff --cached --name-only | grep -v '^builds/demo99/' | wc -l)"
echo "staged_count=$(git diff --cached --name-only | wc -l)"
git commit -m "demo99: THE PALE (monster stream) — build, unit 1853/0"; echo "commit_exit=$?"
echo "HEAD=$(git rev-parse HEAD)"
git push origin exo; echo "push_exit=$?"
echo "LSREMOTE=$(git ls-remote origin refs/heads/exo | awk '{print $1}')"
echo "DIRTY=$(git status --porcelain --untracked-files=no | wc -l)"
sha256sum builds/demo99/index.html builds/demo98/index.html
ls -l builds/demo99/index.html
grep -o "NF_SHIP_EE:[0-9]*" builds/demo99/index.html | sort | uniq -c
git log --oneline -3
echo "=== re-verify unit on committed tree ==="
cd builds/demo99 && node test3.mjs > /tmp/demo99-unit-reverify.log 2>&1; echo "reverify_exit=$?"
tail -n 2 /tmp/demo99-unit-reverify.log
