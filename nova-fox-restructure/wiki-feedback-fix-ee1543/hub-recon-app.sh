#!/bin/bash
# Recon EE 1543 — phext-edit app source for the feedback path. Runs ON the hub. Read-only.
set -u
cd ~/wiki-repair-app || { echo "no ~/wiki-repair-app"; ls ~; exit 1; }
echo "== repo state =="
git rev-parse --abbrev-ref HEAD; git rev-parse HEAD; git status --porcelain | head
echo "== files mentioning feedback =="
grep -rln "feedback" --include='*.rs' . | head -20
echo "== submit handler / fox_name =="
grep -rn "feedback/submit\|fox_name" --include='*.rs' . | head -30
echo "== crate layout =="
find . -maxdepth 3 -name 'Cargo.toml' | head; ls
