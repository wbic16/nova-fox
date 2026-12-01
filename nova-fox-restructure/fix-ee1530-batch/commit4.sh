#!/bin/bash
set -e
cd ~/nf-ee1522
git add builds/demo101
git commit -q -m "F-GAME-67: Joy pulses when she talks, driven by the voice stream (EE 1531)

world.js: joyTalkPulse(currentTime, duration) — phrase swell x syllabic
ripple locked to the speaking element's playback position; 0 when idle.
game3.js stepJoy: pulse from narration.speaking.currentTime/duration,
scale = 1 + JOY_TALK_PULSE_MAX(0.45) * pulse while speaking (replaces
constant 1.45 swell); station (joyAnchor) and flare identity unchanged.
Suite 1873/0."
git rev-parse HEAD
