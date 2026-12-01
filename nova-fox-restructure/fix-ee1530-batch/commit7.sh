#!/bin/bash
set -e
cd ~/nf-ee1522
git add builds/demo101
git commit -q -m "F-GAME-68: Penny v1 font wired as the game's font (EE 1531)

assets/Penny-v1.woff2 ships in the tree (488404 bytes, sha256
863fe150f32d3a69874c325597550d7fb326cb86c6617c964af45d0c3f1606bc).
build3.py embeds it base64 as a data URI into page3.html's @font-face
(the narration/WASM embed idiom; Lite shell too). Body stack and every
Georgia display stack now lead with 'Penny v1', prior stacks kept as
fallback. Suite 1882/0."
git rev-parse HEAD
git log --oneline e334234..HEAD
git status --porcelain | head -5
git push origin ee1522-fixes 2>&1 | tail -3
git ls-remote origin refs/heads/ee1522-fixes
