#!/bin/bash
set -u
echo "=== conflict context in work_test3 ==="
grep -n '<<<<<<<\|=======\|>>>>>>>' /tmp/a2m/work_test3.mjs
awk '/<<<<<<</{p=NR} p && NR>=p-15 && NR<=p+220' /tmp/a2m/work_test3.mjs | head -260
echo "=== line counts ==="
wc -l /tmp/a2m/work_test3.mjs /tmp/a2m/base_test3.mjs /tmp/a2m/theirs_test3.mjs /tmp/a2m/ours_test3.mjs
echo "=== check counts each ==="
for f in base theirs ours work; do echo "$f $(grep -c 'check(' /tmp/a2m/${f}_test3.mjs)"; done
