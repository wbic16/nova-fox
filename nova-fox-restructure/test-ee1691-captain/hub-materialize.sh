#!/bin/bash
set -u
if [ -e ~/nf-repo/builds/demo159 ]; then echo "ABORT: ~/nf-repo/builds/demo159 already exists"; exit 2; fi
cp -a ~/nf-build-ee1690/builds/demo159 ~/nf-repo/builds/demo159 || exit 1
echo "copy done"
SRC=$(sha256sum ~/nf-build-ee1690/builds/demo159/index.html | awk '{print $1}')
DST=$(sha256sum ~/nf-repo/builds/demo159/index.html | awk '{print $1}')
echo "src_sha: $SRC"
echo "dst_sha: $DST"
echo "expected: 12bc44fe20cec0647004eccd0905191619b2ef1c3be700dba4a751fd3aabf594"
[ "$SRC" = "$DST" ] && echo "SHA_MATCH" || echo "SHA_MISMATCH"
cd ~/nf-repo
echo "nf-repo HEAD: $(git rev-parse HEAD)"
echo "--- status porcelain (demo159 related) ---"
git status --porcelain | grep demo159 || true
echo "--- status total lines ---"
git status --porcelain | wc -l
git status --porcelain | head -20
