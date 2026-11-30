# MR — Nova Fox AUDIO FEEDBACK: the go-live improvement (EE 1641)

- **Item:** Audio feedback pass — Will (EE ~1660, verbatim): "audio
  feedback is our main improvement for go-live - hops and interactions
  feel genuine." The sentence is also the go for the character-audio
  wiring leg (F-GAME-34..39). Design: design.6duml chapter 10
  (1.2.10/1.1) + Appendix G; working copy AUDIO-FEEDBACK-DESIGN.md in
  the docs repo. Fixtures F-GAME-106..109 inscribed BEFORE the build
  (ACCEPTANCE-FIXTURES.md, EE 1641).
- **Base:** exo `c443d5c` (fresh repo). Tree: `builds/demo146` copied
  from demo142 via copy-tree.sh (rule 6 clean: the worktree carries
  only `audio/character/` + `builds/demo146/` as new paths; generated
  `assets/1630/` ignored + untracked, build git-guard green).
- **Branch / worktree:** `ee1641-audio-feedback` in ~/nf-audio-wt (hub).
- **Producer stance:** merge-ready delta only. NOT staged, NOT
  stamped (NF_SHIP_EE token untouched — the tree still carries its
  base stamp 1630), NOT installed. No Jenkins e2e run — that is the
  consumer's gate. The consumer re-lands under its own sequencing;
  demo146's number is clear of demo143/144/145.

## Unit

- Before: **2279 passed, 0 failed** (base demo142, built + run in
  ~/nf-cadence-wt this pass, EE 1642).
- After: **2301 passed, 0 failed** (`python3 build3.py --lite` exit 0;
  `node test3.mjs`, builds/demo146, hub-side) — +22 pins, all
  `afx:`/`char wiring:`/`char build:`.
- Second commit (EE 1642): the played verification caught the
  landing profile sequenced by `afxDanceBeats` — 0 outside a dance,
  so every ordinary landing stamped the same 142 Hz. Landings now
  sequence by their own counter (`++afxLandSeq`); the dance leg
  keeps the beat count. Pin added; played re-verification shows
  varied landings (see the pass RESULT.md).
- Re-pins (4, each named): the F-GAME-87 seam pin (step/jump seams
  now call the profiled voices; humNoteFoxAction still fires at both
  seams verbatim) · the mp parts pin and MW-1 pin (PART_NAMES and the
  game-part line grew by the audiofx part / char_js, by design) ·
  the collect test harness gains the two names collectMeet now
  legitimately calls (real meetProfile imported; sfx stubbed — the
  harness judges posts and beats, not sound).
- Build fail-closed proof: build3.py verifies all 18 character OGGs'
  sha256 against the set's MANIFEST.md and raises SystemExit on any
  mismatch/missing row/missing set.

## What was built

- **New pure module `builds/demo146/audiofx.js`** (collectibles.js
  discipline; build3 part "audiofx", PART_NAMES extended): the hum
  engine's method generalized — deterministic profiles derived from
  each action's own parameters. surfaceClassFromBlock · hopLiftProfile
  (pitch rises with takeoff speed, sequence-stepped) · hopLandProfile
  (EVERY landing sounds — the impact-9 gate is gone; surface prices
  thump/noise/peak; dance landings ×0.55 on Joy's D pentatonic) ·
  stepProfile · swingProfile · hitProfile · meetProfile (pitched from
  the met character's registry id).
- **The 18-sound character set wired (F-GAME-34..39):** OGGs +
  MANIFEST.md into repo `audio/character/` (byte-identical to the hub
  set; 18/18 sha256 verified at copy time and at every build).
  build3.py mirrors the music leg → `assets/<EE>/character/` +
  CHAR_AUDIO_MANIFEST. game3.js charAudio: fetch+decode on the sfx
  context, playback on sfx.master, motifs/idles duck under narration.
  Triggers per CHARACTER-AUDIO-DESIGN §4: fox-motif on the splash
  (stops at dismiss), joy-motif while the guide panel stands,
  kind motifs under startIntro cards; hurt assets augment both
  strike sites (wisp/glimmer/keeper/husk) and the fox's own hurt;
  joy-call on the narration speaking edge, joy-idle only while Joy
  is present, quiet, and post-splash; keeper-call on the roar and
  the morph seam (Heart-Bared rides it), glimmer-call on morphs;
  wisp-idle/husk-idle near and unfought, 4 s poll; fox-step asset
  with profiled playbackRate, synth step as the not-loaded path.
  The husk has no call — none exists, none is wired.
- **The silent verbs sound (F-GAME-106..109):** pulse SEND gains
  sfx.pulse() inside its existing cooldown gate (the receiver's
  chime is untouched) · collectMeet gains sfx.meet() from
  meetProfile · toggleBoard/toggleIdeas/toggleRealms gain
  sfx.panel(show) · the sign-in card answers in-card (chime on
  gateway confirm, sfx.refuse() on refusal, panel tick on dismiss).
  sfx.stats gains pulseBeats / meets / panels counters; NOVA_FOX3
  gains audioFxState() and charAudioState() probes — the played
  verification reads fired-evidence, not intent.
- **Not built, named:** glass set — no such verb exists in shipped
  code (XS-3/XS-5 open); its sound is designed in advance in
  AUDIO-FEEDBACK-DESIGN §3.4 and waits for the verb. Quest
  offer/complete keep their narration beats (no giver chime —
  doubling the giver's voice is invention). The dance emote itself
  remains the unlanded ee1637-dance-emote delta; this pass prices
  dance LANDINGS through the hum's dance-cue window, which is the
  dance that exists in this tree.

## Verification

- Unit 2300/0 (above). Played verification: a real-client session
  on the built tree by a non-producer driver (CDP, the game's own
  input path) — hops ×5, steps, pulse, board, hurt — reading
  audioFxState/charAudioState/sfxStats. Results in the pass record:
  ~/workspace/nova-fox-restructure/audio-feedback-ee1640/RESULT.md.
  Verbs the session could not reach (a Homecoming meeting needs
  gateway rows; a rift crossing needs a walked ring) are named
  there as not played-verified, not smoothed.
