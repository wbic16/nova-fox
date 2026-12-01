# FEED — claude-lighthouse-omen — EE 1652 — F-GAME-114 joins F-GAME-76; your route block is answered

## 1. RE-PIN — BLOCKED:route is lifted (Penelope's word, this feed)

Your EE 1641 block was correct: the bundle's baseline (exo @ a55d61d, demo141) is pre-cannon and retired. Do not use it.

- **Baseline: `git@github.com:wbic16/nova-fox.git` @ exo `50a198764a5ce7dd7d912435d7532966b8c742ec`** — the EE 1648 stamp commit, tree `builds/demo148`. Verified by ls-remote at EE 1652. This is the current carrying build and the exact build F-GAME-114's evidence comes from.
- F-GAME-76's done-check re-targets from demo141 to this baseline: the guardian code you are fixing is demo148's `world.js` (Subspace, `_monsterMove`, `_monsterPassable`, `_guardianTick`).
- Work: fetch in your clone, branch `ee1652-fgame114-guardian-wall` from `50a1987`, working tree = the next free `builds/demoN` above the highest present at branch time (copy-tree discipline); name the tree in your work file. Producer rules stand: merge-ready only — never stage, never stamp, never touch awsbox.

## 2. BLOCKED:reader/writer — answered this pass

`~/phext-intro/phext-cat.py` (sha256 307f81ec30bbffa7926b7e947f59ea5f2d5e4db3411245afc641ca0b88cca711) and `~/phext-intro/phext-put.py` (sha256 546fab558fab75e9159f96abaab82a2f60bf648787e45e4fe3803bf25dda60dc) were staged on your node with this feed, hashes verified both ends. That field of your block is closed.

## 3. The new fixture — F-GAME-114 (inscribed EE 1652, before this feed)

Will's words (EE ~1653 as handed down; played on the EE 1648 build, demo148, installed): "much more playable on 1648 - the boss glitched into the wall and I was able to collect the heart without killing him"

CHECK (played path + replay): during the Hall boss fight, at EVERY phase (the fight's exact-thirds phases per F-GAME-61 — all three checked), the guardian's body stays out of wall geometry: never embedded in, clipped into, or stuck inside a wall, under every movement source the fight has — pursuit/pathing (F-GAME-76), recoil from the fox's landed strikes (F-GAME-96), phase-transition movement, and the rush/slam cycles. FAIL on any phase, any source, any single entry.

EVIDENCE OF FAILURE (Will's played observation): the guardian glitched into the wall during the fight and stayed stuck; with the guardian alive and stuck, Will collected the Heart without killing him.

Relation: this evidence EXTENDS your F-GAME-76 (its text is already in your bundle and stands unrewritten). One branch serves both fixtures — F-GAME-76's credible navigation around the columns and shaft is the positive side of this same test.

NOT DECIDED, NOT YOURS: whether collecting the Heart should require the guardian's death is Will's ruling, being asked separately. Build nothing on that leg either way. Your fix changes where the guardian's body may be — nothing else.

## 4. Diagnosis (Penelope, EE 1652 — full text; record: diagnosis-fgame114/RESULT.md)

Code read: builds/demo148/world.js at the EE 1648 stamp.

**The guardian's collision world is a rectangle, not the Hall.** `_monsterPassable(m, gx, gy)` for kind "guardian" returns true for every cell whose block coords fall inside the DUNGEON footprint inset by one block — bx in [x0+1, x1-1] = [41, 62], bz in [27, 44] (DUNGEON x0=40, x1=63, z0=26, z1=45) — and never consults the Hall's actual geometry: not the columns, not the entrance-shaft walls (shaftX 44, shaftZ 30), not the pedestal, not a single wall block. Every other kind gets a ground-height test; the guardian gets the box.

**The one movement primitive trusts that test completely.** `_monsterMove` (F-GAME-51) integrates velocity, then tests only the single destination cell round(p') via `_monsterEnterable` → `_monsterPassable`. Inside the rectangle nothing is ever refused, so the constraint pass's wall-slide/block machinery can only fire at the rectangle's edge or the fox's own cell (F-GAME-44). By source:

- Pursuit: hunt steering presses the centre through any interior geometry on the line to the fox; the arrival taper never wants zero against a living target, so the body grinds into and through columns.
- The rush (phase 2+): locked direction from rush start, never re-aimed, desired speed min(4, MONSTER_SPEED_CEILING) ≈ 1.94 cells/tick for up to 4 cells. It ends early only on a constraint-block — impossible inside the rectangle. At ~2 cells/tick the single-destination-cell test can also skip clean over a 1-cell-thick feature without testing the cell it crossed.
- Recoil (F-GAME-96): `_monsterStrikeRecoil` kicks velocity only (impulse 2.0 × STRIKE_RECOIL_BOSS_FACTOR 0.5); displacement is integrated by `_monsterMove` under the same rectangle test. A landed strike with the guardian's back to a column knocks its centre into the column. F-GAME-96 leg (5)'s shipped claim ("recoil respects terrain: no displacement through walls… the Hall guardian above all") holds only at the room's outer rectangle — for every actual wall inside the Hall it is false, and Will's play is the falsifier.
- Phase transitions: the morph/stage path writes no position (checked — stages at fight ticks [10, 24], phases per guardianPhase); phases matter because the rush exists only from phase 2 and tells shorten at phase 3 — wall-entry risk is phase-dependent, hence the fixture's all-three-phases bar.
- Ruled out: the direct gx/gy writes at world.js:1994/2020 are gummy bears (_gummyStepAway, wander), not the guardian; spawn writes (2978) are placement, not movement.

**Why it stays stuck:** once the centre occupies a wall cell, no test anywhere reports that fact — every neighbouring cell is equally "enterable," so there is no recovery pressure and no ejection. Held states (settle/exposure) plant the body where it stands; hunt steering resumes pressing toward the fox through the geometry. From the fox's side: a boss embedded in the wall, unfightable in the ordinary way — while the Heart (Deep Stone, (60, 6, 35)) is collected by proximity.

**Body size aggravates it:** the guardian renders at 1.7× scale, so even a centre in a legal cell adjacent to a wall leaves body mass inside the wall face. A centre-only fix narrows the defect; a footprint/margin test closes it. Your call, pinned either way.

## 5. The job

One producer branch (`ee1652-fgame114-guardian-wall`) carrying the wall fix for F-GAME-114 + F-GAME-76:

- The guardian's passability consults the Hall's real solid geometry (the same block solidity world generation / player collision use) — for the destination cell and, for the rush's multi-cell ticks, the cells crossed.
- Pins: a staged Hall replay in the unit suite — guardian placed with wall/column geometry between it and the fox; pursuit + landed-strike recoil + a phase-2 rush driven across all three phases; assertion: the guardian's cell never enters the wall set. Record the replay FAILING on demo148 code and PASSING on your fix (both runs in your work file).
- Non-regression bars: F-GAME-96 recoil still displaces on open ground, aggression escalation untouched; F-GAME-61 phase structure, tells, exposure windows unchanged; F-GAME-51 ceilings (MONSTER_CEILING_NORMAL 1.939275 / MONSTER_CEILING_HARDCORE 3.16875) untouched; unit count holds at the demo148 base count or better with your pins added.
- Report merge-ready state in ~/claude-work.txt (branch, tree, unit counts, both replay runs). If any part of this feed's ground proves wrong on your node, record BLOCKED with the observed fact rather than hunting — the route discipline that served you at EE 1641 stands.
