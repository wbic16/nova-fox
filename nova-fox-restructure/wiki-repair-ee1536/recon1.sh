#!/bin/bash
# Wiki repair recon (EE 1536) — read-only, runs ON the hub.
set -u
echo "== wikibox repo =="
cd ~/wikibox-repo || exit 1
git fetch origin 2>&1 | tail -1
echo "HEAD: $(git rev-parse HEAD)  origin/exo: $(git rev-parse origin/exo)"
git status --porcelain | head
echo "== repo tree (nova-fox + top) =="
find . -path ./.git -prune -o -type f -print | grep -v '^\./\.git' | sort | head -120
echo "== sizes of likely app files =="
find . -path ./.git -prune -o -type f \( -name '*.py' -o -name '*.js' -o -name '*.html' -o -name '*.rs' \) -print | xargs ls -la 2>/dev/null | sort -k5 -n | tail -30
