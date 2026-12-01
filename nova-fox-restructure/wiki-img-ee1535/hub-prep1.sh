#!/bin/bash
# Hub prep (EE 1535): verify replacement, pull deployed book, inspect wikibox repo. Read-only except the book copy.
set -eu
echo "== replacement on hub =="
ls -la ~/nova-fox-front-replacement.webp
sha256sum ~/nova-fox-front-replacement.webp
echo "== pull deployed book from awsbox =="
scp -o BatchMode=yes -o ConnectTimeout=20 wbic16@100.78.221.38:/home/wbic16/nova-fox-wiki/data/wiki.phext ~/wiki-work-ee1535.phext
ls -la ~/wiki-work-ee1535.phext
sha256sum ~/wiki-work-ee1535.phext
echo "== wikibox repo state =="
cd ~/wikibox-repo
git fetch origin
echo "HEAD: $(git rev-parse HEAD)  origin/exo: $(git rev-parse origin/exo)"
git status --porcelain | head
echo "== repo nova-fox tree =="
find nova-fox -type f | sort
echo "== heart asset anywhere in repo? =="
grep -rn "nova-fox-heart\|image\.jpg" --include='*' . 2>/dev/null | grep -v '.git/' | head
echo "== nf-repo art =="
ls -la ~/nf-repo/art/ 2>/dev/null | head
