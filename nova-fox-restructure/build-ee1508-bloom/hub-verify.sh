#!/bin/bash
cd ~/nf-repo || exit 9
diff -rq builds/demo96 builds/demo97 2>/dev/null | grep -v "^Only in builds/demo97: assets" | head -20
echo "--- commit files outside demo97:"
git show --name-only --format= fc375adfa727bdd46235267ff1457fbcfce8b704 | grep -vc '^builds/demo97/'
git log --oneline -2
echo "--- hand-edit diffstat vs demo96:"
diff -u builds/demo96/world.js builds/demo97/world.js | grep -c "^+"
diff -u builds/demo96/game3.js builds/demo97/game3.js | grep -c "^+"
diff -u builds/demo96/test3.mjs builds/demo97/test3.mjs | grep -c "^+"
