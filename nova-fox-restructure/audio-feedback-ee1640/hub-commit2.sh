#!/bin/bash
set -u
cp /tmp/MR-ENTRY.md ~/nf-audio-wt/MR-ENTRY.md
cd ~/nf-audio-wt || exit 10
git add MR-ENTRY.md builds/demo146/game3.js builds/demo146/test3.mjs
git commit -m "Audio feedback: landings sequence by their own counter (EE 1642)

Played verification caught it: the landing profile was passed
seq: afxDanceBeats, which is 0 outside a dance - afxStep(0, 3)
is -1, so every ordinary landing stamped exactly 142.08 Hz.
Landings now take ++afxLandSeq; the dance leg keeps the beat
count for its pentatonic step. Unit 2300/0 -> 2301/0." 2>&1 | tail -2
git log --oneline -3
git push origin ee1641-audio-feedback 2>&1 | tail -3
