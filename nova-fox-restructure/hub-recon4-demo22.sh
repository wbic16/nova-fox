#!/bin/bash
set -u
cd /home/wbic16/nf-repo || exit 99
echo "=== NOW ==="; date '+%F %T %Z'; date +%s
echo "=== demo22 diffs vs demo20 ==="
for f in build3.py game3.js page3.html; do
  echo "--- $f ---"
  diff -u "builds/demo20/$f" "builds/demo22/$f" | head -n 60
done
echo "--- index diff? ---"
cmp builds/demo20/index.html builds/demo22/index.html && echo "index identical NOW"
sha256sum builds/demo22/index.html builds/demo22/_built_module3.mjs
diff -q builds/demo20/_built_module3.mjs builds/demo22/_built_module3.mjs && echo "module identical NOW"
echo "--- demo22 mtimes again ---"
stat -c '%y %n' builds/demo22/build3.py builds/demo22/game3.js builds/demo22/page3.html builds/demo22/index.html builds/demo22/_built_module3.mjs builds/demo22/cdp_test3.mjs builds/demo22/test3.mjs
echo "=== hub processes (python/node/cp) ==="
ps -eo pid,lstart,etime,cmd | grep -E 'python|node|build3|demo' | grep -v grep | head -n 30
echo "=== recent files in /home/wbic16 (last 15 min) ==="
find /home/wbic16 -maxdepth 2 -newermt '-15 minutes' -type f 2>/dev/null | grep -v nf-repo/builds/demo22 | head -n 40
echo "=== demo22 files changed in last 3 min ==="
find builds/demo22 -newermt '-3 minutes' -type f
echo "=== DONE ==="
