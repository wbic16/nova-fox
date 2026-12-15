# Minion and enemy AAA audit

Live tree: `builds/demo369` (source of record: `world.js`, `game3.js`). Generated `index.html` is a build output and is not part of this delta.

The cast is eighteen kinds. The Captain is `guardian`. The Prince is `mesa`. The Bouncer is `bouncer`. The Honeybear is `surface`. The Whistler is `flicker`. The Small One is `smallone`. The rest are husk, bracehold, undercut, stratum, thicket, withe, bloom, reach, pale, pillar, moss, and the training wisp.

Channels already in the tree, and reused below: smell is `scentClassFor` / `SCENT_CLASSES` / `scentPadHz` (GROK-1B); shape is `shapeRecipe("monster:"+kind)` (GROK-1C, family BEAST); sound is `sfx.noise` and the class pad, with the flicker's whistle exemption kept.

## Ranked gaps (before any change)

1. **Attacks land on the tick they are chosen.** Lunge, spit, guard, brace, shadow-spit and roar resolve in `_fightTick` the moment `tickCount` reaches `nextActionTick`. Only the Captain's slam has a rear. A player cannot read a minion's strike before it connects. Highest fairness gap.
2. **No hit-stop.** A landed strike already flinches (`strikeFlinchPose`, 12 ticks), recoils, flashes heat, notches the silhouette and plays `sfx.monsterHurt`. The body never holds. Hits read as a tint.
3. **Death removes the mesh the same frame.** `alive` goes false, the mesh leaves `seen`, a scar block is the remains. No collapse.
4. **A lunge has no ground tell.** The Captain's slam ring appears when the slam lands, not while he rears. A minion lunge is a popup only when it misses.
5. **Contact already waits 350 ms and the body does not show it.** The dwell is the touch telegraph. It is invisible.
6. **The recovery window is a slight un-lean.** Row 95 eases the threat stance. The punish window is real and easy to miss.
7. **Brick-family silhouettes collapse at range.** Honeybear, Whistler, Captain, Prince, Bouncer, Small One and Long-ears read as themselves. Husk, bracehold, undercut, stratum, thicket, withe, bloom, reach, pale and moss are a dark brick plus a modest accent. Rewriting those branches fights mesh pins; not taken in this pass.
8. **Hunters share an aim cell.** No separation. A lateral nudge that fails `_monsterEnterable` is the WALL-WEDGE class. Not taken.
9. **Repertoires are permutations of lunge / spit / guard.** Identity is the body and the leading verb, not a new verb. A readable tell does more than a new action.
10. **The strike itself is one noise.** Spit is 1500 Hz for every kind. The class pad is not used at the blow.
11. **Spawn pacing is already fair.** Rises land 56–66 cells out, local cap 9, realm cap 32, and the mesh fades in. Low gap.
12. **Leash exists and does not show.** Familiar range, hard multiple 1.5, aggro ticks, drift home. The let-go is invisible.

## Iteration 1 — attack wind-up

**Change.** `monsterAttackTell` reads the already-scheduled next action during the last `ATTACK_TELL_TICKS` (2) fight-clock ticks before `nextActionTick`. Minimum interval stays 3, so the tell always ends on the tick before the blow. It writes no damage, position, or clock. The flicker keeps motion 0. The Captain coils at half, like his flinch.

The shape frame goes through `shapeRecipe`: TURN for lunge, spit, shadow-spit and roar (a rear, opposite the threat lean); FILL for guard and brace (the body spreads). The mesh applies that frame after the kind syncs. Smell: the kind's own `scentColorFor` flares on the materials, and yields while hit-heat owns emissive. Sound: one `sfx.noise` at `scentPadHz(scentClassFor(kind))` per scheduled action. The flicker does not take the pad.

**Before / after.** Every repertoire kind (surface, husk, flicker, bracehold, undercut, stratum, thicket, withe, bloom, reach, pale, pillar, mesa, moss, bouncer, smallone, guardian) now shows the next verb for 1300 ms before it lands. The wisp is unchanged (no repertoire). Damage ticks are unchanged.

**Tests.** `node test3.mjs`: 4426 passed, 77 failed. The 77 are missing historical baseline trees (`builds/demo280`, `demo324`, `demo329`, `demo368`, and the same class) which are not in this checkout; the new pins `PIN-ATELL-1`..`6` passed, and the world.js hash guards (P10, P9, PIN-GRAIN-10) pass with the marked tell stripped.

Harness `cdp_test3.mjs` on a rebuild of this tree: 208 passed, 4 failed, 118 not run. The four are the veer-probe carve trio (closest approach 1.175 against trigger 1.118, lateral pinned at 1.200) and the CDP timeout that truncated the straight probe. The unmodified stamped `index.html` fails the same three veer checks with the same 1.175 / 1.200 numbers. That is the recorded WALL-WEDGE / straight-probe class, not this delta.

**Ranked gaps after this pass.** Hit-stop, death collapse, lunge ground ring, invisible contact dwell, quiet recovery, generic strike noise, boss slam ring only on impact, leash not shown, brick silhouettes at range, no spacing. Items 7–8 stay deferred (mesh pins, WALL-WEDGE).

## Iteration 2 — hit-stop

**Change.** `hitStopActive` is a 72 ms hold, inside one 650 ms fight tick. `applyHitStop` runs after the flinch and the wind-up and freezes the mesh at the struck pose for that window, then lets interpolation catch up. It writes no position, velocity, or fight clock. The sim is not paused.

**Before / after.** Every kind that already takes `monsterHitAt` (the whole cast, including the wisp when it is struck and the Captain) now holds the struck pose for 72 ms. Damage, recoil impulse and the flinch timer are unchanged.

**Tests.** `node test3.mjs`: 4428 passed, 77 failed, the same missing-baseline set. `PIN-HSTOP-1` and `PIN-HSTOP-2` passed.

Harness on a rebuild: 333 passed, 4 failed, 0 not run. Three are the veer-probe WALL-WEDGE trio, identical to the unmodified index.html (closest 1.175, lat 1.200). The fourth, "crossing applies Ashfall's own palette", passed on the iteration-1 rebuild of this branch and on the unmodified index.html; hit-stop does not touch palettes. Recorded as a one-run harness flake.

**Ranked gaps after this pass.** Death collapse, lunge ground ring, invisible contact dwell, quiet recovery, generic strike noise, boss slam ring only on impact, leash not shown, brick silhouettes, no spacing.

## Iteration 3 — death collapse

**Change.** When `alive` flips false the mesh used to leave the same frame. `poseDeathCollapse` holds it for 640 ms and plays GROK-1C's SHRINK through `shapeRecipe` and `m6VoxelVerbFrame`, tilted as it shrinks, opacity falling with the scale. One class-pad note at half pitch, flicker exempt. The fight clock is not read. After the window the existing mesh cleanup removes it.

**Before / after.** Every kind that can die (the whole cast except a wisp that is never struck out — the wisp still collapses if it is) now shrinks out instead of popping. The scar block is unchanged.

**Tests.** `node test3.mjs`: 4430 passed, 77 failed, the same missing-baseline set. `PIN-DCOLL-1` and `PIN-DCOLL-2` passed.

Harness: 208 passed, 4 failed, 118 not run. The four are the veer-probe WALL-WEDGE trio (closest 1.175, lat 1.200) and the CDP timeout that truncates the straight probe — the same set as the unmodified index.html and as iteration 1. No new failure name.

**Ranked gaps after this pass.** Lunge ground ring, invisible contact dwell, quiet recovery, generic strike sound, boss slam ring only on impact, leash not shown, brick silhouettes, no spacing.

## Iteration 4 — strike ring on the ground

**Change.** During a lunge, spit or shadow-spit tell, a ring at the feet wears `scentColorFor` and grows with the tell fraction. Guard and roar do not get one: the body is their read. The ring hides when the tell ends. No sim write.

**Before / after.** A closing lunge or spit is now a ring in that kind's colour for the 1300 ms before it lands, including the flicker, whose body stays still. The Captain's shadow-spit gets the same ring. Guard, brace and roar stay body-only.

**Tests.** `node test3.mjs`: 4431 passed, 77 failed, the same missing-baseline set. `PIN-ATELL-7` passed.

Harness: 208 passed, 4 failed, 118 not run. Same veer-probe WALL-WEDGE trio and the same CDP timeout as the unmodified build. No new failure name.

**Ranked gaps after this pass.** Invisible contact dwell, quiet recovery, generic strike sound, boss slam ring only on impact, leash not shown, brick silhouettes, no spacing.

## Iteration 5 — the contact dwell shows

**Change.** Contact already waits 350 ms. `contactDwellFrame` fills a TURN rear across that same window, through `shapeRecipe`. The flicker stays still. The Captain rears at half. `checkMonsterContact` still gates on the literal `< 350`. No position write.

**Before / after.** A monster standing in the fox's front now rears through the dwell before the touch can land. Stepping out still cancels the dwell, and the rear with it.

**Tests.** `node test3.mjs`: 4433 passed, 77 failed, the same missing-baseline set. `PIN-CDWELL-1` and `PIN-CDWELL-2` passed.

Harness: 207 passed, 5 failed, 118 not run. Three are the veer-probe WALL-WEDGE trio and one is the CDP timeout that truncates the straight probe, both matching the unmodified index.html. The fifth, "G again is refused", also failed on the unmodified index.html in the baseline run. No new failure name.

**Ranked gaps after this pass.** Quiet recovery, generic strike sound, boss slam ring only on impact, leash not shown, brick silhouettes, no spacing.

## Iteration 6 — the recovery window drops

**Change.** The shipped ease (lean given back, crouch halved) stays byte-for-byte. After it, `recoverySpentFrame` adds a further drop through `shapeRecipe` FILL, strongest while the window is full. The flicker is skipped. The Captain drops at half.

**Before / after.** A missed lunge's punish window now reads as a body that has spent itself, not only a slightly straighter stance. Timing of the next action is unchanged.

**Tests.** `node test3.mjs`: 4460 passed, 80 failed. The three extra failures against the pre-rebase count are the new row 13/35/62 baseline checks (`demo368` is not in this checkout). `PIN-RSPENT-1` and `PIN-RSPENT-2` passed. Rebased onto exo at `NF_SHIP_EE:4208` before this iteration.

Harness: 208 passed, 4 failed, 118 not run. Same veer-probe WALL-WEDGE trio and CDP timeout as the unmodified build. No new failure name.

**Ranked gaps after this pass.** Generic strike sound, boss slam ring only on impact, leash not shown, brick silhouettes, no spacing.

## Iteration 7 — the Captain's slam ring during the rear

**Change.** The shipped slam ring, sound and hurt stay on `slamTick`. While `boss.state` is `telegraph`, the same ring stands under him and grows with the rear. That branch calls neither `sfx.slam` nor `hurtPlayer`.

**Before / after.** The Captain's slam was a ring at the moment of impact. The ring now reads during the rear, then the shipped impact takes over.

**Tests.** `node test3.mjs`: 4461 passed, 80 failed, the same missing-baseline set. `PIN-SLAMTELL-1` passed.

Harness: 207 passed, 5 failed, 118 not run. The veer-probe WALL-WEDGE trio, the CDP timeout, and "G again is refused" — the last also failed on the unmodified index.html. No new failure name.

**Ranked gaps after this pass.** Generic strike sound, leash not shown, brick silhouettes, no spacing, stalker pause not visible.

## Iteration 8 — a different envelope for each verb

**Change.** The tell note still uses `scentPadHz(scentClassFor(kind))`. The envelope now depends on the verb: a lunge and a shadow-spit snap (decay 0.08), a spit gathers (0.28), a roar opens (0.22), a guard or brace settles (0.42). The flicker still takes no pad.

**Before / after.** Kinds that share a scent class still share a pitch, and a lunge no longer sounds like a guard. Damage timing is unchanged.

**Tests.** `node test3.mjs`: 4462 passed, 80 failed, the same missing-baseline set. `PIN-ATELL-8` passed.

Harness: 208 passed, 4 failed, 118 not run. Same veer-probe WALL-WEDGE trio and CDP timeout as the unmodified build. No new failure name.

**Ranked gaps after this pass.** Leash not shown, brick silhouettes at range, no spacing, stalker pause not visible.

## Iteration 9 — the leash cools

**Change.** `leashCoolFrac` reads `beyondTicks` against the shipped `DISENGAGE_TICKS` (10). Across that count the emissive pulls back toward the resting material. No position write, and the disengage rule is untouched.

**Before / after.** A monster the fox is outrunning now fades its scent before it lets go, instead of hunting at full colour until the latch drops.

**Tests.** `node test3.mjs`: 4464 passed, 80 failed, the same missing-baseline set. `PIN-LEASH-1` and `PIN-LEASH-2` passed.

Harness, this time to the end: 334 passed, 3 failed, 0 not run. The three are the veer-probe WALL-WEDGE checks (closest 1.175, lat 1.200), identical to the unmodified index.html. The straight probe passed. No new failure name.

**Ranked gaps after this pass.** Stalker pause not visible, brick silhouettes at range, no spacing.

## Iteration 10 — a stalker's pause crouches

**Change.** A stalker's planted pause (`stalkPauseTicks`, three ticks, pace already 0) now crouches the mesh to 0.84. The flicker stays still. The pause still only sets pace; this writes no position.

**Before / after.** A stalker that plants in the mid band now reads as planted. A hunter, who never takes that pause, does not crouch for it.

**Tests.** `node test3.mjs`: 4465 passed, 80 failed, the same missing-baseline set. `PIN-STALK-1` passed.

Harness: 208 passed, 4 failed, 118 not run. Same veer-probe WALL-WEDGE trio (closest 1.175, lat 1.200) and the CDP timeout that truncates the straight probe. Both match the unmodified index.html. No new failure name. Iteration 9's longer run (334 passed, 3 failed, 0 not run) is the clean full pass of the same tree: only the veer wedge, straight probe green.

## Remaining gaps

1. **Brick-family silhouettes still collapse at range.** Husk, bracehold, undercut, stratum, thicket, withe, bloom, reach, pale and moss are a dark brick plus an accent. Honeybear, Whistler, Captain, Prince, Bouncer, Small One and Long-ears already read as themselves. Rewriting the brick branches fights the mesh-builder pins. Not taken.
2. **No spacing and no flanking.** Hunters still share an aim cell. A lateral nudge that fails the enterable check is the WALL-WEDGE class the gates already record. Not taken.
3. **Repertoires are still permutations of lunge, spit and guard.** The wind-up, the ring and the envelope make the current verb readable. A new verb would move pinned action sequences.
4. **The veer-probe WALL-WEDGE is pre-existing.** Closest approach 1.175 against trigger 1.118, lateral pinned at 1.200, on this branch and on the unmodified stamped `index.html`. This work does not touch portal carving.
