#!/bin/bash
set -u
if [ -e ~/nf-repo/builds/demo165 ]; then echo "ABORT: ~/nf-repo/builds/demo165 already exists"; exit 2; fi
cp -a ~/nf-build-ee1721/builds/demo165 ~/nf-repo/builds/demo165 || exit 1
echo "copy done"
SRC=$(sha256sum ~/nf-build-ee1721/builds/demo165/index.html | awk '{print $1}')
DST=$(sha256sum ~/nf-repo/builds/demo165/index.html | awk '{print $1}')
echo "src_sha: $SRC"
echo "dst_sha: $DST"
echo "expected: 29f16144ae970a6403504a336080c529a60534785a991e8887d60d6101c46cc2"
[ "$SRC" = "$DST" ] && echo "SHA_MATCH" || echo "SHA_MISMATCH"
cd ~/nf-repo
echo "nf-repo HEAD: $(git rev-parse HEAD)"
echo "--- status porcelain (demo165 related) ---"
git status --porcelain | grep demo165 || true
echo "--- status total lines ---"
git status --porcelain | wc -l
git status --porcelain | head -20
