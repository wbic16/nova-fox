#!/bin/bash
cd ~/nf-repo
echo "== audio in FETCH_HEAD tree =="; git ls-tree --name-only FETCH_HEAD audio/ 2>&1 | head; git ls-tree FETCH_HEAD audio/narration-audio-joy/ 2>&1 | head -n 5
echo "== hub fs audio =="; ls ~/nf-repo/audio/ 2>&1 | head; ls ~/nf-gfix/audio/ 2>&1 | head; ls ~/nf-stage72-pristine/audio/ 2>&1 | head
echo "== media =="; git ls-tree --name-only FETCH_HEAD media/video/ 2>&1 | head
echo "== demo72 assets in tree =="; git ls-tree --name-only FETCH_HEAD builds/demo72/assets/ 2>&1 | head
echo "== sfx object end / narration start in demo72 game3 =="; git show FETCH_HEAD:builds/demo72/game3.js | grep -n "narration audio (feedback" | head -2
echo "== beginTransit/endTransit/openRift/closeRift defs =="; git show FETCH_HEAD:builds/demo72/game3.js | grep -n "^function openRift\|^function closeRift\|^function beginTransit\|^function endTransit\|^function applyRealmPalette\|^function battleStep" 
