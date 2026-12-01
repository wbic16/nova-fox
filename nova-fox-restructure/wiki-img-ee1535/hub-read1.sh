#!/bin/bash
set -eu
cd ~/wikibox-repo
echo "== README.md lines 15-35 =="
sed -n '15,35p' README.md
echo "== verify-hub.py lines 55-105 =="
sed -n '55,105p' nova-fox/verify-hub.py
echo "== RUNBOOK imagery standard =="
grep -n "Imagery standard" nova-fox/launch/RUNBOOK.md
grep -n "heart" nova-fox/launch/RUNBOOK.md | head
echo "== heart jpg in repo =="
ls -la nova-fox/nova-fox-heart.jpg
sha256sum nova-fox/nova-fox-heart.jpg
