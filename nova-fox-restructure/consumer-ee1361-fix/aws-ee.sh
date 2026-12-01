#!/bin/bash
set +e
echo "EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 )) now=$(date -Is)"
for f in ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html; do
  echo "FILE $f"; sha256sum "$f"
  grep -o 'NF_SHIP_EE:[0-9]*' "$f" | sort | uniq -c
  grep -o '<title>[^<]*</title>' "$f" | head -1
done
echo "LOADER_ee:"; grep -o '"ee": "[0-9]*"' ~/fox-phext-launch/site/index.html
echo "manifest_ee_dir: assets/1361 present=$(test -d ~/fox-phext-launch/site/assets/1361 && echo yes)"
echo "--- webroot full (parent evidence recheck, read-only) ---"
sha256sum /sites/web/fox.phext.io/nova-fox-full.html
grep -o 'NF_SHIP_EE:[0-9]*' /sites/web/fox.phext.io/nova-fox-full.html | sort | uniq -c
grep -o '<title>[^<]*</title>' /sites/web/fox.phext.io/nova-fox-full.html | head -1
grep -o 'NF_SHIP_EE:[0-9]*' /sites/web/fox.phext.io/index.html | sort | uniq -c
