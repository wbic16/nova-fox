#!/bin/bash
set -x
hostname; whoami; pwd
ls ~/nf-repo/builds/ 2>&1 | head -n 100
ls -d ~/nf-repo/builds/demo73 2>&1
ls -d ~/nf-repo/builds/demo72 2>&1
cd ~/nf-repo && git log --oneline -3 2>&1; git status --porcelain 2>&1 | head -n 50; git branch --show-current 2>&1
sha256sum ~/nf-repo/builds/demo72/index.html 2>&1; stat -c '%s' ~/nf-repo/builds/demo72/index.html 2>&1; grep -o 'NF_SHIP_EE:[0-9]*' ~/nf-repo/builds/demo72/index.html 2>&1 | sort | uniq -c
ls ~/nova-fox-music/ 2>&1
sha256sum ~/nova-fox-music/MANIFEST.md 2>&1
ls -l ~/nova-fox-music/*.ogg 2>&1
