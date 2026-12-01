#!/bin/bash
set +e
echo "=== CONSUMER EE1563 CONFLICT PROBE START ==="
WT=~/nf-consumer-ee1563
cd "$WT" || exit 1
echo "wt_head=$(git rev-parse HEAD) demo108_exists=$([ -e builds/demo108 ] && echo yes || echo no)"
for f in game3.js world.js test3.mjs build3.py; do
  git merge-file -p --diff3 builds/demo108/$f /tmp/base103/$f /tmp/hum87/$f > /tmp/probe-$f.out 2>/tmp/probe-$f.err; ec=$?
  echo "===== $f merge_exit=$ec conflict_regions=$(grep -c '<<<<<<<' /tmp/probe-$f.out) ====="
  awk '/^<<<<<<</{show=1} show{print NR": "$0} /^>>>>>>>/{show=0}' /tmp/probe-$f.out | head -120
done
echo "=== PROBE DONE ==="
