#!/bin/bash
set -u
cd ~/nf-audio-wt/builds/demo146 || exit 10
grep -n 'afxHopSeq\|afxLandSeq\|afxStepSeq\|hopLandProfile\|hopLiftProfile\|afxDanceBeats' game3.js | head -30
