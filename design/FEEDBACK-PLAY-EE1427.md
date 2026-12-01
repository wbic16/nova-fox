# FEEDBACK — Play EE 1427 (demo82 install, crossHomeToNova instrumentation build)

Recorded EE 1440 (2026-11-28 23:56 CST). Will played the
EE 1427 build (exo stamp d115c74 — demo82 lineage +
crossHomeToNova logging instrumentation, staged EE 1427,
installed by Will) and gave seven items. A requirements
window is open on this batch: the items are recorded
verbatim and fixtured (F-GAME-60..65); fixes dispatch
when the window closes, re-sequenced softlock-first.
CLAIMED-BY-CHAT — the dev-loop cron does not pick these
up mid-window.

## Will's items, verbatim

1. "unable to climb out of the hall dungeon...unable to port...stuck after defeating the boss - fight was far too easy"
2. "music is good"
3. "minor monsters are better"
4. "joy hides / doesn't stay in view"
5. "graphics are aged for 2027 standards"
6. "exosand substrate needed"
7. "colors and realms aren't very noticeable"

## The two positives, recorded as verdicts

- Item 2 — "music is good": a played-path verdict FOR
  the music wiring shipped in demo73 (EE 1333) — the
  derived realm loops, fight/transit priority, and the
  rift-shift motif read as good in live play. Evidence
  for the music set as built; no fixture, no fix.
- Item 3 — "minor monsters are better": a played-path
  verdict toward F-GAME-53 (combat fun) — the minor-
  monster fight loop (tuning v2's caps, the F-GAME-41/42
  bars) is landing better in live play. Recorded plainly
  alongside the counterweight in the same batch: item
  1's boss note ("fight was far too easy") cuts the
  OTHER way for the boss fight specifically. Both stand:
  minor monsters better (F-GAME-53 evidence), the Hall
  boss too easy (F-GAME-61). Neither verdict is smoothed
  into the other.

## Fixtures

- F-GAME-60 — THE SOFTLOCK (item 1, highest priority):
  after defeating the Hall boss, the player can climb
  out of the Hall dungeon and can port/dial out — never
  stuck.
- F-GAME-61 — the boss fight is a real challenge
  (item 1, second half): Will's played verdict is the
  bar; the recon-proposed measurable proxy is stated in
  the fixture as a proposal, not a ruling.
- F-GAME-62 — Joy stays in view (item 4).
- F-GAME-63 — graphics/visual standard (item 5):
  direction fixture; the bar, not a build.
- F-GAME-64 — exosand substrate (item 6): direction
  fixture; records the tie to Will's exosand direction
  (Moots/Scroll Town chats, EE ~1404–1430).
- F-GAME-65 — realm identity reads in play (item 7):
  colors and realms noticeable/distinguishable while
  playing.

## Recon (EE 1440, read-only, EE 1427 tree)

Evidence class: read-back + executed probe on the hub
tree ~/nf-repo/builds/demo82 (the EE 1427 stamped tree
Will played; stamp d115c74, NF_SHIP_EE:1427 ×1 verified).
Raw output: ~/workspace/nova-fox-restructure/
recon-ee1440/ (recon1–8.out + hub scripts + the shaft
geometry probe, probe-shaft.mjs). Diagnosis only — no
code was changed.

### Item 1a — the climb-out is geometrically broken (F-GAME-60)

The dungeon (world.js:331–339, DUNGEON): a hall inside
scroll (0,0) of Nova, footprint x 40–63 / z 26–45, floor
brick at floorY 4 (stand at feetY 5), ceiling brick at
ceilY+1 = 11. The only way in or out on foot is the 3×3
entrance shaft at (44–46, 30–32). You get IN by falling:
the center column (45,31) is open air from the surface
(heightAt 22) straight to the hall floor.

The designed way back up is a foothold spiral —
dungeonBlockAt (world.js:3519–3537): one BRICK per level
walking the shaft's perimeter, "a spiral you can climb
back up, one jump at a time". The probe (the tree's own
baseBlockAt/heightAt/isSolid, base generation) shows
the spiral exists exactly as coded for y = 11..20, one
brick per level, rotating correctly — and that it
starts one ceiling too high:

- dungeonBlockAt lays footholds ONLY for y > ceilY.
  The hall's interior span (y 5..10, feetY 5 up to the
  ceiling layer) gets none: 8 of the 9 shaft columns
  are open air there, and the ninth, (44,31), is a flat
  pillar (the deterministic pillar rule, solid y 4..10)
  whose sides carry no steps.
- The first foothold is the brick at y=11, (46,31) —
  stand at feetY 12. From the hall floor (feetY 5) that
  is a 7-level rise with NO intermediate standable
  cell. A breadth-first climb over the probe's standable
  cells (8-neighborhood, falls allowed) from every
  hall-floor stand reaches highest feetY 5 at max rise
  1, and feetY 7 at max rise 2 (the Deep Stone's top —
  the only raised stand in the hall). The fox's jump
  (doJump, game3.js: vel.y = 8.8) cannot bridge 5 → 12.
  The climb cannot start. This is the softlock's core
  mechanism, proven on the tree's own generation, not
  inferred.
- Secondary defect in the same spiral, for the fix's
  scope: the top steps are missing too. The brick phase
  is pegged to href = heightAt at the shaft CENTER
  (45,31) = 22, but the per-column carve check
  (y >= surfaceH → CARVE) runs first, so the y=21 and
  y=22 steps — whose perimeter columns sit at surface
  21 — are carved away. Even a completed lower spiral
  would end short at the top.
- No self-rescue by carving: the shaping strike refuses
  the Hall by name (game3.js:8657, the verb's own help
  text: "the Hall, the arrival ground, and the Deep
  Stone refuse it by name"), so the player cannot cut
  his own steps in the shaft walls mid-stay.
- The boss's death seals nothing: strikeMonster's death
  branch (world.js, death at hp ≤ 0) sets alive=false,
  diedAt, and one SCAR override at the guardian's cell —
  no geometry change to shaft, ceiling, or exits. The
  "after defeating the boss" timing is when Will first
  tried to leave, not a state the boss's death creates.
  The dungeon is a one-way door as generated: in by
  falling, out by nothing that works on foot.

Smallest fix shapes (diagnosis only): (a) extend the
spiral's footholds down through the interior span —
bricks from the first level above the hall floor to the
ceiling layer, same perimeter rotation, so the climb is
continuous floor → surface; (b) peg each level's brick
to a column whose own surfaceH still covers that level
(or clamp the carve check to href), so the top steps
exist; either is a dungeonBlockAt-local change.

### Item 1b — the port is dead on the taught path (F-GAME-60)

Two distinct port instruments exist in this tree, in
two different states:

- THE TUNE PATH (the one the game teaches — "a tune is
  a place"; play a chord, a rift opens, walk through):
  mechanically dead inside the Hall. openRift plants
  the near ring via riftEnd, whose feetY comes from
  standFeetY (game3.js) — under normal gravity that is
  heightAt(x, z), the TERRAIN surface (~21–22 over the
  dungeon), with no knowledge of the dungeon below.
  The walk-through trigger (riftStep) requires
  |dy| < 2.4 between the fox's feet and the ring's
  feetY; a fox standing on the hall floor (feetY 5)
  faces dy ≈ −16. The ring renders up at the surface,
  the crossing can never trigger, and nothing tells the
  player why. Any tune played in the dungeon — bridge
  chord included — opens a door he cannot reach.
- THE MORSE DIAL (gdial): mechanically open. SOS and
  coordinate intents resolve in interpretLock
  (gdial.js:196–231) with no unlock gate on travel, and
  dialArrive (game3.js) teleports directly — same-realm
  arrival is respawnAtArrival(), which would lift him
  to Nova's Arrival. The dial's lock gates only the
  gravity stops (proposeDial / dialReading, gdial.js).
  So an exit existed, but on the instrument the world
  does not teach as the travel path; the taught path is
  the broken one above. (Which instrument Will tried is
  not in the record; both states are named as they are.)
- What the crossHomeToNova instrumentation shipped in
  THIS build shows about the intended home path: the
  instrumentation is the e2e harness's own logging
  (cdp_test3.mjs:148, 164, 172–228) around its
  crossHomeToNova routine — bridge tune + walk-through,
  with 60 s of patience and an attempt/retry loop. The
  intended home path, as the harness practices it, is
  exactly the tune-and-walk-through path that is dead
  underground — and even on the surface it is practiced
  as a retry loop, not a single reliable crossing.

Smallest fix shapes (diagnosis only): (a) standFeetY /
riftEnd ground the near ring on the fox's actual ground
where he stands (the block-collision floor under the
fox — the dungeon floor inside the Hall), not on
heightAt; (b) and/or an explicit dungeon exception in
the crossing path. The gdial path needs no fix to
function, only to be findable.

### Item 1c — the boss fight's numbers (F-GAME-61)

The boss is the guardian, the Keeper/Shadow
(world.js:1210–1211 spawn; _guardianTick world.js:2300).
Its designed difficulty is the Heart gate, in the
code's own words (world.js:2073–2074): "the Shadow
takes SIX true strikes now — but see the gate below:
most strikes are not true. The number is not the
difficulty; the shuttered Heart is." The gate
(guardianStrikeDamage, world.js:492): shuttered, only a
charged blow scores, for 1; exposed, the weapon's
damage stands (+1 charged). Exposure comes from the
boss wheel: stalk → telegraph (2 ticks; 1 at phase 3)
→ slam → exposed for 3 ticks (2 at phase 3), with a
rush cycle alternating at phase 2+. Phases derive from
hp (guardianPhase: phase 2 at hp ≤ 4, phase 3 at
hp ≤ 2); fight-clock stages at [10, 24] ticks. Its own
offense: shadow-spit at damage 2 (world.js:2256), the
slam an own-cell area. Recon's read, stated as a read:
the hp count (6) is a husk-and-a-half, so the whole
fight rides on the shutter/exposure cadence — and in
Will's played run that cadence did not bite ("far too
easy"). F-GAME-61 carries a recon-proposed measurable
proxy (time-to-kill and damage-taken under a reference
pattern) as a PROPOSAL for the fix's tuning target —
Will's played verdict remains the bar.

### Item 4 — Joy hides: the anchor is behind the fox (F-GAME-62)

Joy's presence is buildJoy/stepJoy (game3.js:5070–
5190). She is never visibility-flagged off — the mesh
is built once, added to the scene, and stepJoy runs
every frame. The mechanism is her follow anchor
(stepJoy, game3.js:5155–5167): she hovers at back 1.15
BEHIND the fox relative to his yaw, side 0.95, up 2.35,
on an exponential lag (k = 1 − exp(−3.2·dt)). She is
therefore positioned by construction where the player
is not looking: every turn re-anchors her behind the
new facing, and the lag trails her further out of frame
while moving. Her form is small (core octahedron
r 0.16, ring r 0.34). "Hides / doesn't stay in view" is
the anchor geometry, not a rendering fault: a companion
meant to be seen is stationed in the view's blind spot.
Smallest fix shape (diagnosis only): re-anchor her
inside the view's forward arc (ahead-side shoulder,
within the frame at rest heading) and/or shorten the
lag — a stepJoy-constants change, no new system.

### Incidental observation (not a batch item)

buildHallBeacon positions the Hall's golden beacon at
DUNGEON.surfaceY (game3.js:5116); the DUNGEON record
(world.js:331–338) has no surfaceY field, so the beacon
group's y is undefined. Noted for the record only —
outside this batch's recon scope, no fixture taken.

## Proposed dispatch order (when the window closes)

1. F-GAME-60 — the softlock: shaft footholds first
   (the climb), then the rift's ground inside the Hall
   (the port). Nothing else in the batch matters while
   the dungeon can hold the player.
2. F-GAME-61 — boss challenge: same room, small tuning
   surface (the shutter/exposure cadence and the hp
   count behind it), judged against the fixture's
   proposed proxy and Will's next played verdict.
3. F-GAME-62 — Joy's anchor: one constants change in
   stepJoy, verifiable on the played path at once.
4. F-GAME-65 — realm identity in play: a design-led
   readability pass over the derived palettes (the
   geometry exists; the played distinction doesn't).
5. F-GAME-63 + F-GAME-64 — the direction items
   (graphics standard, exosand substrate): each opens
   with its own design pass; sequenced last because
   their scope is the largest, not because they matter
   least.
