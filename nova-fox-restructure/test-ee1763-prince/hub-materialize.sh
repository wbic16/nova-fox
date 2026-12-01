#!/bin/bash
set -u
if [ -e ~/nf-repo/builds/demo173 ]; then echo "ABORT: ~/nf-repo/builds/demo173 already exists"; exit 2; fi
cp -a ~/nf-build-ee1761/builds/demo173 ~/nf-repo/builds/demo173 || exit 1
echo "copy done"
SRC=$(sha256sum ~/nf-build-ee1761/builds/demo173/index.html | awk '{print $1}')
DST=$(sha256sum ~/nf-repo/builds/demo173/index.html | awk '{print $1}')
echo "src_sha: $SRC"
echo "dst_sha: $DST"
echo "expected: ba3e5cce7a82918efbbb0bdf5d1e08543351b910b46325751c0a2c7eb01c0377"
[ "$SRC" = "$DST" ] && echo "SHA_MATCH" || echo "SHA_MISMATCH"
cd ~/nf-repo
echo "nf-repo HEAD: $(git rev-parse HEAD)"
git status --porcelain | grep demo173 || true
echo "status total lines: $(git status --porcelain | wc -l)"
git status --porcelain | head -20
