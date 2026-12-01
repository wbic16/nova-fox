#!/bin/bash
# Recon for wiki image removal (EE 1535) — read-only.
set -u
echo "== host =="
hostname; whoami
echo "== nova-fox-wiki tree (2 levels) =="
ls -la ~/nova-fox-wiki/
echo "--- data/"
ls -la ~/nova-fox-wiki/data/ 2>/dev/null
echo "== find image-ish files under nova-fox-wiki =="
find ~/nova-fox-wiki -maxdepth 4 \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.webp' -o -iname '*.gif' -o -iname '*.svg' \) -exec ls -la {} \; 2>/dev/null
echo "== grep the line in wiki.phext =="
grep -a -n "A world is broken" ~/nova-fox-wiki/data/wiki.phext | head -5
echo "== byte offsets of image markers in wiki.phext =="
grep -a -o -b -E '(!\[|http[s]?://[^ )"]+\.(png|jpg|jpeg|webp|gif)|[A-Za-z0-9_./-]+\.(png|jpg|jpeg|webp|gif))' ~/nova-fox-wiki/data/wiki.phext | head -60
echo "== count data: URIs =="
grep -a -o 'data:image' ~/nova-fox-wiki/data/wiki.phext | wc -l
echo "== service status =="
systemctl --user is-active nova-fox-wiki.service
curl -s http://127.0.0.1:8082/api/wiki/status
echo
