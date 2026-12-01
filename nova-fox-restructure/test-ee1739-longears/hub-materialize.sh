#!/bin/bash
set -u
if [ -e ~/nf-repo/builds/demo169 ]; then echo "ABORT: ~/nf-repo/builds/demo169 already exists"; exit 2; fi
cp -a ~/nf-build-ee1736/builds/demo169 ~/nf-repo/builds/demo169 || exit 1
echo "copy done"
SRC=$(sha256sum ~/nf-build-ee1736/builds/demo169/index.html | awk '{print $1}')
DST=$(sha256sum ~/nf-repo/builds/demo169/index.html | awk '{print $1}')
echo "src_sha: $SRC"
echo "dst_sha: $DST"
echo "expected: 881b97575fbb174396cffc3077fc619b5dfbede3ef8439b5e285974988fec870"
[ "$SRC" = "$DST" ] && echo "SHA_MATCH" || echo "SHA_MISMATCH"
cd ~/nf-repo
echo "nf-repo HEAD: $(git rev-parse HEAD)"
echo "--- status porcelain (demo169 related) ---"
git status --porcelain | grep demo169 || true
echo "--- status total lines ---"
git status --porcelain | wc -l
git status --porcelain | head -20
