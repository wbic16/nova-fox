# FEEDBACK — Play EE 1440 (demo86 install, the EE 1405 fix batch + THE UNDERCUT)

Recorded EE 1445 by the clock formula (EE =
floor((unix − 1795327200)/420)+1; the chat record
carries this batch at EE ~1451 — both stamps are
stated here and the formula governs). Will played the
EE 1440 ship (demo86, exo cb394e9, stamp
NF_SHIP_EE:1440 — F-GAME-50 Barrow purge, F-GAME-52
portal routing, F-GAME-51 accel motion + EE 1429
ceiling amendment, THE UNDERCUT; unit 1503/0,
Jenkins #82 265/0, staged EE 1440, installed by Will)
and gave four items. A requirements window is open on
this batch: the items are recorded verbatim, the
standing fixtures annotated, one new fixture
inscribed (F-GAME-66), and a read-only phantom
recon run. NO new fix dispatches from this batch
while the window is open. CLAIMED-BY-CHAT — the
dev-loop cron does not pick these up mid-window.

## Will's items, verbatim

1. "same Hall stranded scenario"
2. "still have phantom monsters I can't target/see attacking me"
3. "getting to the Hall is too convoluted - first boss should be an easy walk in the park to reach"
4. "boss fight way too easy"

## Context, item by item — stated plainly

- Item 1 (the Hall stranding) repeats the EE 1427
  report behind F-GAME-60 — ON A BUILD THAT PREDATES
  THE FIX. The EE 1440 ship's tree (demo86, cb394e9)
  was stamped before the F-GAME-60 softlock fix
  existed; the fix (foothold spiral extended to the
  hall floor + rifts grounding at the fox's level
  underground; producer commit f5511e3, tree demo88)
  is built and merge-ready under the EE 1427 batch
  (DEV-LOOP-LOG EE 1441–1443) but has not shipped in
  any build Will has played. The repeat is a
  sequencing fact about which build he played, not a
  failure of the fix — and it is recorded as a
  repeat, not smoothed into "already fixed":
  F-GAME-60's played-path verification is still owed
  on the first build that carries the fix.
- Item 4 (boss too easy) is the same shape: it
  repeats the EE 1427 report behind F-GAME-61 on the
  pre-tuning build. The tuning (guardian hp 6 → 30,
  phases at the thirds; producer commit d28ccb5,
  demo88, EE 1444) is built and merge-ready; no build
  carrying it has reached Will's hands. F-GAME-61
  closes only on his played verdict on a tuned build,
  and that verdict is still owed.
- Item 2 (phantom monsters) is DIFFERENT, and the
  difference matters. It repeats the EE 1361 report
  behind F-GAME-44 — but this time both deltas the
  fixture rides on were IN the played build: bubble
  separation shipped EE 1390, and the accel motion
  model shipped in this very build (EE 1440). The
  fixture's check is a played-path check; it was
  never exercised on any ship — every status the
  fixture has carried since EE 1364 rests on unit and
  record evidence — and the played path has now
  FAILED it. Per the acceptance-fixture discipline,
  a repeat failure means the fixture was not actually
  run: this is recorded as a process defect and
  escalated in the fixture itself. The separation
  rule bars a monster from the fox's CELL; the played
  failure says damage still arrives from monsters he
  cannot see or target, which is a wider surface than
  the cell rule — the recon below ranks the candidate
  mechanisms on the current lineage.
- Item 3 (the convoluted approach) is new direction:
  it is not the fight (F-GAME-61) and not the exit
  (F-GAME-60) — it is the way IN. Reaching the first
  boss should be "an easy walk in the park". It is
  inscribed as F-GAME-66; the route recon below names
  what the current approach actually asks of a
  first-time player.

## Fixtures

- F-GAME-60 — annotated (EE 1445): repeat reported on
  the EE 1440 build, which predates the fix (in
  production); played-path verification still owed on
  the first build carrying the fix.
- F-GAME-61 — annotated (EE 1445): same, for the boss
  tuning.
- F-GAME-44 — annotated (EE 1445): REPEAT FAILURE,
  played path; escalated as a process defect (the
  played-path check must be exercised at the next
  ship carrying monster work, not assumed).
- F-GAME-66 — inscribed OPEN (EE 1445): reaching the
  Hall and its first boss is an easy, direct walk —
  the approach's reachability and simplicity, distinct
  from F-GAME-61's fight difficulty.

## Recon (EE 1445, read-only, EE 1440 tree)

Evidence class: read-back on the hub tree
~/nf-repo/builds/demo86 (the EE 1440 shipped tree
Will played; exo cb394e9). Diagnosis only — no code
was changed.

### Item 2 — phantom monsters: mechanisms ranked (F-GAME-44)

Subspace monsters have no Y coordinate at all — px/py
are cell-plane axes (world.js:2249 spawn record); Y is
invented at render time in monsterWorldPos. The fight
layer therefore cannot see vertical separation, and
several of its rules cannot see the fox's view. Five
candidates were tested against the code:

1. (b) VERTICAL SEPARATION — PROVEN POSSIBLE,
   strongest evidence. The fight resolution is purely
   2D: _fightTick (world.js:2439) computes dist as the
   Chebyshev distance over cell x/z only — no Y term
   anywhere in the function. Damage gates are that 2D
   distance plus the monster's own facing arc (lunge
   world.js:2458; spit/shadow-spit world.js:2460–2467,
   ranges 9–12 cells). The view half adds no vertical
   check: stepFightEvents (game3.js:5787–5799) applies
   ev.damage via hurtPlayer gated only on alive +
   same realm, and hurtPlayer (game3.js:5659–5676)
   checks only the invulnerability timer, the Arrival
   ward, and the Ward Charm. Two sibling paths DO
   check vertical — contact (game3.js:5847–5849,
   |dy| >= 2.1 refuses) and the guardian slam
   (lowEnough, floorY + 2.6) — proving the omission is
   local to fight actions. The Hall makes it concrete
   both ways: DUNGEON (world.js:346–355) floorY 4 /
   ceilY 10 under a surface standing at 20–24
   (world.js:948–949), same realm. Downward: the
   guardian wakes on 2D distance alone (stalk at
   distC <= 6, world.js:2511–2515), so a fox walking
   the hill ABOVE the Hall wakes the Shadow, which
   shadow-spits (range 12) up through the ceiling —
   while strikeTarget (game3.js:6253–6273) ray-casts
   from the eye and can never reach a centre rendered
   ~15 blocks below (game3.js:4762–4767). Upward: a
   surface kind on the hill engages on the same 2D
   radius (world.js:1698–1706) and spits down through
   the floor, its mesh at surface height, invisible
   from inside the Hall and equally unanswerable.
   Smallest fix shape: one gate in stepFightEvents
   before hurtPlayer — skip damage when the fox's
   feet Y differs from monsterWorldPos(m).y by more
   than ~2.5 blocks (mirroring contact's 2.1 / the
   slam's 2.6); 1–2 lines.
2. (d) BEHIND-THE-FOX BLIND SPOT — PROVEN POSSIBLE.
   Every arc check reads the MONSTER's heading, never
   the fox's view (world.js:2450, ±60°; the hunt turns
   the heading toward the fox, _turnMonster, so a
   monster behind the fox passes its own arc gate by
   construction while sitting outside the camera
   frame). Contact damage has no facing or view
   condition at all: checkMonsterContact
   (game3.js:5840–5864) needs only familiarSeen,
   horizontal dx²+dz² < 1.5 (~1.22 blocks), |dy| < 2.1,
   and the 350 ms dwell. Contact is reachable at
   F-GAME-44's minimum separation: the bubble forbids
   only the candidate CELL equalling the fox's cell
   (_monsterEnterable, world.js:2060–2066), while the
   continuous centre is checked by Math.round
   (world.js:2006–2009) — centre-to-fox distance can
   fall well under the 1.22-block contact threshold.
   The fox's offence is the mirror: strikeTarget only
   finds monsters along the eye ray, so a monster
   directly behind at closest approach damages the
   fox while untargetable until he turns. It is
   rendered — just never in frame. This matches
   "can't target/see" as experienced, with no
   invisibility involved. Smallest fix shape: in
   checkMonsterContact, require the monster in the
   fox's front hemisphere (one dot product) before
   the dwell starts/continues, or clear contactDwell
   when the monster leaves the view cone.
3. (c) INTEGRATOR CENTER-SAMPLING — PLAUSIBLE
   (mechanism proven, no specific instance staged).
   The constraint pass samples only the rounded
   candidate cell (world.js:2006–2009, axis-projection
   slide 2009–2019); the sub-cell position is never
   checked, so the body can overlap ~1 block into a
   refused cell. "Enterable" is not occupancy:
   _monsterPassable (world.js:2088–2100) for surface
   kinds is only a ground-height delta <= 3 — no test
   for solid blocks at body height; for the guardian
   only the dungeon bounding box. And a real
   render/sim divergence: passability reads the
   EDITED ground (groundHeightAt, world.js:2110+)
   while the mesh Y reads UNEDITED generation
   (monsterWorldPos, game3.js:4764–4766, heightAt + 1)
   — after any carving/building a monster can stand
   on edited ground in subspace while its mesh renders
   sunk inside (or floating off) the edited geometry,
   mechanically live (2D strike range, mechanism 1)
   the whole time. Smallest fix shape: monsterWorldPos
   reads the same edited height the passable rule
   reads (one line); occupancy proper would add a
   body-height block test in _monsterPassable.
4. (a) THE FLICKER — EXCLUDED for its own strikes.
   monsterVisible (world.js:2332–2335) is
   visibility-only by the code's own word, and
   engagement pins visibility: _fightTick runs only
   for engaged/aggro monsters (world.js:1853), and
   monsterVisible returns true for engaged BEFORE the
   flicker rule (world.js:2326); phases stop advancing
   while engaged (world.js:1667). Contact is likewise
   gated on familiarSeen. A faded flicker is a
   transit/search-phase flicker and deals no damage
   in those phases. ONE RESIDUAL, recorded as an
   aggravator: the flicker is omitted from the
   disengage kind list (engage includes it,
   world.js:1698; disengage lists only surface/husk/
   bracehold/undercut, world.js:1723; the login-guard
   clear at world.js:2192 has the same omission) —
   once engaged, a flicker never lets go by distance,
   so its fight clock feeds mechanisms 1 and 2
   indefinitely until it is killed or the realm is
   left. Fix shape: add "flicker" to the kind list at
   world.js:1723 (one word).
5. (e) RENDER CULLING vs SIMULATION SCOPE — EXCLUDED
   as a scope mismatch. tick() iterates ALL monsters
   (world.js:1658), skipping only dead/wisp/other-
   realm; syncMonsterMeshes (game3.js:4798–4802)
   likewise iterates all in-realm alive monsters and
   meshes each on first sight — no draw-distance or
   scroll cull in either direction. Existence,
   simulation, and meshing all begin at the same
   scroll-open spawn (world.js:1256–1299).

Net read: the phantom does not need invisibility.
Mechanism 1 lets damage cross floors the fox cannot
see or answer through — in the Hall, in both
directions — and mechanism 2 lets a closest-approach
monster damage him from directly behind his view
while his own strike ray cannot find it. F-GAME-44's
cell rule governs neither: it bars co-location, and
both mechanisms operate from legal cells.

### Item 3 — the Hall approach, as coded (F-GAME-66)

The intended route on the EE 1440 tree:

1. Spawn at Arrival, Nova scroll (0,0), blocks (8,8)
   (world.js:167–172; game3.js:167).
2. Joy's GUIDE (game3.js:7961–8090) runs a strict
   sequence: wake → controls → move/jump → instrument
   → the bridge tune 1,4,9 to Ashfall → 1,4,9 back
   home → handover → just-in-time steps in order:
   kill the training wisp and take the Star Lance →
   chisel a block → flip gravity → draw a triangle
   gesture. Only then does the quest step surface
   (game3.js:8065–8080, when: gestureUsed): "East, to
   the Unexpected Hall. Reach the Deep Stone."
3. Walk east across scroll (0,0) to the hill over the
   Hall; a golden beacon + waypoint diamond mark the
   shaft while the quest is unfinished
   (game3.js:5118–5179). The telling door at (13,10)
   is scenery on this path, not a gate
   (game3.js:4134–4143).
4. The only way down is the 3×3 entrance shaft at
   blocks x44–46 / z30–32 (DUNGEON, world.js:346–355):
   climb the hill, find the shaft mouth, drop ~10–16
   blocks of open air into the dark. Shaping anywhere
   else over the Hall is refused as "sealed-route"
   (world.js:3211–3217).
5. Inside: BEAT-barrow fires on entry
   (game3.js:11349–11351); the guardian waits at
   blocks (55,39) and wakes at <= 6 cells; the Deep
   Stone goal sits just past it at (60,6,35)
   (world.js:2776–2788).

No key, locked door, or item requirement gates any
of this — the Lance and Fox Vision are advantages,
not keys. The convolution is sequencing and
legibility, not locks:

- The guide buries the Hall last: a full Ashfall
  round-trip (two tune crossings) plus four sequential
  tutorials stand between spawn and the quest
  objective even being STATED. Following Joy — the
  only narration there is — the first boss reads as
  the end of a tutorial syllabus, not a walk east.
- The entrance is a hole in a hilltop, not a door:
  no ground-level entrance exists; the player must
  climb the hill, locate a specific 3-block-wide
  shaft mouth on a raised, noisy surface, and drop
  blind into the dark — while the sealed-route rule
  refuses the intuitive alternative (digging down
  anywhere else over the footprint).
- The beacon marks the shaft from across Nova, but
  the final metres at the hill are unmarked search.

The F-GAME-66 design question this leaves for the
approach redesign's design pass: is the fix to
UNGATE the Hall in the guide's sequence (state the
quest from the start; let the tutorials be
just-in-time where they are used) and to give the
Hall a legible ground-level approach — or is the
shaft-drop itself the intended rite, kept, with only
the guide's sequencing and the hilltop search
removed? The fixture bars the outcome (an easy,
direct walk); which of those shapes carries it is
the design pass's question, recorded here, not
decided by recon.
