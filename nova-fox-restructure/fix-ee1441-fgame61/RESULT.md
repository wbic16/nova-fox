# F-GAME-61 — the Hall boss fight is a real challenge — RESULT

Built EE 1443–1444, hub-side (aletheia-core), worktree ~/nf-ee1427,
branch `ee1427-fixes`, parent f5511e3 (F-GAME-60).
Commit: **d28ccb5** (one commit, NOT pushed).
Tree: builds/demo88 only. Nothing staged, NF_SHIP_EE untouched
(still exactly the shipped `NF_SHIP_EE:1440` tokens), awsbox and
~/nf-identity-build untouched, no demo87 tree touched.

Fixture F-GAME-61 STAYS OPEN: its bar is Will's played verdict.
This build tunes to the recon-PROPOSED measurable proxy (fixture
F-GAME-61, recon EE 1440 — a proposal, not Will's ruling).

## Reference play pattern (verbatim definition used by the sim)

The fox carries the Star Lance; he stands at slam reach (an
adjacent cell to the guardian) for the whole fight and does not
dodge; he releases exactly ONE charged strike per exposure
window — the charge built during the preceding telegraph/slam
(CHARGE_MS ≈ one tick at the code's calibration; the taught
pattern is read-the-tell, then release — chaining multiple
charged releases inside one window is outside this reference
pattern); he uses no healing items. Strikes resolve through the
real guardianStrikeDamage + strikeMonster path; fox damage is
counted from the real offense (slam hits per game3's rule in
stepGuardianSlam: a new slamTick with the fox within 1 cell of
slamCell and low enough — he stands on the hall floor — deals
monsterActionDamage(g, 4), whose guardian value is 4 + fight
stage; shadow-spit hits per _fightTick's real range/arc
resolution, read off its fight events). TTK is counted from the
tick the guardian wakes (guard → stalk) to the tick the killing
strike lands.

Sim implementation: the suite's existing guardian-pin idiom
(new Subspace, getScroll nova 0,0, monsters cleared, guardian
spawned at (27,19)); the fox cell is fixed at (26,19), adjacent
west of the guardian's post; sub.tick drives the real wheel and
fight clock. The sim is deterministic: two runs agree exactly
(asserted by the pin; no averaging anywhere).

## Measurements (probe-fgame61.mjs / probe-current.out, probe-tuned.out)

- CURRENT numbers (hp 6, phases 4/2): **TTK 11 ticks, damage
  taken 6 HP, 2 charged strikes.** The proxy fails on TTK
  (11 < 60); damage already passes (6 ≥ 4). This is the item's
  baseline evidence.
- TUNED numbers (hp 30, phases 20/10): **TTK 65 ticks, damage
  taken 47 HP, 10 charged strikes.** Proxy met on both terms.

## Parameter change (smallest that meets the proxy)

- world.js spawn ternary, guardian term only: **hp 6 → 30**.
- world.js guardianPhase thresholds, kept at the same hp
  fractions (the thirds): **phase 2 at hp ≤ 4 → ≤ 20; phase 3
  at hp ≤ 2 → ≤ 10.**
- Nothing else moved: telegraph/exposure ticks, spit damage,
  slam damage, CHARGE_MS, fight-stage thresholds all untouched —
  hp alone met the proxy, so no other lever was justified.

Candidate sweep (probe against faithful world.js copies with
thirds-scaled thresholds; search-hp.out): hp 9→TTK 17, 12→24,
15→32, 18→38, 21→45, 24→52, 27→58 (fails), **30→65 (passes)**,
damage ≥ 37 from hp 27 up. hp 28 and 29 were also probed
(search-hp-28-29.out) and pass under *rounded* thirds
(28/(9,18)→65, 28/(10,19)→63, 29/(9,19)→65, 29/(10,20)→69),
but at 28/29 the phase thresholds cannot sit exactly on the
thirds; hp 30 is the smallest hp at which the thresholds are
exactly the thirds (20/10) AND the proxy passes. That is the
value shipped.

## Comment updates in world.js (old strike-count statements)

1. Spawn comment (EE 1037 block): the original three lines
   ("the Shadow takes SIX true strikes now — but see the gate
   below: most strikes are not true. The number is not the
   difficulty; the shuttered Heart is.") are KEPT, and an
   F-GAME-61 block is appended directly under them recording
   the deepening (hp 30, ten charged Lance strikes on the
   exposed Heart, phases still at the thirds 20/10) — the SIX
   line now reads as history with its successor named, not as
   a live claim.
2. guardianPhase comment: "phase 1 unwounded-ish (hp 5–6),
   phase 2 at hp <= 4, phase 3 at hp <= 2" → "phase 1
   unwounded-ish (hp 21–30), phase 2 at hp <= 20, phase 3 at
   hp <= 10", plus a line noting the thresholds are the
   thirds of its depth (hp 30).
No other code comment states the old count (searched world.js
and game3.js; game3.js untouched).

## Re-pins in test3.mjs (each named; no silent re-pins)

1. Raw-strike count pin (EE 1037 block): "guardian holds
   through five strikes" / "guardian falls to the sixth" →
   "guardian holds through twenty-nine strikes" (hp === 1
   after 29 raw strikeMonster calls) / "guardian falls to the
   thirtieth". Reason: raw strikeMonster damage is 1/hit, so
   the count is the hp value itself (6 → 30).
2. "the Shadow wakes with 6 hp and a shuttered heart (gate 0)"
   → 30 hp, same gate assertion. Reason: spawn hp changed.
3. "phases follow the heart's depth (6/4/2)" → "the thirds of
   30 (30/20/10)", now also pinning the boundary cells 21
   (phase 1) and 11 (phase 2). Reason: thresholds scaled to
   the thirds of the new hp.
4. P-3 stats pin: "guardian 6" → "guardian 30 per F-GAME-61",
   value 6 → 30. Reason: spawn hp changed; surface/wisp terms
   unedited.
All other pins pass unedited.

## New pin (test3.mjs, F-GAME-61 section, +3 checks)

- sim determinism (two runs agree exactly),
- TTK ≥ 60 under the reference pattern (measured 65),
- fox damage taken ≥ 4 before the kill (measured 47).
The pin's comment cites the proposal (fixture F-GAME-61,
recon EE 1440), states the pattern definition verbatim, and
states the fixture stays open on Will's played verdict.

## Gates

- `node --check world.js`: clean. game3.js untouched.
- Unit suite (demo88, `node test3.mjs`): **1512 passed,
  0 failed** (baseline 1509/0 + 3 new F-GAME-61 pins; re-pins
  are count-neutral). Full output: test3-fgame61.out.
- Footprint: builds/demo88/world.js (+9/−5 net lines region)
  and builds/demo88/test3.mjs — 2 files, 103 insertions,
  18 deletions. Probe scripts were run from the tree and
  removed before commit; git status clean after commit.

## Deviations

- One judgment call, recorded above: hp 30 chosen over 28/29
  (which pass under rounded thirds) because 30 is the
  smallest hp whose phase thresholds are exactly the thirds,
  per the brief's thirds instruction. No other deviations.
