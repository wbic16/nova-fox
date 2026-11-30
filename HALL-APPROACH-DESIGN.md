# Nova Fox — the Hall Approach Redesign (F-GAME-66)

Will's bar (EE 1445, verbatim): "getting to the Hall is too
convoluted - first boss should be an easy walk in the park to reach"

Fixture: F-GAME-66 in
~/workspace/nova-fox-restructure/ACCEPTANCE-FIXTURES.md — reaching
the Hall and its first boss is an easy, direct walk. This fixture
bars the APPROACH only: F-GAME-61 bars the fight once the boss is
reached, F-GAME-60 bars the exits. Neither is this design's subject.

DESIGN ONLY (EE 1446). No code, no build, no staging. The build
dispatches separately, after this pass.

Sources, all read back this pass (evidence class: read-back):
- The fixture (F-GAME-66) and the route recon in
  ~/workspace/nova-fox/FEEDBACK-PLAY-EE1440.md, Item 3.
- The EE 1440 tree Will played: hub ~/nf-repo/builds/demo86
  (exo cb394e9 lineage, NF_SHIP_EE:1440). Every line range cited
  below was re-read on demo86 this pass; where the recon's ranges
  had drifted or were incomplete, what was actually read is cited
  and the difference is named.

---

## 0. The ground record the design stands on (demo86, verified)

- Spawn: Arrival, Nova scroll (0,0), blocks (8,8)
  (world.js:167–172 ARRIVAL; game3.js:167).
- The GUIDE (game3.js:7961–8090) is one strict sequence, advanced
  in array order by guideAdvance(): wake → rifts (controls) →
  move/jump → numbers (instrument) → bridge (tune 1,4,9 to
  Ashfall) → ashfall (1,4,9 back home) → handover → four
  just-in-time steps in fixed order — fight (kill the training
  wisp, take the Star Lance), mark (chisel a block), gravity
  (flip G), gesture (triangle) — and only then quest
  (game3.js:8072–8080, `when: () => state.gestureUsed`), whose
  hint is the first statement of the objective as a guide step:
  "East, to the Unexpected Hall. Reach the Deep Stone."
- Two surfaces already state the quest ungated, verified this
  pass — the convolution is in the guide and the objective line,
  not in every surface:
  - The status board's quest line reads "The Deep Stone waits in
    the Unexpected Hall, east of Arrival." unconditionally
    whenever the quest is unfinished (game3.js:8563–8565, and
    the board status text at game3.js:8624).
  - The golden beacon + waypoint diamond are NOT guide-gated in
    code: stepWaypoint's show condition is realm == nova &&
    !questDone && !playerInHall() (game3.js:5144–5179; beacon
    built by buildHallBeacon, game3.js:5123–5143). They mark the
    SHAFT (DUNGEON.shaftX/shaftZ), and the diamond hides within
    7 blocks of the shaft — so the final metres, at the hilltop,
    are exactly where the marking stops.
  - The objective line IS gated: updateObjective()
    (game3.js:8202–8225) shows per-step text ("walk, and jump
    once", "play the bridge tune: 1, 4, 9", …) and only reaches
    "the Deep Stone, east of Arrival" at the quest step (or when
    the guide is done).
- The Hall (world.js:346–355, DUNGEON): footprint x40–63 /
  z26–45, floorY 4 (interior floor top; the fox stands at y 5),
  ceilY 10, the Deep Stone at (60, 6, 35), the guardian's cell
  at Life-cell (27, 19) — blocks (55, 39) per the recon. The
  ONLY entrance is the 3×3 shaft at x44–46 / z30–32.
  dungeonBlockAt (world.js:3770–3807) carves the shaft open
  above the ceiling and lays its foothold spiral there; the
  hall's walls are brick at the footprint border for
  floorY < y <= ceilY+1; the interior is floor brick at floorY,
  ceiling brick at ceilY+1, pillars on a deterministic grid.
- The hill is real geometry: heightAt adds +7 over the footprint
  expanded by 2 (world.js:948–953, the barrow raise). Measured
  this pass by executing heightAt on demo86: along the Deep
  Stone's own row, z=35, the ground rises gently from 12 at x=8
  to 17 at x=37 — and x=34, 35, 36, 37 all stand at exactly 17 —
  then jumps to 24 at x=38 (the barrow's edge). The shaft's
  centre column stands at 22. The hall floor stands at 5. Any
  entrance therefore has to lose ~13 blocks of height between
  the meadow and the hall floor; the shaft loses them as a blind
  vertical drop, which is the experience this fixture bars.
- Shaping protection (world.js:3191–3218, geoEditRefusal): edits
  inside the Hall's volume (footprint × floorY..ceilY) refuse as
  "hall"; the Deep Stone and its pedestal refuse as "deepstone";
  a SOLID fill in the shaft's 3×3 above the ceiling refuses as
  "sealed-route" (world.js:3211–3217) — "that would seal the way
  down — it will not shape" (game3.js:6121 and siblings). These
  are player-edit refusals judged before an edit is carved; the
  Hall's own built geometry is written by dungeonBlockAt on the
  generation path, not through this gate.
- Entry beat: BEAT-barrow fires when the fox's block column
  first crosses into the footprint — `inDungeon(bx, bz)` edge,
  with NO y condition (game3.js:11347–11353) — plus the
  hallEnter banter at the same site. playerInHall() is the
  stricter test (world.js:581–585, inTheHall: inside the
  footprint AND floorY−2 < feetY < ceilY) and gates Fox Vision
  and the beacon's hide, not the beat.
- The telling door (game3.js:4134 ff.): a standing door east of
  Arrival at blocks (13, 10) — "fixed scenery, NOT a rift …
  this door never moves and carries nobody anywhere", a frame
  with a warm light in it, in the game's hover/panel idiom.
  It is the established visual language for "a door that means
  something" on this exact walk east.

One defect-shaped observation, recorded for the build, not
designed around silently: buildHallBeacon positions the beacon
group at `DUNGEON.surfaceY` (game3.js:5137), but the DUNGEON
record as defined (world.js:346–355) has no `surfaceY` field.
The build's re-aim (§2) must read back what the beacon's y
actually resolves to on the played surface and anchor the
re-aimed beacon explicitly; this pass asserts nothing about
whether the current beam renders at its intended height.

---

## 1. THE UNGATING — the quest is stated plainly and early

Design decision: the Hall quest becomes the game's stated
objective from the opening exchange. Everything that currently
stands in front of its statement becomes enrichment that runs
alongside the walk, never in front of it.

### 1.1 When and where the quest is stated

- **Joy's opening (the wake step, game3.js:7963–7969).** The
  wake step gains one line, in Joy's voice, naming the quest in
  the game's own words: east of where the fox woke stands the
  Unexpected Hall; deep inside it lies the Deep Stone, a piece
  of Nova Prime's Heart; that is where the fox is going. (The
  quest step's existing long line at game3.js:8076 already
  carries this content; the opening line is its short form.
  Final wording is a build detail inside this shape, not a new
  ruling.)
- **The objective line (updateObjective, game3.js:8202–8225).**
  From the first frame of the guide — not from the quest step —
  the objective reads the Deep Stone objective ("the Deep Stone,
  east of Arrival", the string the quest step already uses).
  Per-step teaching hints stay where they belong: in the guide
  panel's own hint field, which already exists per step. The
  objective never again displays a tutorial task in the quest's
  place.
- **The quest tracker / status board.** No change needed, and
  the build must not regress it: the board's quest line already
  states the Hall from boot (§0). The build pins that it still
  does after the GUIDE changes.
- **The beacon state.** No gating change is needed or permitted:
  the beacon + diamond already show from boot while the quest
  is unfinished (§0). The redesign re-aims them (§2.3); it does
  not add, and must not add, any guide-step condition to their
  show condition.
- **The quest step itself (game3.js:8072–8080)** moves from
  last-in-sequence to immediately after handover, and its
  trigger changes from `when: () => state.gestureUsed` to:
  the handover has completed and the quest is unfinished. It
  becomes Joy's closing word of the opening — "the map is
  yours; the Hall is east" — not a diploma for finishing the
  syllabus. Its recorded beat N-08 (GUIDE_BEATS,
  game3.js:1657–1660) stays attached to this step (see the
  open question in §5 about the beat's placement).

### 1.2 The opening sequence after the redesign

wake (now carrying the quest statement) → rifts (take control)
→ move/jump → handover (closing word = the quest step, §1.1).
That is the whole prerequisite chain: wake, controls, feet,
handover. A player who does nothing but follow Joy is then
standing at Arrival with the quest stated, the objective
reading the Deep Stone, the beacon lit, and the walk east open.

### 1.3 What becomes enrichment, and what triggers each piece

None of the following gates the quest statement, the objective,
the beacon, or the approach. Each keeps its existing
just-in-time trigger shape wherever the code already has one;
the change is that they stop being links in one ordered chain
(the GUIDE array's order + guideAdvance's single-step
progression) and become independently triggered steps. The
build chooses the mechanism (independent JIT list vs. reordered
array with per-step `when`); the design fixes the triggers and
the non-gating.

- **Numbers / instrument (was step 4).** Enrichment. Trigger:
  the first number-key press after the handover — the player
  discovers the instrument by touching it, and Joy explains
  what they just did. (Its current `until`, notesPlayed >= 1,
  already fits this reading.) Also offered, unprompted, from
  Joy's handover line as an invitation — an offer, never a
  requirement.
- **Bridge tune + Ashfall round-trip (was steps 5–6).**
  Enrichment, chained to the instrument step as today (the tune
  is taught once the instrument is known): trigger = the
  instrument step completes, at which point Joy offers the
  bridge tune 1,4,9 and the Ashfall visit as the game's second
  horizon — explicitly framed as "when you're ready", with the
  Hall already stated as the first. A player who never takes
  the round-trip loses nothing on the Hall route: no tune is
  used anywhere on it (§2).
- **Fight — the training wisp + the Star Lance (was JIT step
  1).** Enrichment. Trigger unchanged: `nearestMonsterDist()
  < 16` (game3.js:8021) — it surfaces when a monster is first
  near, which on the walk east is the wisp in the spawn meadow
  or the first real thing the fox meets. The wisp, the Lance,
  and this step all stay exactly where they are (§3).
- **Mark — the chisel (was JIT step 2).** Enrichment. Trigger
  unchanged: the wisp has fallen (game3.js:8040) — the scar is
  on the ground and Joy teaches the chisel over it. A player
  who walks past the wisp meets this step whenever they first
  kill anything and the scar logic applies; if they never do,
  they never need it before the Hall.
- **Gravity — the G flip (was JIT step 3).** Enrichment.
  Trigger unchanged in shape: a block has been broken, or the
  fox has explored 40+ blocks past the handover
  (game3.js:8050–8052). It is first *needed* in inverted
  realms, far past the Hall; nothing on the Hall route flips.
- **Gesture — drawn tunes (was JIT step 4).** Enrichment.
  Trigger: the first right-mouse hold (a gesture attempt) after
  the handover, OR completion of the bridge enrichment,
  whichever comes first — it stops depending on the gravity
  step having fired (its current `when: () => state.flips >= 1`
  is the chain this redesign breaks). It is a second way to
  play a tune; the Hall route uses no tune at all.

### 1.4 What "ungated" is pinned to mean

The build's pins must be able to say, on a fresh profile:
quest stated at the wake step; objective = the Deep Stone from
the opening; beacon visible before any enrichment step has
fired; the fox can walk from Arrival into the Hall (§2) with
guideStep still inside the opening sequence. If any of those
reads a tutorial counter (wispKills, flips, gestureUsed,
notesPlayed), the ungating has not landed.

---

## 2. THE WALK IN — a ground-level entrance, marked end to end

### 2.1 The shape in one paragraph

East along the meadow on the Deep Stone's own row (z=35) the
ground is already a gentle walk — 12 rising to 17 over thirty
blocks, dead flat at 17 for the last four (x=34–37, §0). The
redesign keeps that walk and ends it at a door, not a hole:
**the Barrow Door**, a framed, lit doorway in the telling-door
idiom set into the barrow's western face at x=38, z=34–36,
standing on a paved forecourt at the natural ground (stand
y=18). Through it, a **lit gallery** descends inside the hill
in broad treads — one block down per two blocks east — crosses
the hall's west wall high, and continues as an open entrance
stair inside the hall's western end, landing on the hall floor
at x=50, z=35. From the landing the Deep Stone row runs
straight east: guardian at (55, 39), the Stone at (60, 6, 35).
The player walks in at ground level, walks down a lit stair
they can see the whole of, and is in the room. The shaft stays
(§2.5).

### 2.2 The geometry, in the world's own terms

All of this is built geometry on the generation path — a
PASSAGE extension of the dungeon overlay (dungeonBlockAt,
world.js:3770–3807), the same mechanism that carves the shaft
and lays the hall. Nothing here is a player edit, a rift, or a
teleport.

- **Forecourt.** Blocks x34–37, z34–36: the natural ground is
  already flat at height 17 (§0). The build paves the standing
  surface (a stone/brick top in the world's paving idiom) and
  sets two golden glow-posts flanking the door line at x=37,
  z=33 and z=37. No terrain is raised or lowered; the forecourt
  is a dressing of ground that already reads as a landing.
- **The Barrow Door.** At x=38, z=34–36, facing west: posts and
  a lintel in the telling door's construction (dark frame,
  warm light in the frame — game3.js:4144 ff. is the build's
  template), 3 wide × 3 tall of open air through the barrow's
  face. Its hover line names it in the game's hover idiom:
  the Unexpected Hall. Unlike the telling door — scenery that
  carries nobody anywhere — this door is the entrance, and its
  panel/hover says so plainly. (The telling door at (13, 10)
  is untouched; it stays scenery on the same walk east.)
- **The gallery.** A 3-wide passage, z=34–36, from x=38 to the
  landing at x=50. Its floor is a tread sequence: floor top
  starts at the forecourt's stand level (floor brick at y=17,
  stand 18) at x=38–39, then drops exactly 1 block per 2 blocks
  of eastward run, reaching floor brick at y=4 — the hall's own
  floor level — at x=50, stand y=5. Ceiling follows the treads
  at +3 of clear air, lit by golden glow blocks set in the
  gallery's south wall every 4 blocks (the beacon's gold,
  0xffd76a family — the route's color is the quest's color,
  end to end). Side walls are brick, the hall's own material.
  For x=38–43 the gallery is a tunnel through the barrow rock
  above the hall's ceiling; at x=40 it crosses the footprint's
  west border *above* the brick wall's top (the wall stands
  floorY < y <= ceilY+1; the gallery passes over it through
  rock the overlay carves); from about x=44 east the descending
  treads are inside the hall's airspace — the gallery becomes
  an open stair against the hall's west end, and the fox can
  see the whole room — pillars, guardian, the Deep Stone's
  glow at the row's end — before they reach the floor. That
  reveal is deliberate: the first boss is *seen* on the way
  in, at walking distance, not dropped onto.
- **The landing and the room.** The stair's last tread IS the
  hall floor at (50, 35). Nothing in the hall's interior
  changes: floor, ceiling, pillars, the Deep Stone and its
  pedestal, the Ward Charm's spot (52, 35 — world.js:650,
  on this same row, past the landing), the guardian's cell —
  all stand as demo86 lays them. The stair occupies the
  footprint's western interior columns (x44–50, z34–36) above
  the floor until it lands; the build must confirm no pillar
  of the deterministic grid ((x−x0) % 8 == 4 && (z−z0) % 9 == 5,
  world.js:3800) stands in the stair's run — on the z=34–36
  rows the z-term gives (z−z0) ∈ {8, 9, 10}, never 5, so no
  pillar intersects the passage rows; the build pins this
  rather than trusting this arithmetic.

### 2.3 How the path is marked, end to end

- **The beacon re-aims to the door.** buildHallBeacon /
  stepWaypoint (game3.js:5123–5179) currently target the shaft
  (DUNGEON.shaftX/shaftZ). The redesign adds the entrance to
  the DUNGEON record (doorX/doorZ at the forecourt, x=38,
  z=35) and the beacon + diamond target the DOOR while the
  quest is unfinished. The diamond's hide rule (within 7
  blocks) now triggers at the forecourt — i.e., the marking
  persists through the final metres and goes quiet when the
  player is standing in front of the door, not when they are
  standing on a hilltop somewhere above the room. The beacon's
  vertical anchor must be read back and set explicitly (§0's
  surfaceY observation): the beam stands over the door at the
  forecourt's ground, visible across Nova exactly as the shaft
  beam is today.
- **Ground marking along the walk.** Golden glow-posts —
  small lit posts in the beacon's gold — stand on the natural
  ground south of the z=35 line at x=16, 24, 32 (z=37), each
  visible from the last: a dotted line on the ground that
  agrees with the diamond in the sky. They are scenery in the
  telling-door register (posts on the terrain, no leveling),
  and they go dark / are removed with quest completion on the
  same condition that hides the beacon (!questDone). The
  build may place them through the placed-things idiom or the
  generation overlay; the design fixes their positions and
  their condition, not their mechanism.
- **Inside the gallery,** the wall glow blocks (§2.2) carry
  the marking to the landing; there is no branch, no junction,
  and nothing to search: the passage has one direction.

### 2.4 What the walk asks of the player

Ordinary walking, and nothing else. Flat meadow east; a flat
forecourt; a doorway at ground level; a descent in 1-block
treads — going down, gravity settles each tread under the
fox's ordinary step; coming back up, a 1-block tread is a
smaller rise than the 3-block rise the played slope checks
already cross on foot (F-GROK-10). No hill climb (the forecourt
is at the meadow's own level; the barrow's top is never
visited), no drop (no open fall anywhere on the route — the
gallery's largest single descent is 1 block), no tune, no
tool, no key, no item. The fox can make this walk bare-pawed,
in either direction, the moment the game opens.

### 2.5 The shaft remains — a discovery, not the route

The 3×3 shaft at x44–46 / z30–32 is NOT removed, filled, or
demoted in the geometry: dungeonBlockAt keeps carving it and
laying its foothold spiral, and the F-GAME-60 fix (foothold
spiral extended to the hall floor, producer commit f5511e3,
tree demo88 — recorded in F-GAME-60's status, EE 1443) already
makes it two-way on the first build that carries that fix.
Under this redesign the shaft becomes what it should have
been: a discovery for a player exploring the hilltop, and a
shortcut second entrance for a player who knows it — never
the only way in, and never the marked way in. The beacon no
longer points at it (§2.3); nothing else about it changes.

### 2.6 The sealed-route rule, and the new route's protection

The design does not propose anything geoEditRefusal forbids,
because the refusal governs *player edits* and the gallery is
*built geometry* (§0) — the same distinction that lets
dungeonBlockAt carve the shaft through rock the player may
not fill. But the new route must receive the same protection
the shaft has, or a player could seal the easy way in and
re-create the convolution by hand. The build therefore
extends geoEditRefusal (world.js:3191–3218):

- A solid fill anywhere in the gallery's volume (the PASSAGE
  extent: x38–50, z34–36, from each tread's floor to its
  ceiling) refuses as **"sealed-route"** — the existing name
  and the existing player-facing line ("that would seal the
  way down — it will not shape"), now covering both ways in.
  This closes a real gap in the current rule: the gallery's
  span above the hall's ceiling (x38–43, and x44–50 above
  ceilY) sits outside today's "hall" volume refusal, so
  without this extension those cells are freely fillable.
- Carving the gallery's floor treads, walls, or the door's
  frame cells refuses under the same treatment the hall's own
  structure receives (the "hall" refusal class) — the passage
  is built place, not terrain, in the refusal's own words.
- The shaft's existing sealed-route clause (world.js:3211–
  3217) is untouched, and the Deep Stone / hall-volume clauses
  are untouched. The existing pins at test3.mjs:4049–4066 must
  pass unedited; the gallery clauses are new pins beside them.

### 2.7 The entry beat on the ground entrance

**BEAT-barrow fires on the ground entrance exactly as it does
on shaft entry — by construction, not by new code.** Its
trigger is the inDungeon(bx, bz) edge (game3.js:11347–11353):
the fox's column crossing the footprint border at x=40. The
gallery crosses that border (high, over the wall, §2.2) just
as the shaft drop crosses it (at x44–46, falling past the
ceiling). The hallEnter banter at the same site fires with it.
The build pins: entering via the gallery fires BEAT-barrow
once, on the crossing; entering via the shaft still fires it
once; re-entry does not re-fire (the existing edge logic).
Fox Vision is unaffected in kind: inTheHall (world.js:581–
585) becomes true once the fox descends the stair below
ceilY — a few treads before the landing — and on the hall
floor, exactly the sense's designed ground; the toggle
(world.js, foxVisionToggle; game3.js:6616) is untouched.

---

## 3. THE GUIDE SEQUENCE'S REWARDS — nothing silently removed

Inventoried from the code this pass. The headline finding:
**the guide sequence grants almost nothing directly** — its
steps point at things the world already holds. Ungating the
sequence therefore strands no reward, provided each pointer
survives as enrichment (§1.3). Item by item:

- **The Star Lance** — NOT granted by the guide. It is a
  world-placed item standing in the spawn meadow at blocks
  (15, 12) (world.js:647, ITEM_SPOTS; def world.js:620–625:
  range 7.5, damage 2), takeable by walking over / picking it
  up at any time (game3.js:5258: ownsLance = true, weapon =
  "lance"). The fight step's text (game3.js:8026) only directs
  the fox to it. **Fate: unchanged** — same spot, same pickup;
  the enrichment fight step keeps pointing at it; a player
  walking east to the Hall passes within a few blocks of it
  and may take it or not. It was never a key (§0 of the recon:
  no item gates the route) and stays an advantage, not a gate.
- **The Small Sword** — likewise world-placed at (11, 10)
  (world.js:646), never mentioned by the guide at all.
  **Fate: unchanged**; recorded here only so the inventory is
  complete.
- **The training wisp kill** — grants no item and no currency
  that this pass could verify: the kill sites (game3.js:6192,
  6327) increment state.wispKills and write the wisp's scar to
  the geometry record (the mark step reads that scar,
  game3.js:8038–8047). **Fate: unchanged** — the wisp stays in
  the spawn meadow (spawned at game3.js:171–174), harmless as
  designed; its kill remains the trigger for the mark
  enrichment step.
- **Fox Vision** — NOT a guide reward and NOT granted anywhere
  in the sequence. It is a location-gated sense: it can only
  be toggled ON inside the Hall (world.js:590–594,
  foxVisionToggle; game3.js:6616), and BEAT-barrow's line is
  its narrative setup. **Fate: unchanged** — it is earned by
  reaching the Hall, which this redesign makes easier, and it
  works identically however the fox entered (§2.7).
- **Credits / flux** — no credit or flux grant exists anywhere
  in the GUIDE, the quest step, or the wisp path (the purse's
  credits come from the generator/solver economy, a different
  system entirely). **Fate: nothing to move** — recorded as
  verified-absent so a later reader does not hunt for a grant
  that was never there.
- **Narration beats N-01…N-09** — GUIDE_BEATS
  (game3.js:1657–1660): wake N-01, rifts N-02, move N-03
  (scheme variants), numbers N-04, bridge N-05, ashfall N-06,
  gravity N-07, quest N-08, done N-09; fight, mark, gesture,
  and handover carry NO recorded beat (null — text-only steps).
  **Fate: every beat stays attached to its step**, wherever
  §1 moves the step — N-04/N-05/N-06 ride the instrument and
  bridge enrichment, N-07 rides the gravity enrichment, N-08
  rides the quest step to its new post-handover position. No
  beat is dropped, re-recorded, or re-ordered against another
  beat in this design. (Whether N-08 may move earlier is
  Will's question — §5.)
- **Tutorial completions themselves** — guide progression is
  persisted per game (saveGuide/restoreGuide,
  game3.js:8156–8175; localStorage "nova-phox-guide").
  **Fate: kept** — enrichment steps keep completing and being
  remembered exactly as steps do today; what changes is only
  that quest surfaces (§1.4) never read their state. The
  build must not reset or orphan an in-progress saved guide:
  a save mid-sequence resumes into the new shape with its
  completed steps still completed (the build names its
  migration, even if the migration is "step ids are stable,
  order is not load-bearing").
- **Quest-completion rewards (NOT approach rewards, recorded
  so they are not mistaken for gates)** — reaching the Deep
  Stone sets questDone and hatGranted (world.js:2776–2789,
  checkQuest): the Deep Stone Hat, granted in the log and worn
  in the view (game3.js:8312, 8509), BEAT-quest, and the GUIDE
  done step's "You've unlocked a Bundle" line
  (game3.js:8082–8088). **Fate: unchanged, all of it** — these
  are the quest's prizes at its end, and this design touches
  neither the Stone, the check, nor the prizes.

---

## 4. HOT FILES — what the eventual build expects to touch

One section, for later producers to design around:

- **game3.js — GUIDE + quest surfacing:** the GUIDE array
  (7961–8090): wake step gains the quest line; quest step
  (8072–8080) moves to post-handover with its new `when`;
  fight/mark/gravity/gesture steps become independently
  triggered (§1.3 — gesture's `when` is rewritten, the others
  keep theirs); guideAdvance / renderGuide / saveGuide as
  needed for order-independence + save migration (§3).
  updateObjective (8202–8225): the Deep Stone objective from
  the opening. GUIDE_BEATS (1657–1660): no change expected
  unless Will rules on §5's beat question.
- **game3.js — beacon / waypoint:** buildHallBeacon
  (5123–5143) and stepWaypoint (5144–5179): target changes
  from shaft to door coordinates; the beacon's y anchor is
  read back and set explicitly (§0 observation). The entry
  beat site (11347–11353) is NOT expected to change — §2.7 is
  a pin, not a patch.
- **game3.js — placed scenery:** the Barrow Door + forecourt
  posts + route glow-posts, built in the telling door's
  construction idiom (buildTellingDoor, 4134 ff.) with a hover
  name; the telling door itself untouched.
- **world.js — DUNGEON / entrance geometry:** the DUNGEON
  record (346–355) gains the entrance (door/passage extents);
  dungeonBlockAt (3770–3807) gains the PASSAGE branch
  (forecourt paving is view-side or overlay — build's choice;
  the gallery carve, treads, walls, ceiling, and wall-crossing
  are overlay work) with precedence over the wall and pillar
  branches on the passage rows; heightAt's barrow raise
  (948–953) is NOT changed — the gallery carves through the
  raised rock, it does not lower the hill.
- **world.js — sealed-route interplay:** geoEditRefusal
  (3191–3218): two new clauses per §2.6 (gallery fill →
  "sealed-route"; gallery structure carve → "hall" class);
  every existing clause byte-identical in behavior.
- **test3.mjs — pins:** new pins for §1.4 (ungating), §2.2
  (passage geometry: tread sequence, landing == hall floor,
  no pillar in the run, door air), §2.6 (the new refusals),
  §2.7 (BEAT-barrow on gallery entry); existing pins at
  3400 (beacon source shape) and 4049–4066 (geoEditRefusal)
  are the expected re-pin / no-re-pin boundary — the build
  names any re-pin it makes, none silent. (Verified this
  pass: test3.mjs carries no GUIDE-order pins — the two
  "guide" hits are unrelated — so the GUIDE rework's pin
  surface is new pins, not re-pins.)
- **Not touched:** the shaft branch of dungeonBlockAt (except
  as the F-GAME-60 fix already touches it on its own branch),
  checkQuest, ITEM_SPOTS / ITEM_DEFS, foxVisionToggle /
  inTheHall, the guardian, the Deep Stone, NARRATION.md.

---

## 5. OPEN QUESTIONS FOR WILL — flagged, not decided here

1. **The descent itself.** The world's geometry forces any
   walk-in to lose ~13 blocks between the meadow (stand 18 at
   the barrow's face) and the hall floor (stand 5). This
   design spends that descent as a lit, broad, 1-block-tread
   stair the fox simply walks down — no drop, no climb, no
   search. If "a walk in the park" for Will means *no descent
   at all*, the alternative is not a tweak but a world change
   (raise the Hall, or move it out from under the hill), and
   that is his call to make before the build, not the build's
   to approximate.
2. **The Ashfall round-trip's home.** This design moves the
   bridge/Ashfall round-trip wholly into enrichment (offered
   after the handover, chained to the instrument step). If
   Will wants Joy's *default* guided path — for a player who
   simply follows her — to still visit Ashfall before the
   Hall, with the Hall merely ungated for everyone else, that
   is a different emphasis the record does not decide; the
   ungating (§1.4) is identical either way, only the offer's
   framing changes.
3. **N-08's placement.** The quest's recorded narration beat
   (N-08) currently plays at the quest step. This design keeps
   it there (the step moves to post-handover, §1.1), so the
   *opening* quest statement at wake is text-only. If Will
   wants the recorded beat itself at the opening, that moves
   a beat of his recorded script — his call, not the design's.

---

## 6. How F-GAME-66's check reads against this design

Played path, fresh profile, on the shipping build: spawn at
Arrival; read the quest in Joy's opening and in the objective;
follow the beacon/diamond and the ground posts east along
z=35; enter the Barrow Door at ground level; walk the lit
gallery down to the hall floor; reach the guardian and the
Deep Stone row — having used no tune, no tool, no jump-climb,
and no drop, with no tutorial completed. Then walk back out
the same way. The shaft, entered from the hilltop in a second
run, still works both ways (with F-GAME-60's fix aboard) and
still fires BEAT-barrow. That is the fixture's "easy walk in
the park", made executable.
