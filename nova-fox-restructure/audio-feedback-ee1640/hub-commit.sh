#!/bin/bash
set -u
cp /tmp/MR-ENTRY.md ~/nf-audio-wt/MR-ENTRY.md
cd ~/nf-audio-wt || exit 10
git add MR-ENTRY.md audio/character builds/demo146
git status --short | head -20
git commit -m "Audio feedback: the go-live improvement (EE 1641)

Will (EE ~1660): audio feedback is our main improvement for
go-live - hops and interactions feel genuine. The character-audio
wiring leg (F-GAME-34..39) goes in with it; fixtures
F-GAME-106..109 inscribed first.

- audiofx.js (new pure module): deterministic per-instance
  profiles for hop liftoff/landing, steps, swing, hit, meeting -
  derived from each action's own parameters, the hum engine's
  discipline. Every landing sounds now (the impact-9 gate is
  gone); dance landings land quiet on Joy's pentatonic.
- The 18-sound character set into audio/character/, verified
  sha256 vs its MANIFEST at build time (fail-closed), carried
  to assets/<EE>/character/ with CHAR_AUDIO_MANIFEST; wired per
  CHARACTER-AUDIO-DESIGN section 4 (motifs on their surfaces,
  hurt assets at the strike sites, joy-call/idle, keeper-call,
  glimmer-call, fox-step at profiled rate).
- Silent verbs sound: pulse send (F-GAME-107), Homecoming
  meeting (F-GAME-109), board/ideas/realms panels and the
  sign-in card (F-GAME-108).
- Unit 2279/0 -> 2300/0 (+21 pins). Producer branch: not
  staged, not stamped." 2>&1 | tail -3
git log --oneline -2
git push origin ee1641-audio-feedback 2>&1 | tail -4
