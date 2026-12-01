#!/bin/bash
set -e
cd /home/wbic16/nf-flicker
git worktree add -b player-identity /home/wbic16/nf-identity c109c03dbdff26d90578442aca2c60af2599e726
cd /home/wbic16/nf-identity
git log --oneline -1
cp -a builds/demo73 builds/demo75
ls builds/demo75 | head -40
cd builds/demo75
node test3.mjs 2>&1 | tail -3
