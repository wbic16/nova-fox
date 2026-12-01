#!/bin/bash
set -u
if [ -e ~/nf-repo/builds/demo157 ]; then echo "ABORT: ~/nf-repo/builds/demo157 already exists"; exit 2; fi
cp -a ~/nf-build-ee1679/builds/demo157 ~/nf-repo/builds/demo157 || exit 1
echo "copy done"
SRC=$(sha256sum ~/nf-build-ee1679/builds/demo157/index.html | awk '{print $1}')
DST=$(sha256sum ~/nf-repo/builds/demo157/index.html | awk '{print $1}')
echo "src_sha: $SRC"
echo "dst_sha: $DST"
[ "$SRC" = "$DST" ] && echo "SHA_MATCH" || echo "SHA_MISMATCH"
cd ~/nf-repo
echo "nf-repo HEAD: $(git rev-parse HEAD)"
echo "--- status porcelain (demo157 related) ---"
git status --porcelain | grep demo157 || true
echo "--- status total lines ---"
git status --porcelain | wc -l
git status --porcelain | head -20
