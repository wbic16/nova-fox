# WORKSHOP-LABORATORY-DESIGN — the Workshop as the laboratory: the experiment rig

Design pass EE 1656 (computed clock). Canonical home: design.6duml
(graph chapter 1.2.17, this text as Appendix M). This .md is the
working copy generated from Appendix M; the 6DUML is canonical.

**DESIGN ONLY for the rig; VERIFICATION for the room.** Leg 1 of
this pass spun the Workshop up and played it (§1 is evidence, not
design). The rig (§3–§4) is derivations (D-LAB-n) held for Will's
correction. No chemistry build lives here — the rig rides on the
chemistry model (Appendix L) and names every dependency it has.

Will's words (verbatim):

> "spin up the workshop, we'll run experiments in-game to
> dogfood the ui" (EE ~1660)
> "we'll experiment a bit" (EE ~1660)
> "chemistry works holographically, it's based upon all of the
> neighboring blocks and monsters and players. nonlocal effects
> within a 10 block radius" (EE ~1659)
> "flux capacitor?" (EE ~1762)
> "workshop crafted item" (EE ~1762)
> "the flux capacitor enables time travel, obviously.
> add book 7 for snapshots, which are produced
> automatically before major events." (EE ~1780)
> "deaths in book 7 and hardcore full snapshots in
> book 8" (EE ~1796)

---

## 1. The room as played — spin-up verification, EE 1655–1656

Played in the staged EE 1648 build (demo148) through the MCP
server on aletheia-core — real input events only, five sessions.
Traces: hub `~/nova-fox-mcp/evidence/ws-spinup{,2,3,4}-ee1655-trace.json`
and `ws-spinup5-ee1656-trace.json`; screenshots in
`~/nova-fox-mcp/shots/ws*`. What a player touches, as it
actually stands:

- **Entry works.** Tune 1-6-8 in Nova: the rift plants ~3.4 cells
  off, toast "A rift opens — The Workshop waits beyond it. Walk
  through." Walk through the ring and the fox arrives at the
  Workshop's Arrival (8.5, 15, 8.5), between the two crafting
  tables, toast: "The Workshop — two crafting tables, and the
  work as you left it. The ring home stands before you." The
  return ring stands in the room. Keying 168 inside plants a
  stay-rift (the stay-in-effect of the design) — the room cannot
  strand the fox.
- **One real defect found (F-GAME-119).** A rift plants at the
  *tuner's* feet level at a horizontal offset; where the ground
  at the ring stands one block higher, a fox standing in the
  ring's column one block above the ring's feetY **does not
  cross** — twice, steered crossings ended dead-centre on the
  ring with no crossing; the walk-through at ring level crossed
  at once. The crossing test is level-blind upward. This is the
  F-GAME-52 family's clumsiness in a new, precise shape, and it
  matters doubly now: the laboratory's door must not be the
  experiment's first confound.
- **The lights work, and they are a register, not a room.** The
  live binding is Quote ("Workshop lights", verified in the
  bindings surface and in play). Entry register followed the OS
  preference (the hub's headless browser reports light: the room
  opened white). Quote flips the **void** — sky/background —
  white ↔ black at once. But the room's *surfaces* do not follow:
  the floor is a dark grid and the bore is lined in bright
  crystal (world.js: the Workshop lines its bore in crystal) in
  both registers. As played, "all-white world" is true of the
  sky and false of the ground. F-GAME-47 stands PASS on Will's
  verdict — this is recorded as the room's played character, and
  §2 designs against the room as it is, not as the phrase reads.
- **The place as played:** arrival inside a crystal-lined bore
  chamber; flat floor at one level (arrival y = 15) running the
  scroll; movement free in every direction tested (6.8 cells
  walked, level constant); no monsters, no collectibles, no
  terrain — generation is the designed flat, and nothing rises.
- **The tables stand where the design put them** — blocks (5,8)
  and (11,8) flanking Arrival — and the use interaction is the
  telling-door idiom (click, or F while facing, within 3.5
  cells; both dispatch paths verified in the shipped source,
  no guide gate on either). The panel is the dig-carry record
  ("what the chisel breaks, you carry"). One of the two tables
  hides the place's own tune (F-GAME-56, shipped in this
  build's renderCrafting): which table is fixed per player
  from their holographic default coordinate, so in a *dialed*
  visit the reveal is reachable by any fox who uses the right
  table — the rescue visit's secrecy is carried by the rescue
  entry state (no toast, no name), not by the table.
  **Named limit of this verification: the panel was not opened
  in play.** Across the sessions the fox stood 2.2 cells from
  the west table's centre, faced it, and used both paths; no
  panel appears in the captured frames. The attempts are
  confounded — Joy's guide chain stood open through them (it
  is a chain: wake → rifts/helm → an action-gated *move* step,
  advanced by its DOM button, and it rides across a crossing
  unfinished), and the aim check's facing cone cannot be read
  through the MCP state surface, so harness aim under the
  software renderer cannot be separated from a game-side
  refusal. The evidence does not establish a defect, so no
  fixture is inscribed for it; it is the spin-up's one
  unverified surface, and the first thing a human-hand or
  seat-side session in the room should close. (The same input
  path struck, walked, tuned, crossed, and picked up the Star
  Lance mid-walk in session 5 — the verbs themselves answer.)
- **Absent, by ruling or by not-yet:** no recipes (Will's to
  rule — the panel shows materials, full stop); no monsters can
  be present (generation holds none, none rise); no Atlas (book
  5 is designed, Appendix N, unbuilt); no chemistry (VC-S1R is a
  proposal awaiting correction); no way to *arrange* blocks as
  an exhibit — carried blocks re-enter the world through the
  standing placement path, but the Workshop has no plot, no
  marks, no bench furniture beyond the two tables and the
  viewports of the identity design.

## 2. What the bench buys, and what it lacks

The Workshop is the laboratory because of three properties no
realm has together:

- **A composable field.** The holographic read (D-CH-11) takes
  the whole radius-10 neighbourhood as its input. Everywhere
  else, that field is whatever the world generated — terrain,
  trees, monsters wandering through. In the Workshop the field
  is *only what the experimenter put there, plus who stands in
  it*: flat, featureless generation means the field's block
  composition is an experimental choice, and changing one
  participant (a fox steps out of the radius; a monster —
  §2's gap — cannot yet be added) is a controlled variable.
  This is the property VC-S1R's replay protocol needs and no
  realm can give it.
- **Addresses as bench coordinates.** Chemistry reads addresses:
  the same arrangement two cells over is a different field
  (D-CH-3). A laboratory therefore cites its plots the way
  book 4 cites its traces — by address. DERIVATION (D-LAB-1):
  the bench is a named set of **plots** in the arrival scroll —
  cited floor addresses around Arrival where exhibits are
  placed — so an experiment is reproducible by citation: same
  plot, same placed materials, same act, same outcome, on any
  fox's client. The plots need no furniture to exist (an
  address is enough for a trace to cite); whether they are
  *marked* in the room (a floor inlay in the room's register)
  is a slice-level derivation, flagged — a mark is a tell, and
  tells are the game's idiom, but the mark's shape is not
  invented here.
- **A neutral sky, an honest floor.** The lights register gives
  the experimenter a white or black void at will — glint and
  warmth-tint tells (chemistry §5) read against the chosen
  register with no realm palette in the way. The correction
  from §1 stands: the *surfaces* are not neutral (crystal
  cyan, dark grid), so a tell that lives on a placed block
  reads against the block's own material, and a tell that
  lives in the air reads against the void. The rig's tells
  must be designed for the room as played, and the first
  experiment (§4) is where that gets tested, not assumed.

**The named gap — monsters.** D-CH-12 leaves what monsters
contribute open, and the bench cannot yet ask the question:
nothing brings a monster to 168 (rift carry is blocks; the
Workshop spawns none). DERIVATION (D-LAB-2, flagged, not
built): bench experiments cover the field's **blocks +
players** terms; the monster term is experimented on **in
the field** — the world as the second laboratory, where the
greeter pattern already assembles foxes around monsters —
until and unless Will rules a way to hold a monster at the
bench (a pen, a carried monster, a summoned exhibit are all
his to name; none is assumed). The Atlas's predictions
(Appendix N, D-AT-9) are exact for blocks and dated for
creatures for precisely this reason.

## 3. The experiment protocol — setup, run, read

DERIVATIONS (D-LAB-3 … D-LAB-6). An experiment is run by Will
or by a seat, in-game, through the game's own UI — that is the
dogfooding ruling: if the UI cannot carry an experiment, the
friction is the finding (this pass's F-GAME-119 is the first).

- **D-LAB-3 — setup is embodied; the table opens the record.**
  Two readings of the table's part, flagged: (a) the table as
  *declaration* — the panel arranges the exhibit (which carried
  materials go to which plot cells) without walking; (b) the
  table as *opening* — the exhibit is placed by hand in the
  world (carried blocks placed by the standing path, foxes
  standing where they stand), and using the table **opens the
  experiment**: the plot is cited, the act to be performed is
  named, the prediction (if the Atlas stands, Appendix N) is
  read. The design holds (b): arrangement by hand is the
  game's idiom (embodied, greeter-shaped), a panel that places
  blocks by menu would be a second, false game — and dogfooding
  exists to find out whether the embodied path carries the
  work. Under (b) the crafting panel gains an experiment
  register beside the materials list — the one UI addition
  this design proposes, shaped like the panel that exists.
- **D-LAB-4 — the run is one act.** An experiment's run is a
  single shaping event at the plot (D-CH-6: chemistry wakes
  only at events). Setup may take as long as it takes; the run
  is a press, a strike, a set. Anything that needs two acts is
  two experiments, and book 4 holds one trace each — the
  protocol's granularity is the trace's granularity.
- **D-LAB-5 — the read is the trace, recollected.** The
  outcome is read twice: in the world (what the fox sees —
  the landing, the third state, the tell) and in **book 4**
  (the trace: field digest, deciding readings, outcome at its
  addresses), recollected at the Atlas stand (Appendix N,
  D-AT-10) where prediction and actual stand side by side.
  Before the Atlas exists, the degraded read stands: the
  guide names the outcome after the fact (chemistry §5) and
  the trace is read in the record by the seats — flagged as
  the interim, not the design.
- **D-LAB-6 — an experiment is citable or it is anecdote.**
  Every run names: the plot address, the placed materials
  (by their addresses once placed — a placed block's vector
  is its new address's, D-CH-3), the participants in the
  field (foxes by number; monsters by kind and state, in
  field experiments), the act, and the trace's book 4
  address. A result that cannot be cited cannot be repeated,
  and a result that cannot be repeated is not a result —
  the falsifiable loop's rule, at bench scale.

## 4. The smallest first experiment session — "The Two Sands"

PROPOSAL, runnable the moment VC-S1R exists (and book 4's
write path with it). Named here so the first session is a
ceremony, not an improvisation:

1. **Carry in.** Dig sand in Nova (the chisel's carry), tune
   168, walk through. At the west table, open the experiment:
   plot cited (the bench plot west of Arrival — its address
   fixed at build time, D-LAB-1).
2. **Predict.** At the Atlas stand: zoom to the plot's press
   cell; read the field (placed nothing yet — the bench's
   own floor is the field's floor); note the forecast class.
3. **Arrange.** Place two carried sand cells at cited
   addresses inside the radius — one standing in the glint
   population (the tell, readable before the act). Re-read
   the prediction at the Atlas: the forecast now names its
   landing.
4. **Run.** One melt press at the press cell. Watch the
   landing: one extra cell, nonlocal, where the forecast
   said — or not.
5. **Recollect.** Book 4's trace at the Atlas, beside the
   prediction. Then the field-change half: a second fox (a
   seat) steps into the radius; twin press at the twin plot;
   the answer changes or it does not — VC-S1R's falsifier,
   run as the bench's first rite.

Pass shape: the trace's field digest matches the arranged
field; the landing matches the forecast's named set; the
field-change run's outcome differs exactly as the model
says. Any leg failing is a fixture, not a shrug — that is
what the laboratory is for.

## 5. Dogfooding is the method

The rig is exercised by its own users from the first day:
Will at the bench, the Claude seats and inklings through the
same UI (MCP is real input events; a seat's experiment is a
player's experiment). Every friction a run finds is
fixture-shaped with the observed behaviour quoted — the
spin-up's F-GAME-119 is the pattern. The laboratory's first
product is not a chemistry result; it is the list of what
the UI could not yet carry.

## 6. Dependencies, flagged in one place

- **VC-S1R** (or any chemistry slice) — no chemistry, no
  experiment. Awaiting Will's correction of D-CH-11…17.
- **Book 4's write path** (D-CH-20) — traces from the first
  run, or the read leg (§3) has nothing to recollect.
- **The Atlas** (Appendix N) — the prediction leg; the rig
  degrades to guide-naming without it (D-LAB-5).
- **Placement of carried blocks at cited addresses** — the
  standing carry/place path, exercised in the Workshop for
  the first time by §4; any friction there is a finding.
- **A monster at the bench** — NOT assumed (D-LAB-2); the
  monster term belongs to field experiments until ruled.
- **F-GAME-119 fixed** — the door should not be a variable.
- **The flux capacitor's recipe** — UNRULED (Will,
  EE ~1762): the item and its crafting home are ruled
  (§7); what the tables take to make it stands open in
  his name. Its function is no longer open here —
  ANSWERED (Will, EE ~1780): the flux capacitor enables
  time travel (§7, §8).

## 7. Crafted items — the register

The tables' panel today shows materials, full stop — no
recipes stand in the record (§1). This register names the
items Will has ruled into being as Workshop-crafted. It
records only what he ruled: where he has not spoken, the
record says so, in his name, so no later pass invents the
rest.

- **The flux capacitor** (Will, EE ~1762). Will asked
  "flux capacitor?"; told no such item exists — flux is
  only a resource, dropped by monsters and spent on
  power-ups, stored and generated by nothing — he ruled,
  verbatim: **"workshop crafted item."** The ruling is the
  item and its home: the flux capacitor is an item crafted
  at the Workshop's crafting tables. Two things stood
  open in his name; one is now answered:
  - **Recipe?** — UNRULED. The inputs and quantities the
    tables take to make it are Will's to rule; none are
    stated anywhere in the record, and none are assumed.
  - **Function?** — ANSWERED (Will, EE ~1780, verbatim):
    **"the flux capacitor enables time travel,
    obviously."** The function stands as he stated it —
    time travel — and nothing past his sentence is
    claimed here: how travel works, and what it answers
    to, is the book 7 entry (§8) and its flagged
    derivations, not this register.
  - **Mechanism?** — RULED (Will, EE 1840, verbatim):
    **"applies sequenced 6D alignments across a range
    of blocks over a period of 3-5 seconds - generating
    chain reactions not feasible without subspace
    control. The player is given a schematic view of
    unaligned subspace components and plays a game like
    tetris to align them - the better they do at
    packing, the stronger the effect is."** The
    mechanism of record stands as he stated it. What
    it does not decide: the **recipe** above stands
    UNRULED — the tables' inputs and quantities are
    still Will's to rule — and the book 7 derivations
    D-B7-3 (how travel uses a snapshot) and D-B7-4
    (the capacitor in hand; cost and limit) stand
    flagged, NOT answered by the mechanism: it rules
    how the capacitor works, not travel's use of a
    snapshot, nor the item's custody or price in use.
    Addendum (EE 1841): D-B7-3 is since ANSWERED by
    its own ruling — fork — not by the mechanism;
    D-B7-4 stands flagged as stated.
    Addendum (EE 1842): D-B7-4 is since ANSWERED by
    its own ruling — in hand, free to use — not by
    the mechanism.

## 8. Book 7 — snapshots (EE 1781)

RULING (Will, EE ~1780, verbatim, the complete message):

> "the flux capacitor enables time travel, obviously.
> add book 7 for snapshots, which are produced
> automatically before major events."

- **The allocation.** Book 7 of the world phext holds
  snapshots — a seventh book beside geometry (book 2),
  portals (book 3), chemistry traces (book 4), the
  player's Atlas (book 5), and the stars and galaxies
  (book 6). The book scheme now reads: 2 geometry ·
  3 portals · 4 chemistry traces · 5 the Atlas (the
  player's own) · 6 the stars and galaxies ·
  7 snapshots. (EE 1797: the scheme has since gained
  book 8 — full snapshots, Hardcore's — and this book
  has gained the death record; see the deaths bullet
  below and §9. The scheme now reads: 2 geometry ·
  3 portals · 4 chemistry traces · 5 the Atlas (the
  player's own) · 6 the stars and galaxies ·
  7 snapshots (incl. deaths) · 8 full snapshots —
  Hardcore.)
- **The production law.** Snapshots are produced
  **automatically before major events**. No player act
  makes one, and none is made by hand; the world
  produces them ahead of the events that matter.
- **Deaths — RULED into this book (Will, EE ~1796,
  verbatim): "deaths in book 7 and hardcore full
  snapshots in book 8."** The death record — the cause
  and coordinate of each death, the content Penny
  proposed (EE ~1795) — is ruled content of book 7:
  deaths are kept here, beside the snapshots the
  production law makes. The ruling's second half
  allocates book 8 (§9).
- **The capacitor's standing.** The flux capacitor —
  crafted at this room's tables (§7) — **enables time
  travel**. Book 7 is where the snapshots time travel
  answers to stand: the item that enables travel is
  made in the Workshop, and the book that holds what
  travel reaches stands beside the other books of the
  world phext. Nothing past those two sentences is
  ruled; the rest is flagged below.
- **The standing resonance, NOT merged.** Hardcore's
  golden viewport already **holds the moment of
  death** (EE ~1434): a death-adjacent snapshot exists
  in the design, kept in the Workshop's viewports in
  the broken state. Book 7's snapshots are produced
  before major events, and death is the event the
  record already treats as major. The death record's
  home is now ruled — it lives in this book (EE ~1796,
  the deaths bullet above) — but the two records as
  surfaces still stand **unmerged**: whether the
  golden viewport reads from book 7 is D-B7-5, flagged
  below, its scope narrowed by the ruling, not decided
  here.

Book 7's derivations, each flagged in Will's name,
none decided, no mechanism invented:

- **D-B7-1 — what counts as a "major event"
  (flagged).** The production law turns on the trigger
  set, and the ruling does not state it. Which events
  are major — deaths, first crossings, Heart pieces,
  shaping events, some class the world itself
  recognizes — is unstated. The candidates named here
  are the record's own event classes, offered for
  correction, not chosen.

  **Status: ANSWERED by Will's words (EE 1840).** The
  trigger set was put to Will as a bounded request —
  deaths only; deaths + first crossings + Heart
  pieces; or all of those + shaping events — and Will
  answered, in full: "All of those + shaping events."
  A **major event**, the trigger for an automatic
  book 7 snapshot, is any of the four named classes:
  **deaths, first crossings, Heart pieces, shaping
  events** — all of them, none held back. The trigger
  set stands closed at exactly this size until Will
  speaks to it again; no further event class is added
  by derivation.
- **D-B7-2 — what a snapshot holds (flagged).**
  Whether a snapshot holds the **world state**, the
  **player state**, or **both** is unstated. The
  shapes differ in what travel could restore or show,
  and in whose book the snapshot is — the world's, or
  segmented by the player's number the way book 5 is.
  Not chosen. **Narrowed (EE 1797)** by the two
  rulings standing together: the pointers-versus-full
  question now has a ruled shape — book 7 carries the
  **light record** (the snapshots and the death
  records, as ruled), and **full snapshots are book
  8's, and Hardcore's alone** (§9). What stands
  flagged is the remainder: world state, player state,
  or both, within book 7's own snapshots.

  **Status: ANSWERED by Will's words (EE 1840).** A
  book 7 snapshot holds **both** — the world state
  and the player state, together. The remainder this
  derivation carried is closed. The light/full split
  stands as narrowed above: book 7's snapshots are
  the light record, now ruled to hold both states;
  full snapshots remain book 8's, and Hardcore's
  alone (§9).
- **D-B7-3 — how time travel uses a snapshot
  (flagged).** The ruling names the enabler and the
  book; it does not say what travel does with a
  snapshot — **return to it** (the world or the fox
  restored to the snapshot's moment), **view it** (the
  moment held and seen, the golden viewport's shape),
  or **fork from it** (a branch beginning at the
  snapshot while the original line stands). All three
  stand; none is chosen.

  **Status: ANSWERED by Will's words (EE 1841).**
  The use was put to Will as a bounded request —
  return to it; view only; or fork from it — and
  Will answered, in full: "Fork — branch a new run
  from it." Travel uses a snapshot by **fork**: a
  new run branches from the snapshot's moment, and
  the original run continues untouched — the line
  the player traveled from stands, unaltered, beside
  the branch. Return and view were offered and not
  chosen; neither is derived back in.
- **D-B7-4 — the capacitor in hand; cost and limit
  (flagged).** Whether travel requires the crafted
  capacitor **in hand** — carried, held, or merely
  made — and whether travel carries any **cost or
  limit** (a flux cost, a count, a reach) is unstated.
  The item is crafted; nothing about its custody or
  its price in use is ruled.

  **Status: ANSWERED by Will's words (EE 1842).**
  Custody and price were put to Will as a bounded
  request — in hand and free; in hand at a cost; or
  working from anywhere at a cost — and Will
  answered, in full: "In hand, free to use." Travel
  requires the crafted capacitor **in hand**, and
  travel is **free**: no cost, no limit — no flux
  charge, no count, no reach is derived in. Working
  from anywhere was offered and not chosen.

  **Note (EE 1840).** The capacitor's mechanism is
  now ruled (§7): sequenced 6D alignments, played as
  an alignment game, the effect scaling with the
  packing. That ruling answers neither this
  derivation nor D-B7-3 — custody, cost, and limit
  stand unstated — and the recipe (§7) stands
  UNRULED.
  **Addendum (EE 1841).** D-B7-3 has since been
  answered by its own ruling — fork (above). The
  note's point now stands for this derivation
  alone: the mechanism ruling decides neither
  custody, cost, nor limit, and the recipe stands
  UNRULED.
  **Addendum (EE 1842).** This derivation has since
  been answered by its own ruling — in hand, free
  to use (Status above). What stands UNRULED is the
  recipe alone.
- **D-B7-5 — the golden viewport's relation
  (flagged; scope narrowed EE 1797).** The golden
  viewport holds the moment of death (EE ~1434) — a
  snapshot in everything but its book. The death
  **record** now lives in book 7 by ruling (Will,
  EE ~1796 — the deaths bullet above): that half of
  this derivation is answered. What stands flagged is
  the viewport's **source**: whether the viewport
  **reads from book 7** — a reading surface over book
  7's death record, the way the Atlas is a reading
  surface over books 2 to 4 — or keeps a record of its
  own apart from the book, is unstated. The resonance
  is noted; the surfaces are not merged.

## 9. Book 8 — full snapshots, Hardcore's (EE 1797)

RULING (Will, EE ~1796, verbatim, the complete message):

> "deaths in book 7 and hardcore full snapshots in
> book 8"

- **The allocation.** Book 8 of the world phext holds
  full snapshots, and they are Hardcore's — an eighth
  book beside geometry (book 2), portals (book 3),
  chemistry traces (book 4), the player's Atlas
  (book 5), the stars and galaxies (book 6), and
  snapshots with their death records (book 7). The
  book scheme now reads: 2 geometry · 3 portals ·
  4 chemistry traces · 5 the Atlas (the player's own)
  · 6 the stars and galaxies · 7 snapshots (incl.
  deaths) · 8 full snapshots — Hardcore.
- **The ruled content, exactly.** Full snapshots exist
  for Hardcore and live in book 8. That is the whole
  of the ruling's second half; nothing past it is
  ruled, and the rest is flagged below. The ruling's
  first half — deaths in book 7 — is recorded at §8,
  where it belongs.

Book 8's derivations, each flagged in Will's name,
none decided, no mechanism invented:

- **D-B8-1 — what "full" holds (flagged).** Whether a
  full snapshot holds **everything needed to restore a
  run exactly** — the world's state and the fox's,
  whole — or some lesser completeness the word "full"
  is measured against (fuller than book 7's light
  record, short of a restore) is unstated. The word
  stands as Will used it; its measure is his to give.
- **D-B8-2 — when book 8 snapshots are taken
  (flagged).** Book 7's production law — automatically
  before major events — was ruled for book 7. Whether
  book 8's full snapshots are taken on the **same
  law**, or on a **Hardcore-specific trigger** (the
  mode's own events — a death under the burn rule, a
  coordinate choice, the rescue), is unstated. The
  law is not carried across books by this record.
- **D-B8-3 — the normal-mode reading (flagged).** The
  ruling gives full snapshots to Hardcore and says
  nothing of normal-mode play. The **plain reading** —
  normal-mode play has **no full snapshots anywhere**:
  book 7's light record is all any mode shares, and
  the full snapshot is Hardcore's alone — is recorded
  here **as a reading, flagged for correction**, not
  as a second ruling. If Will speaks, the reading
  yields.
- **D-B8-4 — book 8 and the capacitor's travel
  (flagged).** Time travel answers to book 7's
  snapshots by the EE ~1780 ruling (§8). Whether
  travel in Hardcore reaches book 8's full snapshots
  as well — or instead of book 7's — and what travel
  could do with a full snapshot that it cannot do
  with the light record, is unstated. The two books
  stand side by side; no road between them is drawn
  here.
