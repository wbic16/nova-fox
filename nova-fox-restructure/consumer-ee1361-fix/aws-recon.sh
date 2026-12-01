#!/bin/bash
set +e
echo "=== AWS RECON EE1363fix ==="
echo "now=$(date -Is) unix=$(date +%s) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
echo "--- install.sh ---"
sha256sum ~/fox-phext-launch/install.sh; stat -c '%U:%G %a %s %n' ~/fox-phext-launch/install.sh
echo "--- webroot perms (read-only) ---"
stat -c '%U:%G %a %s %n' /sites/web/fox.phext.io /sites/web/fox.phext.io/index.html /sites/web/fox.phext.io/assets /sites/web/fox.phext.io/assets/1333 /sites/web/fox.phext.io/assets/1333/nova-fox.phext.gz /sites/web/fox.phext.io/assets/1333/manifest.json /sites/web/fox.phext.io/nova-fox-full.html 2>&1
find /sites/web/fox.phext.io/assets/1333 -type d | head -5 | while read d; do stat -c '%U:%G %a %n' "$d"; done
find /sites/web/fox.phext.io/assets/1333 -type f | head -3 | while read f; do stat -c '%U:%G %a %n' "$f"; done
echo "--- slot index fullUrl ---"
grep -c '"fullUrl": "index.html"' ~/fox-phext-launch/site/index.html; echo "grep_count_exit=$?"
grep -o '"fullUrl": "[^"]*"' ~/fox-phext-launch/site/index.html
grep -n 'fullUrl' ~/fox-phext-launch/site/index.html
echo "--- slot hashes ---"
sha256sum ~/fox-phext-launch/site/index.html ~/fox-phext-launch/site/nova-fox-full.html ~/fox-phext-launch/site/assets/1361/nova-fox.phext.gz ~/fox-phext-launch/site/assets/1361/manifest.json ~/fox-phext-launch/site/assets/cover.jpg
echo "--- slot index refs ---"
grep -oE '(src|href)="[^"]*"' ~/fox-phext-launch/site/index.html
grep -oE '"(packageUrl|fullUrl)": "[^"]*"' ~/fox-phext-launch/site/index.html
echo "=== RECON DONE ==="
