#!/bin/bash
cd ~/nf-repo
echo "lsremote:"; git ls-remote origin exo
echo "FETCH_HEAD:"; git rev-parse FETCH_HEAD 2>&1
echo "demo72 tree at FETCH_HEAD:"; git ls-tree --name-only FETCH_HEAD builds/demo72/ 2>&1 | head -n 40
echo "index sha at FETCH_HEAD:"; git show FETCH_HEAD:builds/demo72/index.html 2>/dev/null | sha256sum; git show FETCH_HEAD:builds/demo72/index.html 2>/dev/null | wc -c
echo "nf-gfix HEAD:"; git -C ~/nf-gfix rev-parse HEAD; git -C ~/nf-gfix status --porcelain | head
echo "nf-repo HEAD:"; git rev-parse HEAD; git log --oneline -1 FETCH_HEAD
echo "demo21 dirt:"; git status --porcelain builds/demo21/ | head
echo "all dirt:"; git status --porcelain | head -n 20
