#!/bin/bash
set -e
cd ~/nf-repo
git fetch origin exo
echo "tip before commit: $(git rev-parse FETCH_HEAD)"
git add builds/demo73 audio/music
git status --porcelain | grep -v '^A ' | head
git -c user.name="Penelope (Muse builder)" -c user.email="penelope@phext.io" commit -m "demo73: MW-1 + MW-2 — Music Wiring first stacked producers on demo72 head

MW-1 ASSETS: 12 re-tuned OGGs (EE 1322 QC set) sourced at audio/music/,
wired by build3.py into assets/1319/music/ (EE = the tree's own
NF_SHIP_EE token, unchanged at 1319) with sha256 manifest.json +
baked MUSIC_MANIFEST const; NOT embedded. Total 7,807,978 B.
MW-2 ENGINE: music object in game3.js — per-state gains -> musicBus
(0.20 x SETTINGS.music, D-3) -> duckGain (-9 dB narration duck,
120ms/700ms, bound to narration.speakingId/queue as they stand) ->
sfx.master; shares sfx.ctx + first-gesture unlock (never creates a
context); BASE/TRANSIT/FIGHT skeleton, priority FIGHT > TRANSIT >
BASE; realm crossfade 2.5s equal-power; Trust Fall silence (D-2);
lazy load + -6 dB sustain (D-6); musicState() probe (motif null
until MW-3). Fight/transit edge executors are MW-4, motif is MW-3.
page3.html: Music volume row (aud-music). test3.mjs: +24 MW pins.
Unit hub-side: 1117 passed, 0 failed (demo72 baseline 1093/0).
Built index.html 6,078,363 B sha256 c4f3a22a4957059c6c3bab3a34cf5e587c8d72174171eccfaf8cb89d8442d633, NF_SHIP_EE:1319 x1 (stamp unchanged — consumer's)."
git rev-parse HEAD
git push origin exo 2>&1 | tail -n 3
echo "remote exo now: $(git ls-remote origin exo)"
