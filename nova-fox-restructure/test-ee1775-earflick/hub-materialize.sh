#!/bin/bash
set -u
if [ -e ~/nf-repo/builds/demo175 ]; then echo "ABORT: ~/nf-repo/builds/demo175 already exists"; exit 2; fi
cp -a ~/nf-build-ee1773/builds/demo175 ~/nf-repo/builds/demo175 || exit 1
echo "copy done"
SRC=$(sha256sum ~/nf-build-ee1773/builds/demo175/index.html | awk '{print $1}')
DST=$(sha256sum ~/nf-repo/builds/demo175/index.html | awk '{print $1}')
echo "src_sha: $SRC"
echo "dst_sha: $DST"
echo "expected: 4b3cd43d1f0f22f7d4f5ed3a4b0963ab8fc754c168b6d8ff1b7dd56894978053"
[ "$SRC" = "$DST" ] && echo "SHA_MATCH" || echo "SHA_MISMATCH"
cd ~/nf-repo
echo "nf-repo HEAD: $(git rev-parse HEAD)"
git status --porcelain | grep demo175 || true
echo "status total lines: $(git status --porcelain | wc -l)"
git status --porcelain | head -20
