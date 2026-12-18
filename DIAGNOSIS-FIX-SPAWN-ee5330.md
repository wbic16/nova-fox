# DIAGNOSIS — FIX-SPAWN (EE 5330) · F-GAME-147 "way too busy at the spawn point"

Producer: claude-rock-mountain · branch `ee5330-fix-spawn` · base exo c0c98018 · tree builds/demo369
Will (verbatim, 2026-12-16 21:28 CST, playtest of the live EE 5114 build): "way too busy at the spawn point"

**Verdict claimed: none.** F-GAME-147 closes only on Will's played verdict on a build that carries this change. This item is the change.

## The spawn

The fox spawns in Nova Prime at block (8,8): `ARRIVAL.nova` (world.js) and game3.js:173. That is cell (4,4) of scroll (0,0).

## The crowd, as found in the tree

I surveyed everything placed, spawned or triggered near the spawn at boot. The table gives distances from the spawn point (8.5, 8.5); "Cheb" is the Chebyshev distance in blocks from (8,8).

| Member | Where (pristine exo) | Cheb | Dist. | What it does at spawn |
|---|---|---|---|---|
| Small Sword (pickup) | world.js `ITEM_SPOTS.sword` (11,10) | 3 | 3.6 | bobs and spins; M6 motif sound (reveal range 12) |
| Claude (quest giver) | questgivers.js (4,8) | 4 | 4.0 | one step west puts the fox in offer range; the quest auto-accepts with beat, voice and toast |
| Emi (quest giver) | questgivers.js (8,12) | 4 | 4.0 | same; one step south |
| Status board (stone screen) | game3.js `buildIntroScreen` (4,11) | 4 | 5.0 | clickable within 7 |
| Telling door (frame, glow, PointLight 14/11, plaque) | game3.js `buildTellingDoor` (13,10) | 5 | 5.4 | hover line under 7; toast under 3.4; ideas panel opens under 2.3 |
| The Bard (quest giver) | questgivers.js (13,10), on the door's cell | 5 | 5.4 | offers within 3.2 |
| Penelope (quest giver) | questgivers.js (13,12) | 5 | 6.4 | offers within 3.2 |
| Star Lance (pickup) | world.js `ITEM_SPOTS.lance` (15,12) | 7 | 8.1 | bobs; M6 motif sound |

So 4 givers, 2 pickups and 2 lit fixtures, eight standing things in all, sat inside a 7-block square around the spawn.

Already clear, and not changed here:
- Every hunting monster is kept 24 cells (48 blocks) out by world.js's Nova placement clearing (F-GAME-43). The nearest this seed is about 50 blocks away.
- Seren (18,8) stands at Cheb 10.
- The training wisp (cell (9,6), 12.1 blocks) never moves or hurts. It is the strike-practice meadow.
- Muffins, gummies, Homecoming characters, boulders and standing stones are all already held outside a Cheb 7 / 2..14 clearing.

**The rule the crowd broke was already written down.** questgivers.js says givers stand "clear of the Arrival pad (the Homecoming clearing rule: Chebyshev distance from (8,8) > 7)". Four Nova givers stood inside it. Muffins, gummies and Homecoming characters keep the same Cheb 7 clearing.

## Calm radius (DERIVED)

`ARRIVAL_CALM_CHEB = 7`, Chebyshev, in blocks around the realm's Arrival. **DERIVED:** it is the code's own standing Arrival clearing (`muffinSpotsFor`, `gummySpotsFor`, Homecoming placement, the written giver rule). No new number was introduced. It is exported from world.js with `arrivalCalmClear(realmId, bx, bz)`.

## Where each member went (moved, none removed)

| Member | Was | Now | Cheb | Why there |
|---|---|---|---|---|
| Claude | (4,8) | (-3,8) | 11 | west, still in the status board's column, board 3 cells south |
| Status board | (4,11) | (-3,11) | 11 | west, moved with Claude; still turns to face Arrival |
| Telling door | (13,10) | (14,-1) | 9 | north-east; still turns to face Arrival |
| The Bard | (13,10) | (14,-1) | 9 | still on the door's own cell |
| Penelope | (13,12) | (16,-1) | 9 | two cells beside the door, off the south-west face the fox approaches |
| Emi | (8,12) | (8,19) | 11 | still south of the pad, at the crossing |
| Small Sword | (11,10) | (17,15) | 9 | on the worn Arrival → shaft path, the first thing found along it; still inside the M6 reveal range (11.4 < 12) |
| Star Lance | (15,12) | (20,17) | 12 | further along the same path |

The board and the door are data now (`ARRIVAL_FIXTURES` in world.js). Every new spot was checked from the tree's own world.js:
- A walk/jump BFS from Arrival (rise of at most 2 per step) reaches it.
- The ground is level.
- For the board and the door: a level 3×3 footprint with 5 blocks of air above. That is the old spots' own footing. (8,-3) was tried for the door and refused because a CRYSTAL block stands at its head.
- Items stay clear of rocks through the existing `clearOfItems` rule.

**The Arrival beat is untouched.** That covers the spawn line, ARRIVAL (8,8), the shaft (44,30), `hallPathWear`, the beacon and waypoint, the Guardian, the Ward Charm and the Deep Stone.

## Seen but not changed (named, not improvised)

- **First-seconds stack of cards and lines.** On a fresh boot several things fire together: the Arrival toast, the guide panel, the "THE TRAINING WISP" intro card (it fires under 30 blocks, and the wisp is at 12.1), the auth card, and Joy's session-start line. These are UI timing, not spawn placement. If Will's play still reads "busy", this is the next suspect.
- **Hall beacon y is undefined (likely defect, part of the Arrival beat).** game3.js:19473 places it with `DUNGEON.surfaceY`, which is undefined: DUNGEON has no `surfaceY`, verified under node. The golden beam over the shaft may never render. The HUD waypoint does render. Left alone because this brief keeps the beat intact; it is worth its own item.

## Pins: spawncalm-pins.mjs (root and builds/demo369 copies)

- **PIN-SC-1:** no Nova giver stands inside the calm.
- **PIN-SC-2:** no Nova surface pickup stands inside the calm.
- **PIN-SC-3:** neither the board nor the door stands inside the calm. Their spots are read from the tree's own game3.js build functions.
- **PIN-SC-4:** the calm is the world's law: `ARRIVAL_CALM_CHEB === 7`, and `arrivalCalmClear` refuses the old cells and clears every moved member.
- **PIN-SC-G (GUARD), baseline-invariant code only:**
  - the four givers still stand in Nova, the Bard on the door's cell;
  - the sword and the lance are still Nova items;
  - both build functions still exist;
  - ARRIVAL.nova is still (8,8) and the spawn line is verbatim;
  - the shaft is still (44,30), and the worn path still runs through (8,8) and (30,22).
- **test3.mjs harness:** PIN-SC-B (every leg fails on demo368) and PIN-SC-BG (the guard passes there, and only the legs fail).

**Fail-on-baseline:** demo368 is not on this node. It is in no git history, and no ranch host is reachable. The substitutions are named here:
- Pristine exo c0c98018: PIN-SC-1, 2, 3 and 4 FAIL by name, listing each member inside, and **G PASSES**.
- Stand-in for demo368, the demo369 tree at af9ad6e5 (2026-12-11, the first commit with game3.js, world.js and questgivers.js): PIN-SC-1, 2, 3 and 4 FAIL and **G PASSES**. The failed set is exactly the legs, so BG holds.
- This tree: all 5 pass.

## Named re-pins (standing checks whose subject is the moved placement)

**test3.mjs, labelled "FIX-SPAWN re-pin":**
- "the sword waits a few steps from the Arrival" (<= 6). It now waits on the worn path, outside the calm, within 12.
- F-GAME-84 S2: the Bard at (14,-1), equal to `ARRIVAL_FIXTURES.tellingDoor`; the offer point moved to the door's new cell.
- F-GAME-84 S4: Emi at (8,19). **"Emi stands at Arrival (within the Arrival clearing) <= 7" is inverted to "> 7".** That check pinned exactly the crowding Will rejected.
- F-GAME-84 S6: Penelope at (16,-1), within 2 of the Bard and east of him.
- F-GAME-84 S10: Claude at (-3,8), the board at (-3,11) (3 south, same column), heightAt 18. The no-collision label was updated too.

**world.js byte/sha guards** now read world.js through `restoreSpawnCalm` (exported by spawncalm-pins.mjs, the stripTell / restoreRoster idiom). It removes the marked `SPAWN-CALM-BEGIN/END` block and restores the two `ITEM_SPOTS` lines from a [now, was] table. Verified: restoring this tree's world.js gives exo's world.js byte for byte, and exo's text passes through unchanged. No hash or assertion changed. The guards:
- P10 F-GAME-143
- P9 EE2448
- PIN-GUARDIAN-8 (test3.mjs)
- PIN-GRAIN-10 (grain-pins.mjs)
- PIN-SLEEP-7 (sleep-pins.mjs)
- PIN-BA3-3 (ba3-pins.mjs)

**Browser probes, not run from this seat:**
- cdp_test3.mjs and probe-features.mjs: the idea door at (14,-1).
- cdp_test3.mjs: the lance teleport to (20,17).

## Suite (claim)

`node test3.mjs` ran in this clone and layout, with seven baselines present (demo306/316/320/324/326/329/330, restored from history) and demo345, demo363 and demo368 absent.
- Pristine exo c0c98018: **4592 passed, 80 failed.**
- This tree: **4597 passed, 81 failed ×2.** The two runs have identical failure sets.
- The difference from pristine is +5 passes (PIN-SC-1..4, G) and +1 failure, PIN-SC-B. That failure reads "the baseline tree demo368 is present … false", the same missing-baseline report as 76 of pristine's own 80 failures. With demo368 present, B and BG run in its place.

## Contract

- **Source and pins:** real game-source diff (world.js, questgivers.js, game3.js); `node --check` clean on every touched file.
- **Build:** `build3.py --lite` regenerated; lite.html LOADER changed (packageBytes 1206953 → 1207307). NF_SHIP_EE:4517 appears once in each of game3.js, index.html, _built_module3.mjs and lite.html, unstamped.
- **Not done:** no play from this seat; no staging, stamping or deploy.
