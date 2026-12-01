#!/bin/bash
set -e
cd /home/wbic16/nf-repo
git fetch origin exo 2>&1 | tail -1
echo "HEAD $(git rev-parse HEAD)"
if [ ! -d /home/wbic16/nf-whistler-ee1589 ]; then
  git worktree add -b ee1589-whistler /home/wbic16/nf-whistler-ee1589 e80a801fff42f893792ab9974c368d66479e51d4
fi
cd /home/wbic16/nf-whistler-ee1589
git rev-parse HEAD; git branch --show-current
if [ ! -d builds/demo119 ]; then cp -a builds/demo116 builds/demo119; fi
ls builds/demo119 | head -5
echo "--- baseline unit on demo116 (worktree copy, pristine)"
cd builds/demo116 && node test3.mjs 2>&1 | tail -3
