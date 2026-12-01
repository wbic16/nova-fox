# F-GAME-87 — Build Result (EE 1557)

- Item: F-GAME-87 "dance. music." — Joy hums along in reaction to Fox's movements/actions, generated on the fly, time-delta coupled (Will, EE ~1580 ruling, recorded EE 1555).
- Branch: `ee1555-hum-cue` (feature branch only; no merge to exo, no staging, no NF_SHIP_EE stamp, no awsbox contact)
- Commit: ebe0ef45d4e58e3be7cb693d0ce72f09caf4da3a — pushed to origin, ls-remote verified at that hash.
- Delta base: 2bb1abd5dc7d884f5f117f6d5cc306b073bcd68b (fetched exo head at build start, demo103 / THE PILLAR). Head had NOT moved since EE 1555.
- Worktree (hub, aletheia-core): ~/nf-ee1555-hum. Sibling worktrees ~/nf-ee1551-audio and ~/nf-ee1551-attack untouched.
- Tree: builds/demo106 (cp -a of demo103).
  - TREE-NUMBER NOTE (deviation from brief expectation, named not smoothed): brief expected demo105. Verification across ALL hub worktrees found demo105 already present as an untracked in-progress tree in ~/nf-consumer-ee1555, and demo104 in both sibling worktrees. Next genuinely free number was demo106. Consumer renumbers at merge if needed.
- Unit: baseline (unedited demo106 copy) `node test3.mjs` 1896 passed / 0 failed → final 1919 passed / 0 failed (verified in two consecutive full runs). 23 new F-GAME-87 pins. build3.py --lite green; node --check game3.js clean.
- Delta footprint (vs demo103, same-named files, diff line counts): game3.js 57, world.js 39, test3.mjs 34, build3.py 2 (EXPECTED_BEATS +1); repo-level: audio/narration-audio-joy/ +1 MP3 take, MANIFEST.md +1 row. Commit total 1,284 files (whole new tree + 3 audio files). Regenerated: index.html (6,329,913 B), lite.html, _built_module3.mjs, assets/1532/ (inherited token dir; unstamped by this build).

## Mechanism built
- Pure core in world.js: HUM_ROOT_HZ = 293.66 (D4 — Joy's root is D), HUM_SCALE_SEMITONES = [0,2,4,7,9] (D major pentatonic D E F# A B, humNoteHz extends by octaves), humMedianDeltaMs (median of last 5 inter-action deltas, clamped 180–900 ms), humPhraseStep (spacing/settle = 2× spacing/next-note time/note length/phrase length from action timestamps + now), humGateAllowed, danceCueAllowed (HUM_DANCE_ACTIONS = 8, DANCE_CUE_CAP = 2).
- Glue in game3.js: sfx.humTone — sine-led oscillator + triangle octave through a 900 Hz lowpass, soft 90 ms attack / exponential release, peak 0.06 on the sfx master bus. NO recorded hum asset, NO canned loop.
- Action timestamp seams (humNoteFoxAction): footstep seam beside sfx.step() in the bobPhase block, doJump (sfx.jump site), tryStrike (showSwing), tryChisel (entry), tryShapeStrike (showSwing), playNote (sfx.pluck site). humTick(now) rides the frame loop beside banterObserveTick.
- Gates: humGateAllowed requires banterLive (post-handover), started (!state.splash — menu/not-started silent), !state.dead, narration not speaking (narration.speakingId), and a Fox action within the settle window (2× median spacing). When actions stop, the phrase settles silent after that tail.
- The line: BEAT-dance + BEAT_LINES entry verbatim "dance. music.", fired via playBeat("BEAT-dance") + toast from inside humTick under danceCueAllowed: once per continuous episode at/after 8 accompanied actions, at most 2 per session; counter `danceCuesShown` module-level, NEVER persisted (pin-asserted by source scan).

## Take
- beat-dance.mp3 via /opt/hatch/bin/tts on this VM, Voice 1 `avocado_v2:vdc_11859`, speed 100, MP3, script verbatim "dance. music."
- 1.80 s, 33,342 B, sha256 e9563d2cbb073e9247160159bdb1ccc35ca6c6afede6dac792b4155f25f61152
- Placed in audio/narration-audio-joy/, MANIFEST row added, EXPECTED_BEATS extended — build assertion passed; beat embedded in Full and carried as Lite asset.

## Pins (23, all passing)
Beat ID + verbatim line; playBeat fire site inside humTick; synthesized hum voice (sine + lowpass); all action seams timestamp Fox; scale rooted at D; gate allows the humming case and refuses pre-handover / menu / death / narration-speaking / beyond-settle; delta coupling (~300 ms actions → 300 ms spacing; ~800 ms → 800 ms, >2× wider; clamped at 180/900 ends); start/stop (off with no actions, on after actions, settles off beyond tail); dance rule (refused before 8, allowed at 8, refused second-in-episode, refused beyond 2/session, cap = 2); counter module-level + never persisted; EXPECTED_BEATS includes BEAT-dance.

## Deviations from brief
1. Tree number demo106, not the expected demo105 — demo105 was already taken by the consumer worktree (see note above).
2. Nothing else. No staging, no stamp, no merge.
