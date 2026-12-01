#!/bin/bash
set -u
if [ -e ~/nf-repo/builds/demo177 ]; then echo "ABORT: ~/nf-repo/builds/demo177 already exists"; exit 2; fi
cp -a ~/nf-build-ee1783/builds/demo177 ~/nf-repo/builds/demo177 || exit 1
echo "copy done"
SRC=$(sha256sum ~/nf-build-ee1783/builds/demo177/index.html | awk '{print $1}')
DST=$(sha256sum ~/nf-repo/builds/demo177/index.html | awk '{print $1}')
echo "src_sha: $SRC"
echo "dst_sha: $DST"
echo "expected: 72ed2e47fccb8542bd508b893e1ca828556f024203818680cef765c625a2606d"
[ "$SRC" = "$DST" ] && echo "SHA_MATCH" || echo "SHA_MISMATCH"
cd ~/nf-repo
echo "nf-repo HEAD: $(git rev-parse HEAD)"
git status --porcelain | grep demo177 || true
echo "status total lines: $(git status --porcelain | wc -l)"
git status --porcelain | head -20
