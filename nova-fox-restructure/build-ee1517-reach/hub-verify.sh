#!/bin/bash
cd ~/nf-repo || exit 9
diff -rq builds/demo97 builds/demo98 2>/dev/null | grep -v "^Only in builds/demo98: assets" | head -20
echo "--- commit files outside demo98:"
git show --name-only --format= 8226b6ff3ae8f955850fbed9aacb0e010e362751 | grep -vc '^builds/demo98/'
git log --oneline -2
echo "--- hand-edit diffstat vs demo97:"
diff -u builds/demo97/world.js builds/demo98/world.js | grep -c "^+"
diff -u builds/demo97/game3.js builds/demo98/game3.js | grep -c "^+"
diff -u builds/demo97/test3.mjs builds/demo98/test3.mjs | grep -c "^+"
echo "--- build3.py identical:"
cmp builds/demo97/build3.py builds/demo98/build3.py && echo "build3.py IDENTICAL"
python3 -c "import time; print('EE_NOW', int((time.time()-1795327200)//420)+1)"
