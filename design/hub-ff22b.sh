#!/bin/bash
cd /home/wbic16/nf-repo || exit 1
rm -rf builds/demo22 audio/narration-audio-joy/MANIFEST.md
git merge --ff-only origin/exo 2>&1 | tail -2
git log --oneline -1
ls builds/demo22/index.html && sha256sum builds/demo22/index.html
git status --porcelain | head -5
