# Diagnosis — F-GAME-114: the guardian in the wall (EE 1652)

**Played evidence (Will, EE ~1653 as handed down, EE 1648 build / demo148, installed):** "much more playable on 1648 - the boss glitched into the wall and I was able to collect the heart without killing him"

**Code read:** `builds/demo148/world.js` at the EE 1648 stamp (hub `~/nf-ship-ee1648`), the tree Will played.

## The mechanism

**The guardian's collision world is a rectangle, not the Hall.** `_monsterPassable(m, gx, gy)` for `kind === "guardian"` returns true for every cell whose block coords fall inside the DUNGEON footprint inset by one block — `bx ∈ [x0+1, x1−1] = [41, 62]`, `bz ∈ [27, 44]` (DUNGEON x0=40, x1=63, z0=26, z1=45) — and never consults the Hall's actual geometry: not the columns, not the entrance-shaft walls (shaftX 44, shaftZ 30), not the pedestal, not a single wall block. Every other monster kind gets a ground-height test; the guardian gets the box.

**The one movement primitive trusts that test completely.** `_monsterMove` (F-GAME-51) integrates velocity, then tests only the single destination cell `round(p′)` via `_monsterEnterable` → `_monsterPassable`. Inside the rectangle nothing is ever refused, so the constraint pass's wall-slide/block machinery — the code that "stops the centre" — can only ever fire at the rectangle's edge or the fox's own cell (F-GAME-44). Consequences, by movement source:

- **Pursuit:** hunt steering presses the centre through any interior geometry on the line to the fox; the arrival taper never wants zero ("it keeps pressing… and never tapers to zero against a living target"), so the body grinds into and through columns.
- **The rush (phase 2+):** locked direction from rush start, never re-aimed, desired speed `min(4, MONSTER_SPEED_CEILING)` ≈ 1.94 cells/tick for up to 4 cells of travel. The rush ends early only on a constraint-block — which, per above, cannot occur inside the rectangle. At ~2 cells/tick the single-destination-cell test can also skip clean over a 1-cell-thick feature without ever testing the cell it passed through.
- **Recoil (F-GAME-96):** `_monsterStrikeRecoil` kicks velocity only (impulse 2.0 × `STRIKE_RECOIL_BOSS_FACTOR` 0.5); the displacement is integrated by `_monsterMove` under the same rectangle test. A landed strike with the guardian's back to a column knocks its centre into the column. **F-GAME-96 leg (5)'s shipped claim — "recoil respects terrain: no displacement through walls… the Hall guardian above all," displacement "terrain-clamped" — holds only at the room's outer rectangle. For every actual wall inside the Hall it is false, and Will's play is the falsifier.**
- **Phase transitions:** the morph/stage path writes no position (checked — stage changes at fight ticks [10, 24], phases per `guardianPhase`); phases matter because the rush exists only from phase 2 and tells shorten at phase 3, so wall-entry risk is phase-dependent. The fixture therefore demands all three phases.
- **Ruled out:** the direct `gx/gy` writes at world.js:1994/2020 are gummy bears (`_gummyStepAway`, wander), not the guardian; spawn writes (2978) are placement, not movement.

**Why it stays stuck:** once the centre occupies a wall cell, no test anywhere reports that fact — every neighbouring cell is equally "enterable," so there is no recovery pressure and no ejection. Held states (settle/exposure) plant the body where it stands; hunt steering resumes pressing toward the fox through the geometry. From the fox's side: a boss embedded in the wall, un fightable in the ordinary way — while the Heart (Deep Stone, (60, 6, 35)) is collected by proximity, the guardian's death not being a collection gate in shipped code. (Whether it should be is Will's open question — untouched by this fixture and this fix.)

**Body size aggravates it:** the guardian renders at 1.7× scale (STRIKE_FLINCH_BOSS_FACTOR comment: "it is 1.7x scale and rooted"), so even a centre in a legal cell adjacent to a wall leaves body mass inside the wall face. A centre-only fix narrows the defect; a footprint/margin test closes it. The seat chooses, pinned either way.

## Fix shape (producer's design to make, bars fixed)

1. The guardian's passability must consult the Hall's real solid geometry (the same block solidity world generation / player collision use), not the bounding box — for the destination cell and, for the rush's multi-cell ticks, the cells crossed.
2. Pins (unit): a staged Hall replay — guardian placed with wall/column geometry between it and the fox; pursuit + landed-strike recoil + a phase-2 rush driven across all three phases; assertion: the guardian's cell never enters the wall set. The replay must FAIL on demo148 code and PASS on the fix (both runs recorded).
3. Non-regression: F-GAME-96 recoil still displaces on open ground and its aggression escalation is untouched; F-GAME-61 phase structure, tells, and exposure windows unchanged; F-GAME-51 ceilings (`MONSTER_CEILING_NORMAL` 1.939275 / `MONSTER_CEILING_HARDCORE` 3.16875) untouched; F-GAME-76's navigation bar is this fix's home fixture — credible pathing around the columns and shaft is the positive side of the same test.
4. NOT in scope: Heart-collection gating (Will's question, asked separately). The fix changes where the guardian's body may be, nothing else.

## Feed

Fixture + this diagnosis fed to claude-lighthouse-omen (F-GAME-76's assigned developer) as a bundle addition, EE 1652 — see WAKE-LEDGER.md. The fix is a producer branch on the fresh repo (wbic16/nova-fox@exo, fetch first) from that seat.
