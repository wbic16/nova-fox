#!/bin/bash
set -u
if [ -e ~/nf-repo/builds/demo171 ]; then echo "ABORT: ~/nf-repo/builds/demo171 already exists"; exit 2; fi
cp -a ~/nf-build-ee1747/builds/demo171 ~/nf-repo/builds/demo171 || exit 1
echo "copy done"
SRC=$(sha256sum ~/nf-build-ee1747/builds/demo171/index.html | awk '{print $1}')
DST=$(sha256sum ~/nf-repo/builds/demo171/index.html | awk '{print $1}')
echo "src_sha: $SRC"
echo "dst_sha: $DST"
echo "expected: a7aacda78466a25ef57e7f3ddd18efb3f393d9ac82effbcc89cb667880134fba"
[ "$SRC" = "$DST" ] && echo "SHA_MATCH" || echo "SHA_MISMATCH"
cd ~/nf-repo
echo "nf-repo HEAD: $(git rev-parse HEAD)"
git status --porcelain | grep demo171 || true
echo "status total lines: $(git status --porcelain | wc -l)"
git status --porcelain | head -20
