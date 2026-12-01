#!/bin/bash
# Recon 3 EE 1543 — Feedback page text in the wikibox builder. Runs ON the hub.
set -u
cd ~/wikibox-repo || { echo "no ~/wikibox-repo"; exit 1; }
git rev-parse --abbrev-ref HEAD; git rev-parse HEAD; git status --porcelain | head
echo "== feedback text in build-wiki.py =="
grep -n "sign in\|Feedback\|feedback" nova-fox/build-wiki.py | head -30
