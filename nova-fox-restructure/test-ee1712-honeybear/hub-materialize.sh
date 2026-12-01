#!/bin/bash
set -u
if [ -e ~/nf-repo/builds/demo163 ]; then echo "ABORT: ~/nf-repo/builds/demo163 already exists"; exit 2; fi
cp -a ~/nf-build-ee1710/builds/demo163 ~/nf-repo/builds/demo163 || exit 1
echo "copy done"
SRC=$(sha256sum ~/nf-build-ee1710/builds/demo163/index.html | awk '{print $1}')
DST=$(sha256sum ~/nf-repo/builds/demo163/index.html | awk '{print $1}')
echo "src_sha: $SRC"
echo "dst_sha: $DST"
echo "expected: 02961bcd33c23438f9db88f67295c5cd4eeffc6aa41116e0daf344896c713ffd"
[ "$SRC" = "$DST" ] && echo "SHA_MATCH" || echo "SHA_MISMATCH"
cd ~/nf-repo
echo "nf-repo HEAD: $(git rev-parse HEAD)"
echo "--- status porcelain (demo163 related) ---"
git status --porcelain | grep demo163 || true
echo "--- status total lines ---"
git status --porcelain | wc -l
git status --porcelain | head -20
