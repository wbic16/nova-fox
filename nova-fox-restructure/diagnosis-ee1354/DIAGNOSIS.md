# EE 1354 PRODUCER DIAGNOSIS — Jenkins #54 (consumer EE 1352)

Root discovery (applies to both questions): Jenkins #54 did NOT test f8edfcd.
Runner /var/lib/jenkins/nova-fox-e2e-runner.sh sets TREE_DIR="/home/wbic16/nf-repo/${TREE}"
(game AND harness both from ~/nf-repo). ~/nf-repo HEAD = bb9ee49 (reflog: last move
2026-11-28 11:08 CST), behind origin/exo by exactly the 12 landed commits. The unit
gate ran in the pristine f8edfcd worktree (1266/0); the e2e gate ran bb9ee49.
Adapted harness on disk: /tmp/nf-e2e-54/harness.mjs (old refusal text at :645-648,
no "window stands open" checks). Harness #53 vs #54: byte-identical (diff clean).

## (a) feedback #24 "landed hit sounds the contact noise" — noises 0 -> 0
Verdict: HARNESS/PACING ARTIFACT (flake on identical code); landed-leg regression EXCLUDED.
- Same tree (bb9ee49) + identical harness passed #49-#53, failed #54.
- Test (cdp_test3.mjs:948-976 at f8edfcd; same at bb9ee49): teleport onto distant
  surface monster, key("1") to unlock audio, snapshot contactNoises + hp, waitFor
  hp drop (30 s), then INSTANTLY require contactNoises > before (no poll).
- Game path is synchronous when a dwell-contact lands: game3.js contact loop
  (bb9ee49 :5360-5399) hurtPlayer() -> if hp<before && kind!=guardian ->
  sfx.contactNoise() (def :471-474: early return only if !ctx||muted; ctx=running
  logged, no mute leg precedes this check). Dwell telegraph 350 ms.
- Conflation: HP also drops via hurtPlayer callers that NEVER call contactNoise —
  monster spit/lunge action events (game3.js:5303) and fall damage (:5046).
  hurtPlayer sets invulnUntil=+1200 ms, so an action-hit can also make the
  subsequent dwell-contact a no-damage/no-noise attempt. Harness logs no damage
  source, so which alternate path fired in #54 is NOT established.
- No landed leg touches the path: diff bb9ee49..f8edfcd game3.js grep for
  sfx/audio/noise/contact/hurt = only portrait comment + collect menu panel list;
  contactNoise site identical (f8edfcd game3.js:5744).

## (b) F-1/F-2 correction legs 1,2,4 — correction:false
Verdict: HARNESS/TREE MISMATCH (consumer procedure), NOT game code, NOT window expiry.
- 7f7f1ec re-pin (cdp_test3.mjs only, +54/-12): adds loud precondition
  "F-2 correction: the window stands open..." and re-pins second G / second touch
  tap to expect CORRECTION (waitFor gravDir===1, allowed false, correction false
  AFTER, known>=2, #comms includes "Correction"); third G is the refused leg
  (warp shown===2). NONE of these lines appear in #54's console; the adapted
  harness on disk is the pre-re-pin version.
- Game behaved per the F-2 contract under the old harness: evidence dir:1
  (down restored; old check demanded -1), known:2 (G leg; correction line
  appended), known:5 (touch leg), allowed:false. Old demo18 leg demanded warp
  shown===1; a correction is a real inversion (showGravityWarp + "Correction —"
  toast, game3.js f8edfcd :7718ff / bb9ee49 :7324) -> shown=2 -> fail.
- correction:false in the evidence is the POST-correction state, by design:
  world.js gravityCorrection() requires mineToday===1; after the correction
  record mineToday=2 -> null. GRAVITY_CORRECTION_MS=120000 (world.js).
  Expiry hypothesis excluded: the correction demonstrably fired in both legs
  (dir restored + known incremented) inside the window.

## Recommended next producer/consumer steps
1. Consumer procedure fix BEFORE any re-trigger: fast-forward ~/nf-repo to
   origin/exo (f8edfcd) (or point the runner at the pristine worktree), and
   verify the adapted harness contains "window stands open" before accepting
   a run's verdict. Then a fresh consumer window re-runs the gates.
2. #24 harness hardening (producer, harness only — no game code): attribute the
   HP drop to the dwell-contact (poll/waitFor contactNoises with a timeout
   instead of an instantaneous read; guard against spit/lunge/fall drops —
   e.g. snapshot after teleport settle and require the noise within the
   invuln window of the observed drop, or log the damage source).
3. No F-1/F-2 game-code or re-pin change: 7f7f1ec is sound; unit pins for
   gravityCorrection (test3.mjs F-2 block) passed in the 1266/0 gate.
