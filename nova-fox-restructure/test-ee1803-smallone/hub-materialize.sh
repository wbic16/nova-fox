#!/bin/bash
set -u
if [ -e ~/nf-repo/builds/demo179 ]; then echo "ABORT: ~/nf-repo/builds/demo179 already exists"; exit 2; fi
cp -a ~/nf-build-ee1797/builds/demo179 ~/nf-repo/builds/demo179 || exit 1
echo "copy done"
SRC=$(sha256sum ~/nf-build-ee1797/builds/demo179/index.html | awk '{print $1}')
DST=$(sha256sum ~/nf-repo/builds/demo179/index.html | awk '{print $1}')
echo "src_sha: $SRC"
echo "dst_sha: $DST"
echo "expected: 884006232af3195ce90bd1cc7050a31098704f7b27918bc7e9471646a34b2c63"
[ "$SRC" = "$DST" ] && echo "SHA_MATCH" || echo "SHA_MISMATCH"
cd ~/nf-repo
echo "nf-repo HEAD: $(git rev-parse HEAD)"
git status --porcelain | grep demo179 || true
echo "status total lines: $(git status --porcelain | wc -l)"
git status --porcelain | head -20
