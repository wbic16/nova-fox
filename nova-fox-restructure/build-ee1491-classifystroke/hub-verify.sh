#!/bin/bash
cd ~/nf-repo || exit 1
echo "--- commit stat scope ---"
git show --stat --format="%H%n%an <%ae>%n%s" HEAD | head -5
git show --name-only --format="" HEAD | grep -v "^builds/demo95/" | head || echo "ALL COMMIT FILES IN demo95"
git show --name-only --format="" HEAD | wc -l
echo "--- precedent author ---"
git log -3 --format="%h %an <%ae> %s" 
echo "--- demo94 vs demo95 source diffs (excluding generated) ---"
diff -rq builds/demo94 builds/demo95 2>/dev/null | grep -v "assets" | head -40
echo "--- unit re-verify on committed tree ---"
cd builds/demo95
node test3.mjs > /tmp/demo95-unit2.log 2>&1; echo "UNIT2_EXIT=$?"
tail -2 /tmp/demo95-unit2.log
sha256sum index.html; ls -l index.html
grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c
cp /tmp/demo95-build.log /tmp/demo95-unit.log /tmp/demo95-unit2.log ~/nf-repo/ 2>/dev/null || true
ls /tmp/demo95-*.log
