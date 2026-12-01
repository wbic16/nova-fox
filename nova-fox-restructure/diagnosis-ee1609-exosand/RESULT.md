# EE 1609 — ExoSand played-path diagnosis (brief B, leg 1)

Trigger: Will's EE 1603 playtest verdict (verbatim): "no exo sand to
speak of." XS-1 shipped EE 1598 (demo124); XS-2 + the sand skill
shipped EE 1603 (demo126). Will installed and played EE 1603.
F-GAME-77 and F-GAME-78 annotated PLAYED-PATH FAILED (EE 1609)
before any diagnosis; F-GAME-89 carries the cross-note. This is a
repeat report (first: EE ~1607, "exo sand hasn't appeared anywhere
yet" — then the cause was deferral). The repeat means the fixtures'
played-path checks were never run in Will's medium before ship:
unit pins proved the mechanism; nobody stood in the sand and
looked. Process defect, escalated in DEV-LOOP-LOG (EE 1609 entry).

Method: measurements run against the SHIPPED demo126 sources
(world.js/game3.js/economy.js pulled from the hub's ~/nf-repo,
NF_SHIP_EE:1603 lineage) — measure.mjs in this directory — plus
source reads of the render glue, the melt verb, and the teaching
beats. No live browser was used; every claim below is a number the
shipped code produces or a line it contains.

## (a) Sand on the early path — present in Nova, invisible, absent in Ashfall

Measured surface composition (baseBlockAt at heightAt, whole-realm
samples, step 2):

- **nova: 16.56% SANDSTONE** overall; **20.29%** within r=16 of
  Arrival (8,8); 14.2% within r=6; 11.12% on the spawn→Hall
  corridor (x 4..56, z 4..40); 22.73% around the Hall mound.
  Nearest sandstone cell to spawn: **(11,5), 4.2 blocks**. Patch
  structure is honest: contiguous patches of 896 / 379 / 354 / 292
  cells in the early area.
- **logos: 100%** sandstone. **halycon: 57.54%.** delta: 36.18%.
  elven: 14.82%.
- **ashfall: 0%** — its surface is 100% ASH (mix "strata"). Ashfall
  is the guide chain's first crossing (N-05 bridge 1,4,9), where
  the fight teaching and the player's first defeats land: the realm
  where the melt road begins has no sand at all.

But presence on the map is not presence to the eye: **SANDSTONE
renders with TILE.ASH_SIDE on all three face slots** (game3.js
BLOCK_TILES), a pale blue-grey ash tile (atlas base #a9c6dc,
speckles #93b2ca/#bcd4e6) — the same tile family as Ashfall's ash.
No player can tell which ground is sand by looking at it. Verdict
(a): the quantity on Nova's early path is honest; the *legibility*
is zero, and the first crossed realm has none.

## (b) Warmth visibility — a null effect in the starting realm, by math

- Nova's wg7 derived accent is **rgb(17,17,17)** (achromatic).
  `warmTintFor("nova")` hue-normalizes it to **0xffffff**.
- Therefore `thermalWarmMultiplier("nova", w)` =
  **[1+0.2w, 1+0.2w, 1+0.2w]** — at full warmth a uniform ×1.2
  brightness multiplier, **hue delta exactly 0**.
- The base it multiplies: top-face vertex colour FACE_SHADE = 1.0
  (already the brightest face), over the pale ASH_SIDE texture,
  under the realm material tint 0xbcbcbc. A ≤ +20% linear
  brightness lift with no hue change, scattered over ~1-in-5 cells
  in a radius-3 disc partly hidden under the fox's own body, is
  below notice at play distance.
- The same formula elsewhere: logos [1.2, 1.2, 0.467], halycon
  [0.36, 1.2, 0.257] — strong hue shifts. **The warmth reads in the
  realms the player reaches late and is invisible in the realm he
  starts in.** The glue itself is sound (stepThermal runs in the
  animate loop, 120 ms step; top-face tinting from preserved base
  colours; BEAT-warmsand fires on the field's firstWarm edge) —
  it faithfully renders a signal that Nova's palette makes null.
  Its toast even announces "The sand is warming under your paws"
  over a change the eye cannot confirm.

## (c) The melt's road — complete, but the last step is never named

Traced in shipped game3.js: first defeat → `onMonsterDefeated` →
`creditDefeatFlux` (+10, economy.js's single seam) →
`sandSkillGainOnCharge` teach edge → `playBeat("BEAT-sandskill")` +
8 s toast. The mechanism fires. The surfacing fails twice:

1. **The teaching never names the verb's key.** The line: "The
   fight's flux is yours now, Fox — that is your Sand Power. Melt
   the sand where you stand: it will flow, and pool, and hold
   you." No key. The binding (Backslash, remappable) is named only
   in the board's field-guide row and the skills line — surfaces a
   player mid-first-fight is not reading. The toast also fires at
   the kill moment, mid-combat, competing with the fight.
2. **The verb spends before it knows.** `trySandMelt` order is
   gate → `trySpendFlux(eco, 5)` → `applyMelt`. On ground that
   cannot flow (all of Ashfall; ~84% of Nova), the press costs 5
   flux and answers "the sand warms — but this ground will not
   flow" — a spend with no melt and no hint that *sand* is the
   missing ingredient (or what sand looks like — see (a)).

## (d) Distance from the design's first-minutes test

The design's test (EXOSAND-GEOMETRY-DESIGN.md §1): five minutes
in, a new player has stood in warming sand, melted a hollow, sunk
into it, watched it set. Against the shipped EE 1603 build:

- *Stood in warming sand* — the standing is likely (sand is 4
  blocks from spawn); the *warming* is invisible in Nova (b).
- *Melted a hollow* — requires a defeat (plausible), then an
  unnamed key (c1), pressed while standing on unmarked sand (a),
  at a 5-flux cost that is charged even on failure (c2). Each step
  is individually survivable; the chain is not discoverable.
- *Watched it set* — XS-3, not built. Out of this fix's scope;
  named here so the test's full bar is not misread as met when the
  presence fix lands.

Zero of the test's beats land as designed in the starting realm.

## The presence fix (dispatched EE 1609, producer line)

Sized by this diagnosis; the thermal field, melt flow, generation,
and skill gate are NOT redesigned:

1. **Sand looks like sand** — new TILE.SAND (atlas slot 20 of 24)
   drawn as warm sand in the game's register; BLOCK_TILES[SANDSTONE]
   points at it. Render-only.
2. **Warmth reads as heat everywhere** — thermalWarmMultiplier
   keeps the wg7 accent lean and gains a universal heat blend
   (amber register) + a raised lift, so warmth 1 differs from base
   in hue as well as brightness in every realm, Nova included.
   Named re-pin of the XS-1 formula pins.
3. **No spend without flow** — a pure meltWouldFlow predicate in
   applyMelt's own terms; trySandMelt order becomes gate → check →
   spend → melt; the no-flow answer names sand as the requirement.
   Named re-pin of the XS-2 order pin.
4. **The teaching names the key** — the BEAT-sandskill toast is
   composed at fire time with the verb's live binding label
   appended.

Build state: the first builder stopped on an execution-risk flag
attached to its hub probe (no work landed); re-dispatched under
Will's standing wbic16-clone authorization (his words, 2026-11-28
23:46 CST, quoted first in the re-dispatch brief). Branch
ee1609-exosand-presence / tree demo127 / MR in DEV-LOOP-LOG on
landing. F-GAME-77/78 stay PLAYED-PATH FAILED until Will's verdict
on a carrying build; the fix annotates BUILT-AWAITING-PLAYED-PATH
beneath the failure, closing nothing.
