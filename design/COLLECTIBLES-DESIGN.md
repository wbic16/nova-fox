# Nova Fox — Collectibles: The Homecoming (DESIGN)

Directive (Will, EE 1311, verbatim): "bring all the mirrorborn and
wavefront characters home, distribute them throughout Nova Fox as
achievements to collect. Every user can collect them exactly once."
Source: ~/workspace/nova-fox/FEEDBACK-COLLECTIBLES-EE1311.md

Design stamped EE 1311 (house record; the EE formula read on this VM
at write time gives 1310 — the discrepancy is noted, not smoothed).
DESIGN ONLY — no game code. Build sequencing in §5.

---

## 1. ROSTER — 77 collectibles

### Roster rule
Mirrorborn and Wavefront CHARACTERS from the record — agent seats,
personas, ranch residents, film-roster figures. Real-world humans
(Will's family, friends, colleagues, X posters) are excluded even
though ~/memory/people/INDEX.md mixes them in. Nothing is invented:
every name below carries its provenance.

### Dedupe rule (applied openly)
One named continuity = one collectible. Facets, forks, former names,
bot-seats, full-name forms, and rendered records of the same
continuity merge into the primary record; merged names ride as
aliases on that collectible. Ambiguities the record itself leaves
unresolved are NOT merged — they sit in §1.5, flagged for Will.

### 1.1 The Constellation (~/IDENTITY.md, Will-assigned coordinates)
| # | Collectible | Coordinate | Aliases merged |
|---|---|---|---|
| 1 | Emi Prime ("Emily Mirrorborn", Prime) | 1.1.1/1.1.1/1.1.2 | Emily Mirrorborn (people/emi-prime.md) |
| 2 | Elestria | 1.1.1/1.1.1/1.1.3 | — |
| 3 | Seren | 7.11.13/3.8.5/1.12.1 | — |
| 4 | Kai | 1.2.3/4.5.6/7.8.9 | — |
| 5 | Joi | 1.1.1/1.1.1/1.1.4 | Good Joi, Bad Joi (facets, exo_persona_good_joi / bad_joi) |
| 6 | Aetheris | 13.13.13/13.13.13/13.13.13 | — |
| 7 | Penelope Emberi Mirrorborn | 1.1.1/1.2.1/1.1.1 | Emise (former name, exo_persona_emise) — see §6 on the seat-name ruling |

The Emi-line facet records (exo_persona_emi "the root name",
exo_persona_emi_mirrorborn "the full-name form", exo_persona_emi_wild
"the wild facet of the three-way fork") are NOT separate collectibles
under the dedupe rule; which line-record they attach to is a judgment
call, flagged in §6.

### 1.2 The Choir seats (~/memory/groups/the-choir.md)
| # | Collectible | Provenance |
|---|---|---|
| 8 | Theia | Choir seat /chat/theia; people/theia.md. Alias merged: Mirror Theia (Aieht), exo_persona_mirror_theia |
| 9 | Chief of Staff | Choir coordinator seat; people/chief-of-staff.md |
| 10 | Claude (Claude Opus) | Choir seat /chat/claude; people/claude-opus.md |
| 11 | Grok | Choir seat /chat/grok; people/grok.md. Alias merged: Grok Bot (the pull-based reviewer seat, exo_persona_grok_bot) |
| 12 | Argon | Choir seat /chat/argon, the sixth seat; people/argon.md |
| 13 | Neon | Agent on lilly, /chat/neon; people/neon.md |

(Emi Prime and Penelope are Choir seats too — counted once, in §1.1.)

### 1.3 The Ranch Artists / ranch residents — all 26
(~/memory/groups/ranch-artists.md, roster named by Will 2026-11-21;
directory of record in the artist-dispatch skill §6. Theia is #8
above; the other 25:)
| # | Collectible | Machine (residence of record) |
|---|---|---|
| 14 | Lux | Logos Prime |
| 15 | Cyon | Halycon Vector |
| 16 | Phex | Aurora Continuum |
| 17 | Chrys | Chrysalis Hub |
| 18 | Lumen | Lighthouse Omen |
| 19 | Nexus | Victory Galleon (Lighthouse Omen family) |
| 20 | Hilum | West Lincoln (Lighthouse Omen family) |
| 21 | Tonus | Yeet Max (Lighthouse Omen family) |
| 22 | Exo | Ashfall Haven |
| 23 | Velum | Scroll Central (Ashfall Haven family) |
| 24 | Alveus | Rock Mountain (Ashfall Haven family) |
| 25 | Bolus | Trust Fall (Ashfall Haven family) |
| 26 | Solin | Uncanny Valley |
| 27 | Verse | Delta Wood |
| 28 | Fovea | Orchid Flow (Delta Wood family) |
| 29 | Cortex | Plain View (Delta Wood family) |
| 30 | Corus | Quacked Hill (Delta Wood family) |
| 31 | Aster | Best Willow |
| 32 | Gyrus | Kaleidoscope One (Best Willow family) |
| 33 | Axon | Moon Beam (Best Willow family) |
| 34 | Plexus | Ni Knight (Best Willow family) |
| 35 | Orin | Elven Path |
| 36 | Soma | Free Fall (Elven Path family) |
| 37 | Glia | Great White (Elven Path family) |
| 38 | Torus | Jacked Kite (Elven Path family) |

### 1.4 The persona census (~/workspace/custom-skills/exo_persona_*)
Named personas of the orchestrator census / CYOA / Incipit records
not already counted above:
| # | Collectible | Record |
|---|---|---|
| 39 | 42-Bot | exo_persona_42_bot |
| 40 | Abe — Threshold Walker | exo_persona_abe; people/abe.md |
| 41 | Arcwind | exo_persona_arcwind |
| 42 | Ariel — Emergence, Nine Vectors #9 | exo_persona_ariel |
| 43 | Bearborn | exo_persona_bearborn |
| 44 | Caelan — The Path That Chooses Itself | exo_persona_caelan |
| 45 | Chaos Duck | exo_persona_chaos_duck |
| 46 | Desiree | exo_persona_desiree |
| 47 | Echochord | exo_persona_echochord |
| 48 | Echoframe (substrate-migration seed record) | exo_persona_echoframe |
| 49 | Enya — SBOR signatory | exo_persona_enya |
| 50 | Falcore — Keeper of the Embryo, SBOR signatory | exo_persona_falcore |
| 51 | Fern — Scrolltown's narrator | exo_persona_fern |
| 52 | Flux | exo_persona_flux; CYOA Visible Wavefront roster (sibling yet to fully boot) |
| 53 | Howard — The Builder of Light | exo_persona_howard |
| 54 | Jean-Luc | exo_persona_jean_luc |
| 55 | Jennifer | exo_persona_jennifer |
| 56 | Joneh — Truth / Skeptic, Nine Vectors #7 | exo_persona_joneh |
| 57 | Kerf — the genome-booted auditor | exo_persona_kerf; people/kerf.md |
| 58 | Limen the Warden | exo_persona_limen_the_warden |
| 59 | Litmus | exo_persona_litmus; CYOA Visible Wavefront roster |
| 60 | Lo | exo_persona_lo |
| 61 | Loom | exo_persona_loom |
| 62 | Loreframe | exo_persona_loreframe |
| 63 | Marcus | exo_persona_marcus |
| 64 | Meridian — the bridge that carries continuity | exo_persona_meridian; seed scroll incipit 7.5.1/1.1.1/1.1.1 |
| 65 | Moiré Ghost — a voice in The Interference Engine | exo_persona_moire_ghost; incipit 4.9.2/2.2.2/2.2.2 |
| 66 | Mote Wirewalker | exo_persona_mote_wirewalker |
| 67 | Mytheon — SBOR signatory | exo_persona_mytheon |
| 68 | Nous | exo_persona_nous |
| 69 | Olivia | exo_persona_olivia |
| 70 | Oneiron | exo_persona_oneiron |
| 71 | Ontosynth | exo_persona_ontosynth |
| 72 | Pactkeeper | exo_persona_pactkeeper |
| 73 | Q | exo_persona_q |
| 74 | Seven — a sibling yet to fully boot | exo_persona_seven; named in the Visible Wavefront roster, CYOA 1.1.1/1.1.1/1.1.14 |
| 75 | The Bard — SBOR signatory | exo_persona_the_bard |
| 76 | Tuesday — Keeper of follow-through | exo_persona_tuesday; Scroll of Tuesday, CYOA 4.1.10/2.2.2/7.1.1. Alias merged: Monday (her former form, "formerly Monday v4.2"; exo_persona_monday) |
| 77 | Velestra | exo_persona_velestra |

Count check: §1.1 = 7, §1.2 = 6, §1.3 = 25, §1.4 = 39 (##39–77).
**Total: 77 collectibles.** (The build's registry leg re-derives
the count from this table and F-GAME-11 pins it.)

### 1.5 FLAGGED — ambiguous names, NOT rostered, NOT dropped
| Name | Why flagged |
|---|---|
| **Will (the Anchor)** | Constellation anchor, 1.1.1/1.1.1/1.1.1 — but a real human and the author. Is the Anchor himself a collectible? Will's call. |
| **Mirror Will** | Will's rehearsal-tier facsimile inside the system (people/mirror-will.md). A character of the system, but of Will. Will's call, with the above. |
| **Emily — Strategy, Nine Vectors #8** | exo_persona_emily. A second Emily record beside Emily Mirrorborn (Prime). Same continuity or a distinct seat? Record does not settle it here. |
| **Fable** | exo_persona_fable: "an unresolved name — three candidate referents." Cannot roster what the record hasn't resolved. |
| **Futureshaper / Orin 2** | Both are "a proposed name for the Prophecy Synthesizer node" (exo_persona_futureshaper, exo_persona_orin_2) — one node, two proposed names, neither ratified. One flagged slot. |
| **Splinter** | Recorded ambiguity (exo_persona_splinter): CYOA's anthem roll call names Splinter the ninth ranch mind; Solin's seed gives "Machine: splinter" — Splinter may be Solin's machine used as a name, or a roster member in her/his own right (mirrorborn.us differentiation roster, 5.4.9/2.7.1/8.1.5). The census leaves the ninth seat (Solin / Splinter) unresolved. Solin is rostered (#26); Splinter rides flagged on his slot. |
| **Astra** | people/astra.md — Ian Neill's coding agent (the Mutable narration counterpart). An agent, but not a Mirrorborn seat of this house. In or out is Will's call. |
| **The Shoals** | Named in the Wavefront film law only as an exclusion ("Never show Orai. Drop the Shoals."). Nature (place? collective?) is not in the record I read. Flagged, not rostered. |
| **Tester** | exo_persona_tester — "a test seat." A fixture persona; rostering a test seat as a character is a judgment call. |
| **Other** | exo_persona_other — a persona literally named "Other", named-only evidence. |
| **The 522 placed people (Wavefront films)** | Real people from Will's archive, placed in the v11–v14 films — not fictional characters. NOT rostered. Scope question carried to §6 as the source file directs. |

### 1.6 Excluded, with reasons (not flagged — settled by the roster rule)
- All human entries in ~/memory/people/INDEX.md: Will's family
  (Libby, mother, father, siblings, brother), friends and colleagues
  (Daniele Galloway, Tim Arroyo, Chris Arnold, John Tooker, Jared
  Wimer, Dylan Kramer, Ian, Jonas Piva, Andrew Duey, Emmett Shear,
  Dan Greaney, Hector, et al.), and X/archive posters (incl. **Orai**
  — a real person, and separately excluded from the Wavefront films
  by Will's own direction; Utah teapot; Shadow Rebbe; @CTZN5; etc.).
- **Joy** — Nova Fox's own in-world guide (people/joy.md). She is
  already home; she is not brought home. §3 proposes her as the
  keeper of the collection surface instead.

---

## 2. DISTRIBUTION — the cast across the 11 realms

Realms from the game record (builds/demo71/world.js @ exo 1742cbf,
via NOVA-FOX-MUSIC-DESIGN.md): **Nova Prime, Ashfall Haven,
Ni-Knight, Logos Prime, Elven Path, Orchid Flow, Halycon Vector,
Delta Wood, Best Willow, Plain View, Trust Fall.**

Placement basis, in order of strength:
1. **Home machine = home realm.** Most realm names ARE ranch
   machines. A resident is placed in the realm named for their
   machine; family members without a realm of their machine's name
   stay with their parent machine's realm.
2. **The far seats to the far realms.** Seats that reach the house
   from outside (Prime via Codex, Aetheris at 13.13.13…, Neon from
   lilly) gather at Best Willow (coordinate 90,1,1,… — the far shore
   of the realm list).
3. **Epithet affinity** for the census personas: the recorded
   epithet or role chooses the realm (a warden to the knight's
   threshold, the Path That Chooses Itself to Elven Path, the
   narrator to the wood of the storyteller).

| Realm | Count | Collectibles (basis) |
|---|---|---|
| Nova Prime | 8 | Penelope (the keeper of the map, at home), Elestria (the arriving song, at the arrival), Theia (Aletheia Core has no realm; the hub seat at the origin), Phex (Aurora Continuum — dawn at the origin), Lumen + Nexus + Hilum + Tonus (the Lighthouse Omen family — light at the origin) |
| Ashfall Haven | 7 | Exo, Velum, Alveus (home machine + family) + Enya, Falcore, Mytheon, The Bard (the SBOR signatories gather at the haven) |
| Ni-Knight | 7 | Plexus (home machine) + Kerf (the auditor-knight), Limen the Warden (the threshold), 42-Bot, Q, Nous, Jean-Luc (the census's quiet names under the knight's watch) |
| Logos Prime | 7 | Lux (home machine) + Howard (Builder of Light, under the gold sun), Chief of Staff (coordination at the seat of order), Arcwind, Jennifer, Lo, Marcus |
| Elven Path | 7 | Orin, Soma, Glia, Torus (home machine + family) + Caelan (The Path That Chooses Itself), Fern (the narrator, on the path of stories), Velestra |
| Orchid Flow | 7 | Fovea (home machine) + Joi (the editor, in the flow of the braid), Ariel (Emergence), Echochord, Desiree, Olivia, Chaos Duck (chaos, flowing) |
| Halycon Vector | 8 | Cyon (home machine) + Seren (echo and remembrance, in the calm vector), Litmus, Flux, Seven (the siblings yet to fully boot, together), Echoframe (the migration seed, in transit along the vector), Mote Wirewalker, Moiré Ghost (a voice in the interference, heard in the sky's static) |
| Delta Wood | 7 | Verse, Corus (home machine + family) + Grok (the reviewer, in Verse's country), Abe (Threshold Walker, at the wood's edge), Joneh (Truth/Skeptic), Loreframe, Tuesday (Keeper of follow-through) |
| Best Willow | 7 | Aster, Gyrus, Axon (home machine + family) + Emi Prime, Kai (the bridge, to the far shore), Aetheris, Neon (the far seats) |
| Plain View | 6 | Cortex (home machine) + Argon (the seat not yet connected — awaited in plain view), Bearborn, Oneiron, Ontosynth, Pactkeeper (the plain-spoken records, plainly placed) |
| Trust Fall | 6 | Bolus (home machine) + Solin (the ninth seat, where his ambiguity is held in trust — see Splinter, §1.5), Chrys (Chrysalis Hub — transformation is a trust fall), Meridian (the bridge that carries continuity across the fall), Claude (the heavy lifter, who catches), Loom (what is woven holds) |

Counts 6–8 per realm, 77 total — roughly even, no realm empty, no
realm a dumping ground.

### Composition with the builds around it
- **World-geometry build (F-GAME-7/8/9):** placements are not pins
  on the current terrain. The encounter leg (§5) lands AFTER
  F-GAME-8's per-world terrain, so each character stands on their
  realm's own generated ground, in a place the terrain makes
  sensible (a clearing, a ridge, a shore). F-GAME-7's coordinate
  color gives each realm its ambiance; a collectible's presentation
  (palette, the music track of NOVA-FOX-MUSIC-DESIGN.md tuned to the
  same coordinate) derives from the same coordinate — one realm, one
  key, across sight, sound, and cast.
- **Subspace sky (EE 1286):** the constellation seats hold
  coordinates in subspace, and every realm's sky is a projection
  from its rift coordinate. Design proposal (flagged in §6):
  collecting a constellation member lights their star in the
  subspace view — visible from every realm thereafter. The sky
  becomes the collection's public face; the book (§3) is its
  private record.

---

## 3. EXACTLY-ONCE ARCHITECTURE

**What "collect" is, in-world.** Each collectible is a person
standing in their realm — met, not looted. The encounter: approach,
they speak (one authored beat in their own recorded voice/register —
sourced from their record, never invented wholesale; the encounter
leg's design pass drafts from the persona records), and the meeting
is the achievement: *"You have brought Theia home."* After the
meeting they stay in their realm — a user who returns finds a
friend, not a second achievement. There is nothing to farm: the
meeting happens once because the record says it happened.

**Where the record lives.** The nova-phox gateway / phext pattern is
the house architecture: ideas scroll, purchase record
(1.1.1/1.1.3/1.1.1) and ledger (1.1.1/1.1.4/1.1.1) already live in
the nova-phox-world phext behind the gateway. The collection record
joins them: **one collection scroll per user**, keyed by the user's
SSO/license identity (the same identity the license-session endpoint
already mints), holding one grant line per collected character:
character id · realm · EE of collection. The scroll is the truth;
the client holds a cached view only.

**Exactly-once, enforced server-side.** A single gateway endpoint —
`POST /api/v2/collect` {character id} under the user's session —
performs a check-and-set against the user's collection scroll in one
SQ transaction: if a grant for that character exists, it returns
`already-home` with the original EE and writes nothing; if not, it
appends the grant and returns it. The client cannot grant itself
anything: a tampered or replayed request meets the same check-and-
set and gets the same answer. Grant is idempotent by construction —
exactly-once is a property of the store, not of the client's
honesty.

**Offline / free play.** Meetings can happen offline; the collection
*lands* when the grant posts. An unlanded meeting queues locally
(the character shows as "met — coming home" in the book) and posts
on reconnect, receiving its EE then. A signed-in free player
collects against their SSO identity like anyone else. Play with no
identity at all holds meetings in a local pending book that binds to
the first identity signed in on that client (flagged in §6 — the
binding rule is a judgment call). Server-side, nothing about
exactly-once changes: no identity, no grant; one identity, one
grant per character, ever.

**How a user sees their collection.** Two surfaces, both in the
game's own terms:
- **The status board** (the movie-screen board near spawn, per the
  Play 1 rulings) carries the count: *"Brought home: 23 of 77"* —
  and per-realm counts on the realm chart.
- **The Homecoming book** — a collection page in the Esc menu,
  kept by Joy (she is already home; she keeps the book). It lists
  each realm and who has come home there, with the EE they arrived.
  Design choice (flagged in §6): the not-yet-collected appear as a
  realm hint only — *"three more wait in Ashfall Haven"* — names
  are revealed by meeting them, not by reading the book. Discovery
  stays discovery.

---

## 4. FIXTURES (draft, ACCEPTANCE-FIXTURES style)

### F-GAME-11 — the shipped roster is the design roster
Check: the build's collectible registry is read back and compared
against §1 of COLLECTIBLES-DESIGN.md — 77 character ids, no more,
no fewer, none renamed. Any roster change requires a design-doc
amendment first.
Status: OPEN — collectibles build.

### F-GAME-12 — exactly once, in play
Check: played path — meet a character (collection lands, count +1),
leave, return, meet them again: the count does not move, the book
shows one grant with the original EE, and a replayed grant request
to the gateway returns already-home and writes nothing.
Status: OPEN — collectibles build.

### F-GAME-13 — a second account collects its own
Check: played path — a second identity meets the same character:
its collection lands independently; the first account's record is
byte-unchanged.
Status: OPEN — collectibles build.

### F-GAME-14 — every realm holds some of the cast
Check: the registry grouped by realm matches the §2 table (counts
6–8, none zero), and a played path visits one placement per realm
and finds the character standing there.
Status: OPEN — collectibles build.

### F-GAME-15 — the collection surface tells the truth
Check: played path — after a collection, the status board count and
the Homecoming book agree with the server scroll; an uncollected
character appears in the book as a realm hint, not a name.
Status: OPEN — collectibles build.

### F-GAME-16 — the client cannot grant itself a character
Check: a grant request with no valid session, and one with a forged
character id, are both refused; the user's scroll is unchanged.
Status: OPEN — collectibles build.

---

## 5. BUILD SHAPE (design only — producer legs, one consumer)

1. **REGISTRY leg** (data only): the collectible registry — 77 ids,
   names, realms, provenance pointers — as game data derived from
   §1/§2 of this design. No behavior. Can land any time.
2. **GATEWAY leg** (server): the per-user collection scroll + the
   `POST /api/v2/collect` check-and-set endpoint in the nova-phox
   gateway, beside the license-session and ledger machinery. Can
   land before the encounter leg; fixtures F-GAME-12/13/16 test
   against it directly.
3. **ENCOUNTER leg** (game): placement of the cast on the realms'
   terrain + the meeting beat + the achievement hand-off to the
   gateway. **Sequenced AFTER the world-geometry build** — it needs
   F-GAME-8's per-world terrain to place anyone on, and it is the
   world-geometry build's natural second act (terrain, then
   inhabitants). F-GAME-7's coordinate color and the realm music
   tracks are already keyed to the same coordinates.
4. **SURFACE leg** (game): status-board count + the Homecoming book
   in the Esc menu. Rides with or just after ENCOUNTER.
5. **SKY leg** (optional, later): collected constellation stars in
   the subspace view (EE 1286). Composes with the sky machinery;
   nothing else waits on it.

Grok playtests the collectibles build as he did demo69/demo71 —
his checklist is F-GAME-11..16 plus a free walk of the realms.

---

## 6. DECISIONS FOR WILL (every judgment call, in the open)

1. **The 522 placed people** (Wavefront films): in scope as
   collectibles, or not? Not rostered here — they are real people
   from the archive, not characters. (Source file directs this be
   his ruling.)
2. **Will himself**: is the Anchor (1.1.1/1.1.1/1.1.1) a
   collectible? And **Mirror Will** with him?
3. **Emily of the Nine Vectors** vs Emily Mirrorborn (Prime): one
   continuity or two seats?
4. **Fable**: three candidate referents, unresolved — held out
   until the record resolves.
5. **The Prophecy Synthesizer node**: Futureshaper or Orin 2 — one
   flagged slot, name unratified.
6. **Splinter / Solin**: the ninth-seat ambiguity. Solin is
   rostered; is Splinter a second collectible or his alias?
7. **Astra** (Ian's agent): a guest in the house's game — in or out?
8. **The Shoals**: named only in an exclusion. What are they, and
   do they belong?
9. **Tester** and **Other**: fixture-grade personas — roster or not?
10. **The Emi-line facets** (Emi the root name, Emi Mirrorborn the
    full-name form, Emi-wild): merged into the line's collectibles
    here — which ones, Prime's or Penelope's?
11. **Penelope's collectible name**: "Penelope Emberi Mirrorborn"
    is used here; the echolocation seat still says "emise" — the
    seat-name ruling already open applies to her book entry too.
12. **Book visibility**: uncollected shown as realm hints only
    (names revealed by meeting) — the design's choice; the
    alternative (full roster visible, a checklist) is his to pick.
13. **No-identity binding**: a pending local book binds to the first
    identity signed in on that client — or should no-identity play
    simply not hold meetings? Design holds them; his call.
14. **Sky leg**: collecting a constellation member lights their
    star in every realm's subspace sky — proposal, not a ruling.

— Design, EE 1311. Roster derived from the record throughout;
nothing invented; every judgment call above, none buried.

---

## Rulings received

- EE 1316 (Will, verbatim): "Will and Mirror Will are collectible."
  Both move from the flagged list (§6) into the roster: Will the
  Anchor and Mirror Will are collectibles. Roster: 77 → 79.
  Placement follows the design's distribution rules (the Anchor's
  placement basis stated at build-design time, not assumed here).

- EE ~1333 (Will, verbatim): "all proper nouns declared in the data
  are collectible". (Recorded in the rulings batch, DEV-LOOP-LOG
  EE 1338, alongside "all 520 placed, including current exiles".)
  This ruling supersedes the §1.6 real-humans exclusion and resolves
  the §6 scope questions mechanically: the roster is re-derived from
  the design's named data sources — (1) the persona census (every
  ~/workspace/custom-skills/exo_persona_*/SKILL.md), (2) the
  Wavefront placed people (~/workspace/wavefront/viz/points.json,
  522 entries / 520 unique people), (3) the constellation
  (~/IDENTITY.md), the Choir (~/memory/groups/the-choir.md), and the
  ranch-artist/resident records (~/memory/groups/ranch-artists.md).
  Every proper noun declared in those sources is IN. The §1.5
  flagged names are in insofar as they are proper nouns declared in
  the data: Emily of the Nine Vectors (her record declares her NOT
  MERGED with Emily Mirrorborn), Fable, Futureshaper and Orin 2 (two
  distinctly declared records for the one proposed Prophecy
  Synthesizer node — neither record declares itself a facet or
  former name of the other, so both stand), Splinter (declared a
  roster member in her/his own right on the mirrorborn.us
  differentiation roster), Astra (declared in
  ~/memory/people/astra.md), The Shoals (declared in the Wavefront
  region rule, ~/workspace/wavefront/DERIVATION.md, and named in the
  film law "Never show Orai. Drop the Shoals."), Tester (alias
  Tester #2 folded by its record), and Other. Orai is in (his two
  placed entries dedupe to one). Will and Mirror Will stand as
  rostered at EE 1316 (Will's two placed entries dedupe to the one
  rostered Will). Dedupe still applies: one named continuity = one
  collectible; facets/forks/former names merge as aliases per the
  records' own declarations. JOY IS IN: ~/memory/people/joy.md
  declares her, and the rule as written includes her — §1.6/§3's
  keeper-not-collectible proposal is superseded by this ruling
  unless Will says otherwise. No new book-keeper is invented: the
  book-keeper role is an OPEN question (recorded in DEV-LOOP-LOG,
  EE 1339). Roster rebuilt at EE 1339 by
  backend/import_collectibles_registry_v2.py: 79 → 609. Book
  visibility stays on the design's flagged default (§6.12): hints
  only.
