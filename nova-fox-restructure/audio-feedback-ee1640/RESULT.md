# Audio feedback pass — RESULT (EE 1641–1642)

Will (EE ~1660, verbatim): "audio feedback is our main improvement
for go-live - hops and interactions feel genuine." The sentence was
also the go for the character-audio wiring leg (F-GAME-34..39).

## Deliverables

- **Producer branch `ee1641-audio-feedback`** on wbic16/nova-fox,
  base exo `c443d5c`, tree `builds/demo146` (from demo142):
  commit `7aad4db` (the pass) + `295907c` (the landing-sequence
  fix the played verification caught). **Merge-ready. NOT staged,
  NOT stamped, NOT installed** — producer discipline; the consumer
  ships it under its own sequencing and Jenkins e2e gate.
- **Design:** design.6duml chapter 10 (`word audiofeedback
  1.2.10/1.1`) + Appendix G; working copy
  `~/workspace/nova-fox/AUDIO-FEEDBACK-DESIGN.md`; docs repo commit
  `14bf7d6`.
- **Fixtures first:** F-GAME-106..109 inscribed in
  ACCEPTANCE-FIXTURES.md (EE 1641) before the build.
- **Unit:** 2279/0 (base demo142, measured this pass) →
  **2301/0** (+22 pins). Build fail-closed on the character set:
  build3.py verifies all 18 OGG sha256 against the set's
  MANIFEST.md and raises SystemExit on any drift.

## Coverage — before → after (audit at demo142 code)

| Verb | Before | After |
|---|---|---|
| Hop liftoff | one fixed 300 Hz slide | profiled: pitch rises with takeoff speed, sequence-stepped (audiofx.hopLiftProfile) |
| Hop landing | fixed noise, ONLY past impact 9 — ordinary hops mute | EVERY landing sounds; surface-priced thump/noise/peak; dance landings ×0.55 on Joy's pentatonic |
| Steps | two fixed noise bands alternating | surface/step profile family + fox-step asset at profiled playbackRate |
| Swing / strike hit | fixed 2000 / 1400 Hz | per-instance profile steps around the shipped voices |
| Monster hurt | per-kind procedural voices only | kind's MANIFEST hurt asset augments at both strike sites (kind pitches untouched) |
| Player hurt | 140 Hz saw synth | fox-hurt asset augments |
| Monster death | procedural | unchanged (no death asset exists in the set) |
| Pulse send | **SILENT** (receiver-only chime) | sfx.pulse() inside the same cooldown gate (F-GAME-107) |
| Homecoming meeting | **SILENT** | sfx.meet() pitched from the traveler's registry id (F-GAME-109) |
| Board / ideas / realms | **SILENT** | sfx.panel(show) tick pair (F-GAME-108) |
| Sign-in card | **SILENT** | chime on confirm, sfx.refuse() on refusal, panel tick on dismiss (F-GAME-108) |
| Character motifs/idles/calls | set existed only on disk | wired per CHARACTER-AUDIO-DESIGN §4 (see below) |
| Portal tune/cross, pickup, sand melt/shape, door | procedural, sounding | unchanged this pass |
| Glass set | **no such verb exists** | still none — sound designed in advance (design §3.4), waits for XS-3/XS-5 |
| Quest offer/complete | narration beats only | unchanged by design decision (design §3.4) |
| Joy's hum | shipped (F-GAME-87/92) | unchanged — it is the model the profiles generalize |

## Played verification (real client, not the producer's say-so)

Driver: `verify-client.mjs` + `verify-hurt.mjs` in this directory —
headless Chromium (this VM) playing the built tree's exact bytes
(CDP Fetch interception; the hub has no browser), input through
`Input.dispatchKeyEvent` (the game's real input path), evidence
read from the game's own probes (`audioFxState`, `charAudioState`,
`sfxStats`, `mpState`). Three sessions; run outputs
`verify-run1/2/3.out` here.

**Fired in play, probe-proven:**
- Character set decodes **18/18** in the client.
- Hop liftoffs sound, profiled (327 Hz / 300 Hz across sessions).
- **Landings sound on ordinary hops and vary**: after the fix,
  landHzLog [154, 154, 148, 154, 148, 142, 148, 148, 154, 142,
  142] — three distinct stamps. (Before the fix: [142 ×9] — the
  verification caught the landing profile sequenced by the dance
  beat counter, 0 outside a dance; fixed in `295907c`, pin added.)
- **Pulse send sounds** (sfxStats.pulseBeats ≥ 1) and was sent
  (mpState.pulsesSent ≥ 1). F-GAME-107's played leg.
- **Board opens/closes with panel ticks** (panels counter +2,
  display block). F-GAME-108's board leg.
- **fox-hurt asset fires**: mpHurt hp 20 → 19 → 18, count 1 → 2
  (the ward's intro leg had to expire first — isWarded() holds
  hurt for introUntil + 1000 ms; diagnosed from code, waited out).
- **joy-motif** loops while the guide panel stands; **joy-idle**
  fires while Joy is present and quiet; **glimmer-motif** and
  **keeper-motif** played under monster intro cards.

**Attempted, not established in play — named, not smoothed:**
- **Steps / fox-step asset**: no steps fired. Pointer lock never
  engaged in the headless client (`pointerLockElement` null after
  a real canvas click) and shipped movement never started; the
  step leg rests on its unit pins until a lock-capable client (or
  the consumer's Jenkins e2e) walks it.
- **Strike → monster hurt assets**: no strike landed in-session
  (intro holds freeze input; facing in a headless client). Both
  strike sites carry the wiring pins; the harness pattern proves
  the call shape. Not played-verified.
- **fox-motif**: did not fire. Its window is narrow by
  construction — the first gesture both unlocks audio and
  dismisses the splash, and the motif starts only if the splash
  still stands when decode completes. The sign-in-card dwell is
  that window (a click into the card unlocks without dismissing);
  a played check on the sign-in path settles it.
- **joy-call**: the speaking-edge leg is pinned; no narration
  beat spoke in these sessions.
- **Dance-priced landings**: not established — the hum's dance
  cue needs a denser action episode than the slow headless
  client formed; 148 Hz readings are the earth base, ambiguous.
  The profile leg is unit-pinned (quieter + pentatonic).
- **Homecoming meeting sound**: needs gateway collection rows;
  harness-verified with the real meetProfile. Not played.
- **Portal crossing**: not walked in-session; its sounds are the
  unchanged shipped voices.

## Still silent, by name

- **Glass set** — the verb does not exist in shipped code
  (XS-3/XS-5 open). No sound was invented for an absent verb.
- **Quest giver offer/complete** — narration beats only, by the
  design's recorded decision (a giver chime would double the
  giver's voice; invention, not wiring).
- Everything else on the audit's silent list (pulse send,
  meeting, panels, sign-in card, all 18 character sounds) now
  sounds in code and is pinned; the played column above says
  honestly which of those the client session heard.

## Fixtures state after this pass

- F-GAME-34..39: wiring BUILT on the branch; played legs partial
  (above). They close on Will's played verdict on an installed
  carrying build, as always.
- F-GAME-106: built; core legs played-verified (landings sound +
  vary; liftoff profiled); dance + step legs pinned, played
  verification named above.
- F-GAME-107: built; played-verified in-session.
- F-GAME-108: built; board leg played-verified; card legs pinned
  (the card in this tree is the F-GAME-98-broken one — the sounds
  ride whichever dialog the consumer's tree carries).
- F-GAME-109: built; harness-verified; played leg awaits a
  gateway-backed session.
