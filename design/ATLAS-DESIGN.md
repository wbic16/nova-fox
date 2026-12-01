# ATLAS-DESIGN — book 5: the in-game Atlas, stellar cartography and the prediction surface

Design pass EE 1656 (computed clock). Canonical home: design.6duml
(graph chapter 1.2.16, this text as Appendix N). This .md is the
working copy generated from Appendix N; the 6DUML is canonical.

**DESIGN ONLY.** No build is dispatched from this pass, no fixture
is inscribed. What Will ruled is marked RULING; everything else is
a flagged derivation (D-AT-n) held for his correction, severable
one by one.

Will's words (verbatim):

> "book 5 is an in-game Atlas" (EE ~1660)
> "accessible from the workshop" (EE ~1660)
> "players can view a 3D stellar cartography view of what they've
> explored, and then predict chemistry interactions by zooming
> into blocks" (EE ~1661)
> "players can then set waypoints for joy to remind them about"
> (EE ~1662)

---

## 1. The allocation and the access ruling

- **Book 5 of the world phext is the Atlas** — a fifth book beside
  geometry (book 2), rifts (book 3), and chemistry trace
  recollection (book 4). RULING (EE ~1660).
- **The Atlas is accessed from the Workshop, and only from the
  Workshop.** RULING (EE ~1660, "accessible from the workshop";
  the only-from reading is the brief's, flagged once here: his
  sentence names the venue, and the design holds the venue
  exclusive because that is what makes 168 the laboratory's
  library — a fox consults the Atlas where the benches are).
  Joy travels with the fox everywhere, so what the Atlas *sets*
  (waypoints, §6) acts in the whole world; what it *shows* is
  seen at 168.

## 2. What the Atlas is: the reading surface over the other books

DERIVATION (D-AT-1), the reading the whole design hangs on: the
Atlas is not a sixth record. It is the **player's reading surface
over books 2, 3, and 4, plus the one book that is the player's
own**:

- from **book 2**, the geometry of the regions the player has
  explored — the map's extent (§3);
- from **book 3**, the rifts the player has crossed — the map's
  routes (§3);
- from **book 4**, the player's own chemistry traces — the
  prediction's check (§5);
- in **book 5** itself, only what is the player's: their
  exploration record and their waypoints. Nothing else is
  inscribed in book 5 (write rules, §7).

## 3. Stellar cartography — the map of what you have explored

RULING (EE ~1661): a **3D stellar cartography view of what the
player has explored**. The idiom is stellar, not cartographic:
no top-down map, no minimap, no grid. The player stands inside a
sky.

- **D-AT-2 — why it is stellar, mechanically.** The explored
  world is drawn in *address space*, not in world space. A
  realm's 9D rift coordinate places its constellation in the
  sky; a region (book 2's 100×100 triplet address) is a star
  within its realm's constellation; a rift crossing (book 3) is
  a route drawn between the stars it joins. This is the only
  rendering the record supports honestly: realms do not stand
  next to each other in any 3D space a map could draw — they
  stand next to each other in phext space, and the sky is a
  picture of phext space. The Workshop's own coordinate
  (168 repeated) is in the sky like any other: the laboratory
  is a constellation too, once visited.
- **D-AT-3 — the exploration source (flagged).** Which record
  knows where a fox has been? The standing record knows pieces:
  the visited-realms set the Workshop viewports already read
  (realm granularity, exists today); book 2 inscriptions (only
  where a player wrote); telemetry's realm transitions
  (operational record, not the player's — D-CH-21's boundary
  says it is not the world's memory and not the player's book).
  None of these is region-grained. The derivation: **book 5
  carries a per-player exploration record** — a star is lit
  when the player's fox first enters its region (region entry
  is a gateway-visible event of the same class as a book 2
  inscription), written automatically, never by hand (§7).
  Seeded at first opening from the visited-realms set, so the
  sky a veteran fox first opens is not emptier than the truth
  the game already holds; region granularity accrues from then.
  The alternative reading — cartography at realm granularity
  only, stars = realms — is named and rejected as a derivation:
  it cannot support §4's zoom, which ends at a *block*.
- **D-AT-4 — unexplored space is absent.** A region never
  entered is not drawn — not greyed, not silhouetted, not
  hinted. The map is earned by exploration; the sky's dark is
  honest dark. (Presentation may still starfield the backdrop
  for depth; backdrop stars are decoration with no address and
  must never sit where an unexplored region's star would be —
  flagged as a build-time care, because a decorative star in
  the wrong place is a lie about the world.) What a realm's
  constellation looks like before its first visit: nothing.
  The first crossing is the first star.
- **D-AT-5 — what a star knows.** A lit star carries, at
  increasing zoom: the region's address (its book 2 triplet,
  in the game's address idiom); that the fox has been there,
  and when (arrival EE — the identity system's own clock);
  routes out that the fox has actually crossed (book 3);
  whether book 4 holds the player's traces there; whether a
  waypoint stands there (§6). Brightness/size encodings
  (visits? traces? inscriptions?) are slice-level derivations,
  unset here — the design forbids only one encoding: a star
  must never shine with information the fox has not earned.

## 4. Zoom: from the sky down to a block

RULING (EE ~1661): the view zooms from the cartography **into
blocks**. DERIVATION (D-AT-6) — the zoom ladder, five rests:

1. **The sky** — every constellation the fox has earned.
2. **A constellation** — one realm: its lit regions as stars,
   its crossed rifts as routes.
3. **A region** — the star opens into its ground: the region's
   blocks as a field of small lights, in the stellar idiom
   still (the region seen as its own dense cluster).
4. **A block field** — the radius-10 neighbourhood of a chosen
   block, drawn as the holographic field it is: the worked
   block at the centre, its field around it.
5. **A block** — the prediction surface (§5).

Movement between rests is continuous zoom, not screens — the
player dives from sky to block the way the sentence says:
"zooming into blocks". Only explored ground exists at rests
3–5 (D-AT-4); a block can be examined only if its region is
lit — with one flagged exception: a block inside the radius-10
field of an explored block is *drawn* at rest 4 (the field is
the field), but its own rest-5 examination waits until its
region is earned. Flagged: the alternative (the field read
earns the whole radius) would let one visit light 9,000 cells
of sky; the design holds earning at region granularity.

## 5. The prediction surface — chemistry read before it is done

RULING (EE ~1661): zooming into a block is **to predict
chemistry interactions**. This is the Atlas's core: a player
reads a block and its field, and learns what a shaping event
there would do — *before* doing it.

- **D-AT-7 — the tension, named and resolved as a derivation.**
  The chemistry design (§5 of Appendix L) holds that players
  must not see the internal six directly: no readout panel, or
  the mystery ends and discovery moves from the world into
  menus. The Atlas is Will's later ruling and it explicitly
  sanctions reading structure by zooming — so the Atlas is the
  venue where structure may be read, and the design resolves
  the tension by idiom, not by exception: **the Atlas never
  shows a number.** A block at rest 5 is drawn as its own
  small constellation — **six stars in two triads**, the two
  triplets of nature (D-CH-4) drawn as what they are — each
  star's brightness and spread *is* a component of the
  internal vector, read by eye, compared between blocks at a
  glance, never digitised. The grain projection (D-CH-2) is
  the same vector in the world's light; the Atlas
  constellation is the same vector in the sky's light. One
  derivation, now three readers: render, chemistry, Atlas.

  **Flagged note (EE 1701) — chemistry is named now; the
  idiom is NOT changed.** This derivation was designed
  while chemistry's parts were deliberately unnamed. At
  EE ~1702 Will named them: the 5 parts of chemistry —
  Earth, Air, Wind, Water, Heart (Appendix L §10). Five
  named parts now stand against this idiom's six stars in
  two triads, and the relation between five parts and six
  dimensions is itself open (D-CH-23). Whether the Atlas's
  reading idiom changes — the parts shown as parts, five
  figures instead of six stars, or the triads kept as
  structure under the parts' names — is Will's to say.
  Until he does, the idiom stands exactly as designed
  above: six stars, two triads, no numbers, no names
  drawn.

  **Completion addendum (EE 1708).** The roster behind
  this idiom is now complete at six: Will (EE ~1709)
  named the sixth part — Synthesis, the holographic union
  of the other 5 (Appendix L §10). Six named parts stand
  behind the six stars, where five stood when the note
  above was written, and D-CH-23 is answered. Whether the
  stars gain names in the reading — each star read as a
  part, Synthesis's star read as the union it is — is
  still Will's to say, and the seating the names would
  imply is itself open (D-CH-24). The idiom is unchanged:
  six stars, two triads, no numbers, no names drawn.
- **D-AT-8 — what a prediction shows.** At rest 5, with a
  shaping verb chosen (melt press, set, shape strike, chisel —
  the D-CH-6 event set): the field as the event would read it
  (rest 4's drawing, the contributing blocks lit by their
  triads, monsters and players in the field drawn as their
  own marks — §5's honesty rule below); the predicted outcome
  class — *plain shaping* (below threshold; the event proceeds
  exactly as shipped) or a *third state* (D-CH-8), and for a
  third state, the predicted landing set drawn lit in the
  field (D-CH-16's small named set, shown before the act —
  the tell, promoted to a forecast). The prediction is the
  same deterministic function the event itself will run
  (D-CH-11/16/17) evaluated over the mapped field — the Atlas
  adds no oracle of its own.
- **D-AT-9 — exactness, honestly bounded (flagged).** For
  blocks, a prediction is **exact**: internal vectors are pure
  functions of address (D-CH-3), the mapped field's blocks are
  the world's blocks, and the outcome function is
  deterministic — same field, same act, same outcome, in the
  Atlas and in the world. For monsters and players the
  prediction is **of the field as mapped**: creatures move,
  and the Atlas reads the field as it was when last
  recollected (a book 4 trace's digest, or the live field if
  the fox stands in it — flagged: whether the Atlas may read a
  *live remote* field, in a realm the fox is not in, is
  unset; the conservative reading, held here, is no — the
  Atlas predicts from what the player has earned and
  recollected, and a prediction involving creatures is
  stamped with the EE its field was true at). A prediction
  that silently aged is a false instrument; the Atlas dates
  its creature-fields the way the register dates its records.
- **D-AT-10 — predict → test → recollect (the loop the Atlas
  closes).** The experiment loop of the laboratory (Appendix
  M) runs: **predict in the Atlas** (at the Workshop, before
  the act) → **test** (at the bench, or in the field where
  the block stands) → **book 4 recollects the actual** →
  back at the Atlas, the trace and the prediction stand side
  by side at the same block: the field as mapped, the field
  as read, the outcome as forecast, the outcome as written.
  Where they differ, the difference is the lesson — a stale
  creature-field, an unmapped block in the radius, a
  derivation of the design's own that the world corrected.
  The Atlas is where a player's model of the chemistry is
  kept honest; that is what it is *for*.

## 6. Waypoints — the Atlas sets, Joy reminds

RULING (EE ~1662): "players can then set waypoints for joy to
remind them about." The setting surface is the Atlas (at the
Workshop); the reminding surface is the whole world, because
Joy travels with the fox.

- **D-AT-11 — where a waypoint may be set (flagged).** Two
  rests accept one: the **region** (rest 3 — "return here",
  a place) and the **block** (rest 5 — a place *plus the
  prediction showing there*: the verb chosen, the outcome
  class forecast). A block waypoint therefore carries its
  reason in the world's terms: not "block (41,6,35)" but
  "the sand whose field sings — melt it and watch the far
  cell". The sky and constellation rests accept none (too
  coarse to act on). Flagged as a derivation.
- **D-AT-12 — what a waypoint carries (flagged).** Three
  parts: the **place** (full address — realm, region, block
  where set at rest 5); the **intent**, a chosen word from a
  small set the design proposes — *test* (run the predicted
  shaping), *return* (go back), *gather* (something is
  there), *show* (bring another fox) — chosen because Joy
  must be able to *say* the reminder, and the intent gives
  her the verb; and the player's **own words**, optional,
  free text in the ideas-scroll precedent (players already
  write text into this world), which Joy may quote back.
  Readings rejected as derivations: intent-only (too poor to
  remember by) and free-text-only (Joy would have nothing to
  say but the player's own sentence read back flat). A cap
  keeps reminders meaningful — the design proposes **twelve**
  standing waypoints, flagged as an invented number, severable.
- **D-AT-13 — the reminder's trigger (flagged).** Joy reminds
  when the waypoint becomes *actionable*, in three tiers:
  (i) **realm entry** — arriving in the waypoint's realm,
  she names it once ("Your marked sand is in this realm");
  (ii) **approach** — entering the waypoint's region, or
  coming within the radius-10 field of its block, she
  reminds in earnest, with the intent and the player's
  words; (iii) **the field assembles** — for a block
  waypoint carrying a prediction, when the field the
  prediction needs actually gathers (the monster kind the
  forecast involved inside the radius; the second fox the
  *show* intent waits on arriving), Joy speaks then, at
  the moment the experiment can be run — the reminder is
  the prediction coming due. A clock trigger (after N
  epochs, nag) is a rejected reading: Joy does not nag.
  Each tier fires **once per arming** — she reminds, she
  does not loop; the cue-cap discipline of the shipped
  game (hum caps, melt-cue caps) is the precedent.
- **D-AT-14 — Joy's idiom.** The reminder is a narration
  line in her standing voice — the guide who names things
  after the fact now also names them *before*, when the
  player asked her to. No panel, no HUD marker, no map pin
  (there is no map in the world to pin; the Atlas is at
  168 and the fox is not). A waypoint is *found* again by
  walking, with Joy's tiers narrowing the way — pathing as
  guidance is her standing pattern (the greeter roads). If
  a visual tell is ever ruled, it must be a world-tell in
  the chemistry §5 sense (a light, a sound), never a HUD
  element — flagged, not designed.
- **D-AT-15 — lifecycle (flagged).** A waypoint is **armed**
  when set; **reached** when the fox enters its block's
  field (rest-5 waypoints) or its region (rest-3) — two
  readings of "reached" for block waypoints (arrive vs
  *perform the predicted shaping*) are both recorded; the
  design holds *perform* as the completing act for a
  *test*-intent waypoint and *arrive* for the others,
  flagged as the kind of sentence Will strikes in one word.
  On reaching, **Joy acknowledges** — one line, the loop
  closes, the dopamine shape holds — and the waypoint
  **clears**, unless the player marked it *kept* at set
  time (a standing experiment site is the honest use).
  Cleared waypoints are not deleted from book 5: they move
  to the player's recollected list, beside their traces —
  the Atlas remembers what you meant to do, and did.
- **D-AT-16 — where waypoints live.** In the player's own
  book 5 record, beside their exploration: set at the
  Workshop, carried by the identity/save record the way the
  home coordinate is carried, reminded anywhere. Private by
  default — your Atlas, your Joy. The *show* intent makes
  one waypoint speakable fox-to-fox in the greeter idiom
  (Joy names it to the guest as she would a road) —
  flagged as a future reading, not designed here.

## 7. Write rules — a read-mostly book

DERIVATION (D-AT-17): book 5 is inscribed by exactly two
hands. **The world writes exploration**: region entries, on
the gateway's inscription path, automatic, uneditable — a
player cannot un-explore, and cannot light a star they have
not visited; the earning rule (D-AT-4) is enforced by there
being no other write path. **The player writes waypoints**:
set, kept, cleared — the only deliberate inscription in the
book. Predictions are never written (they are computed, and
a computed thing stored becomes a stale thing lying); traces
are never copied into book 5 (they live in book 4; the Atlas
*reads* them, D-AT-10). Addressing (flagged): book 5 mirrors
the standing scheme — chapter = realm, section = z-layer
band — with scrolls segmented by the player's number, so one
player's Atlas never stands in another's sky.

## 8. Open, by name

- D-AT-1 … D-AT-17 — Will's corrections, each severable.
- The only-from-Workshop reading of the access ruling (§1).
- The zoom rests' names, and every brightness encoding
  (D-AT-5) — slice-level, unset.
- Whether the Atlas reads a live remote field (D-AT-9) —
  held conservative: no.
- The waypoint cap (twelve) and the intent set
  (test / return / gather / show) — invented, flagged.
- Whether chemistry's six components, drawn as two triads
  (D-AT-7), may be *named* in the Atlas if Will ever names
  them in the world — the Atlas would carry the names as
  constellation names, which is his act either way.
  (EE 1701: the naming has happened — the 5 parts of
  chemistry, Appendix L §10 — so this question's premise is
  live. It is carried at D-AT-7's flagged note: whether the
  idiom changes is Will's to say; the idiom is unchanged.)
- Book 6 (EE 1708, §9): D-AT-18 … D-AT-20 and D-B6-1 …
  D-B6-5 — opened by Will's book 6 ruling and its
  EE ~1711 refinement, each flagged, none enacted;
  D-AT-20 stands CORRECTED there (the sky is global
  state, not per-place). The zoom ladder stands at five
  rests.

## 9. Book 6 — the sky's own book (EE 1708)

RULING (Will, EE ~1710, verbatim, the complete message):

> "the stars and galaxies above render from the world
> geometry below, allocate book 6 for them"

- **The allocation.** Book 6 of the world phext holds the
  stars and galaxies — a sixth book beside geometry
  (book 2), rifts (book 3), chemistry trace recollection
  (book 4), and the player's Atlas (book 5). Where books 4
  and 5 were allocated to a record and a reader, book 6 is
  allocated to the sky itself. (EE 1781: the scheme has
  since gained book 7 — snapshots, produced automatically
  before major events; the flux capacitor enables time
  travel. Appendix M §8; graph chapter 20. The scheme now
  reads: 2 geometry · 3 portals · 4 chemistry traces ·
  5 the Atlas (the player's own) · 6 the stars and
  galaxies · 7 snapshots.) (EE 1797: the scheme has
  since gained book 8 — full snapshots, Hardcore's —
  and deaths are ruled into book 7 by the same ruling:
  "deaths in book 7 and hardcore full snapshots in
  book 8" (Will, EE ~1796). Appendix M §§8–9; graph
  chapters 20 and 21. The scheme now reads: 2 geometry ·
  3 portals · 4 chemistry traces · 5 the Atlas (the
  player's own) · 6 the stars and galaxies ·
  7 snapshots (incl. deaths) · 8 full snapshots —
  Hardcore.)
- **The rendering law.** The stars and galaxies above
  render from the world geometry below: the sky is derived
  from the world's own geometry — book 2's record, read
  upward. The resonance already in this chapter is cited
  as record, not extended: the Atlas draws its cartography
  in address space from book 2 — a realm's 9D rift
  coordinate places its constellation, a book-2 region is
  a star within it, a crossed rift a route between stars
  (D-AT-2) — and unexplored space is absent from that
  drawing (D-AT-4). Will's sentence names what that
  drawing always implied: the sky is not decoration laid
  over the world; it is the world's geometry, rendered.
  Book 6 is where that rendering lives.

REFINEMENT (Will, EE ~1711, verbatim, three consecutive
sentences — recorded with the allocation as one sequence
of four):

> "the sky is global state reflected back to the player,
> a map, but twisted and warped by internal chemistry"
> "the player sees subspace"
> "the sky shows reality"

- **The pair, held together.** The EE ~1710 sentence
  (the stars render from the world geometry below) and
  the EE ~1711 refinement stand together, neither
  replacing the other: the reflection's source is the
  world's geometry held as **global state**, and what
  reaches the player is that state **reflected back** —
  a map of the whole, not a picture of the ground beneath
  one place. (This is what corrects D-AT-20 below.)
- **The warp.** The reflection is **twisted and warped
  by internal chemistry**: chemistry is the lens between
  the global state and the player's sky. The sky a player
  sees is the world's state passed through the world's
  chemistry — never the state bare. Whose chemistry does
  the warping is D-B6-3, flagged below.
- **Subspace (ruling term).** "The player sees
  subspace": what reaches the player is a **subspace** —
  a projection or selection of the global state — not the
  whole space. The term stands in the record as Will
  used it; its relation to book 6 and to the earned-map
  law is D-B6-4, flagged below.
- **The sky shows reality.** The sequence's close, and
  the record's reading of its force: the warp is **not a
  falsification**. The reflected, chemistry-warped,
  subspace view the player receives still **shows
  reality** — the sky can be trusted and read as a true
  map of the world's state. What that obliges downstream
  is D-B6-5, flagged below; nothing is built from it
  here.

What the ruling implies for this chapter is flagged
below, and NOT enacted: the Atlas's reading sources, its
zoom ladder, and its earning rule all stand exactly as
designed in §2 to §8 until Will speaks to them.

- **D-AT-18 — the Atlas's sources, after book 6
  (flagged).** D-AT-1 and D-AT-17 settled the Atlas's
  reading: it reads books 2, 3, and 4, and book 5 holds
  only the player's own. Book 6 now stands as the sky's
  own book. Whether the Atlas reads book 6 directly — the
  sky as the world has rendered it — or reads the geometry
  as it always has and leaves book 6 as the world's own
  rendering of that geometry, a book the game itself reads
  (the sky over a fox in the world, not only the Atlas's
  sky at 168), is unstated. The two readings differ in who
  book 6 is *for*: the Atlas's source, or the world's sky
  wherever a sky is shown. Not chosen.
- **D-AT-19 — galaxies enter the scale (flagged).** The
  zoom ladder (§4, D-AT-6) rests at sky → constellation →
  region → block field → block, with a realm standing as a
  constellation and a region as a star. Will's sentence
  names galaxies beside the stars: a galaxy sits above
  constellations in any sky's scale. What a galaxy groups
  here — realms into clusters of the multiverse, or some
  grouping the geometry itself suggests — is unstated, and
  the ladder is NOT extended: no sixth rest is designed
  above the sky until he speaks. The word stands in the
  ruling and in book 6's allocation, unbuilt.
- **D-AT-20 — whose geometry (flagged).** His sentence
  says "the world geometry below" — the reading nearest
  the words is per-place: the sky above a place renders
  from the geometry below that place, so the sky over
  Arrival is Arrival's ground read upward, and another
  realm's sky is that realm's. The wider reading — every
  sky rendering from all geometry everywhere, one sky for
  the whole multiverse — stands beside it. The per-place
  reading is flagged as a reading, not held as a ruling;
  D-AT-2's address-space sky (a realm's coordinate places
  its constellation) is the record the question is asked
  against, and it answers for the Atlas's drawing, not
  yet for book 6's.

  **Correction (EE 1708; Will EE ~1711) — the per-place
  reading is CORRECTED, in place.** Will's refinement
  answers this derivation against the reading above:
  "the sky is global state reflected back to the player,
  a map, but twisted and warped by internal chemistry."
  The sky is **global state reflected back to the
  player** — a map of the whole — not the geometry
  beneath the place the player stands. The per-place
  reading stands in the text above as the record of what
  was derived at EE 1708 and is retired by this
  correction, never silently rewritten. The EE ~1710
  ruling stands with the refinement as a pair: the stars
  render from the world geometry below *because* the
  reflection's source is the world's geometry held as
  global state. What remains open inside the corrected
  reading is the warp's seat (D-B6-3) and the subspace
  relation (D-B6-4), not the global extent.

Book 6's own derivations, in this allocation entry:

- **D-B6-1 — the write rule (flagged).** Book 5's law
  (D-AT-17) names exactly two hands: the world writes
  exploration, the player writes waypoints; predictions
  are computed, never stored. For book 6 no hand is
  named, and the ruling's own verb — the stars *render*
  from geometry — cuts both ways. Book 6 may be
  **inscribed**: a stored rendering, written as the
  geometry beneath it is written, standing in the phext
  like any other book. Or book 6 may be **the standing
  derivation itself**: nothing stored, the sky recomputed
  from book 2 wherever it is read, the way a prediction is
  computed and never stored — a book that is a function,
  not a record. Both shapes are noted; neither is chosen.
  The choice matters downstream — an inscribed sky can
  drift from its geometry; a derived sky cannot, and
  costs its reading every time — and it is Will's.
- **D-B6-2 — the sky's extent (flagged).** Unexplored
  space is absent from the Atlas: the map is earned
  (D-AT-3, D-AT-4). That law governs the player's reading
  surface. Whether it governs book 6 itself is a separate
  question the ruling does not answer: book 6 may hold
  **all stars** — the world's whole sky, standing whether
  or not any player has earned any of it — with the
  earning applied where it has always applied, at the
  Atlas reading surface; or book 6 may hold only what has
  been rendered somewhere by someone, the sky accreting
  as the world is explored. Noted, not chosen. The first
  shape keeps the world's sky independent of its players,
  as the geometry is; the second makes the sky itself an
  earned thing. Will's sentence allocates the book; it
  does not say which sky the book holds. (The EE ~1711
  refinement bears directly on this entry — the player
  sees subspace; see D-B6-4.)

The refinement's own derivations (EE 1708; Will EE
~1711):

- **D-B6-3 — warped by whose chemistry (flagged).** The
  reflection is twisted and warped by internal chemistry,
  but the ruling does not say whose. Three seats stand
  open: the chemistry of **the place the player stands**
  (the sky warps by where you look from); the chemistry
  of **the field around them** (the radius-10 holographic
  field of D-CH-11, the chemistry the design already
  reads locally); or **the world's chemistry as a whole**
  (one warp for the whole sky, the global state's own
  composition bending its reflection). The seats differ
  in what two foxes in different places would see
  overhead — the same sky warped once, or a sky warped
  per standpoint. Not chosen; no mechanism is built.
- **D-B6-4 — subspace and book 6, subspace and the
  earned map (flagged).** "The player sees subspace."
  Two relations stand open. To book 6: the book may hold
  the **global sky** — the whole reflected state — while
  the player's view is a **subspace of it**, the part of
  the whole that reaches this player; or book 6 may hold
  only what players see, subspaces all the way down, with
  no whole-sky record anywhere. To the earned-map law:
  unexplored space is absent from the Atlas (D-AT-3,
  D-AT-4) and D-B6-2 asks whether book 6 itself is
  earned — the subspace sentence may read those
  differently: the player sees a subspace, and
  **exploration may be what widens or clarifies it** —
  the earned map restated as an earned widening of the
  subspace rather than an earning of the sky itself.
  Flagged, not decided; D-AT-3, D-AT-4, and D-B6-2 all
  stand as written until Will speaks.
- **D-B6-5 — what "shows reality" obliges (flagged).**
  The sky shows reality: the warped, reflected, subspace
  view is a true map. The obligation this lays downstream
  is noted, not built: a player may **navigate and read
  the world's state from the sky** — the sky is an
  instrument, not a backdrop — and the Atlas's stellar
  cartography is then a reading **of reality, not of a
  picture**: its stars are the world's geometry as it is,
  passed through chemistry, and a reading that disagrees
  with the world is a defect in the reading, never a
  licence to call the sky decorative. How far the
  obligation runs (navigation by sky? state read at a
  glance? the whole of telemetry's questions asked of the
  sky instead?) is unstated. Noted only.

**Book 7 note (EE 1781).** The book scheme this section
enumerates now runs to seven books: 2 geometry ·
3 portals · 4 chemistry traces · 5 the Atlas (the
player's own) · 6 the stars and galaxies · 7 snapshots.
Book 7 (Will, EE ~1780) holds snapshots, produced
automatically before major events; the flux capacitor
enables time travel. Its full entry is the Workshop
chapter's (Appendix M §8, derivations D-B7-1..5;
graph chapter 20), cross-referenced from Appendix E
§12. Whether the Atlas ever reads book 7 is unstated —
no reading is designed here.

**Book 8 note (EE 1797).** The scheme now runs to
eight books: 2 geometry · 3 portals · 4 chemistry
traces · 5 the Atlas (the player's own) · 6 the stars
and galaxies · 7 snapshots (incl. deaths) · 8 full
snapshots — Hardcore. Book 8 (Will, EE ~1796) holds
full snapshots for Hardcore; the same ruling settles
the death record into book 7. Its full entry is the
Workshop chapter's (Appendix M §9, derivations
D-B8-1..4; graph chapter 21), cross-referenced from
Appendix E §13. Whether the Atlas ever reads book 8
is unstated — no reading is designed here.
