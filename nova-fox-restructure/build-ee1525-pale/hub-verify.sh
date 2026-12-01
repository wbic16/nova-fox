#!/bin/bash
set +e
cd ~/nf-repo || exit 9
echo "HEAD=$(git rev-parse HEAD) LSREMOTE=$(git ls-remote origin refs/heads/exo | awk '{print $1}') DIRTY=$(git status --porcelain --untracked-files=no | wc -l)"
echo "commit_scope_outside=$(git show --name-only --format= HEAD | grep -v '^builds/demo99/' | grep -v '^$' | wc -l)"
wc -l builds/demo98/world.js builds/demo99/world.js builds/demo98/game3.js builds/demo99/game3.js builds/demo98/test3.mjs builds/demo99/test3.mjs
diff builds/demo98/build3.py builds/demo99/build3.py && echo "build3py_identical=YES"
grep -c 'check("pale:' builds/demo99/test3.mjs
python3 -c "import time; print('EE_NOW', int((time.time()-1795327200)//420)+1)"
