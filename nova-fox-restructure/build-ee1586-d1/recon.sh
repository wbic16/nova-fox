#!/bin/bash
set -x
cd /home/wbic16/nf-repo || exit 1
pwd
git status --porcelain | head -n 50
git branch --show-current
git log --oneline -5 exo 2>/dev/null || git log --oneline -5
git fetch origin exo 2>&1 | tail -5
git rev-parse origin/exo
git rev-parse exo 2>/dev/null || true
ls builds | sort | tail -n 40
ls -d builds/demo* 2>/dev/null | sort -V | tail -n 20
cat MR-ENTRY.md 2>/dev/null | head -n 100
