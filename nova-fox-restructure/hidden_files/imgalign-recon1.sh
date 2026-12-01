#!/bin/bash
# Runs ON the hub: recon for the imagery-align task (cover source + wiki instance).
set -u
echo "=== HUB: nf-repo image files in git history (names) ==="
cd /home/wbic16/nf-repo 2>/dev/null && git log --all --name-only --pretty=format: -- '*.png' '*.jpg' '*.jpeg' '*.webp' 2>/dev/null | sort -u | grep -iv "demo[0-9]" | head -40
echo "=== HUB: home-level image files (launch-ish) ==="
find /home/wbic16 -maxdepth 3 \( -iname "*cover*" -o -iname "*keyart*" -o -iname "*key-art*" -o -iname "*gumroad*" \) 2>/dev/null | head -20
echo "=== HUB: nf-repo working tree, non-demo images >50KB ==="
find /home/wbic16/nf-repo -maxdepth 2 \( -iname "*.png" -o -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.webp" \) -size +50k 2>/dev/null | head -20
echo "=== AWSBOX: wiki instance layout ==="
ssh -o StrictHostKeyChecking=accept-new -o BatchMode=yes wbic16@100.78.221.38 '
ls -la ~/nova-fox-wiki/ ~/nova-fox-wiki/data/ 2>/dev/null
echo "--- media-ish files under nova-fox-wiki ---"
find ~/nova-fox-wiki -iname "*.jpg" -o -iname "*.png" -o -iname "*.jpeg" -o -iname "*.webp" 2>/dev/null | head -20
echo "--- home-level cover candidates ---"
find ~ -maxdepth 3 \( -iname "*cover*" -o -iname "*keyart*" -o -iname "*gumroad*" \) 2>/dev/null | grep -v nova-fox-wiki/bin | head -20
echo "--- fox-phext-launch images ---"
find ~/fox-phext-launch -iname "*.png" -o -iname "*.jpg" 2>/dev/null | head -10
echo "--- wiki.phext hash/size ---"
sha256sum ~/nova-fox-wiki/data/wiki.phext; stat -c%s ~/nova-fox-wiki/data/wiki.phext
'
