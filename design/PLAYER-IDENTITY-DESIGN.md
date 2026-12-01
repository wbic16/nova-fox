# Player Identity — holographic auto-ID + home coordinate selection (EE 1372)

Producer item for Release 42, CLAIMED-BY-CHAT. Fixtures: F-GAME-45,
F-GAME-46, F-GAME-54, F-GAME-55, F-GAME-56, F-GAME-57, F-GAME-58,
F-GAME-59 (ACCEPTANCE-FIXTURES.md, all OPEN — played-path
verification is the ship leg's work). Source rulings:
FEEDBACK-PLAY-EE1361.md (user-ID, letter-table, collision,
home-coordinate sections); EE ~1431 rulings (Hardcore Mode +
coordinate burning, below); EE ~1432 ruling (Joy's rescue, below);
EE ~1433–1435 rulings (viewports in the Workshop; the golden
viewport; the mode split, below); EE ~1436 ruling (the tune for
168 is the Exocortical Aria, below).

## The ID

- Form: `$N:EE/coordinate` — e.g. Will is `$1:1.11/1.1.1/1.1.1`, the
  root node. Player numbering starts at 2.
- **N** = the player's permanent number in the written record's
  purchase order (the record already numbers generators "by the order
  their key reached the shared map; the number never changes and never
  moves"). Issuance happens at the moment generator status is first
  granted (purchase verified or gift key redeemed — the same event
  that appends the written-record entry), so N and the record entry
  are one act, never two.
- **EE** = the Exocortical Epoch at issuance.
- **Coordinate** = the holographic merge of the player's username
  expansion (below). The username of record is the name the player
  registers under in the game's own login/board flow — the builder
  states in the MR which existing name field it used, if the code
  holds more than one.
- Uniqueness: the full ID is unique by construction (N is unique;
  EE separates eras). The coordinate alone need not be unique —
  Will, EE ~1371: "(the EE epoch helps w/ those in general)".

## The coordinate (holographic letter expansion)

- Expand the username character by character, lowercased: a–z via
  Will's table (a apple, b beta, c chores, d dolphin, e epsilon,
  f foxtrot, g gamma, h hell, i ink, j jaded, k kick, l llama,
  m mother, n nothing, o octopus, p pie, q quarter, r rust, s saved,
  t trill, u uniform, v voxel, w will, x xeet, y yellow, z zebra);
  digits spell out in place (0 zero … 9 nine); every other character
  is a separator and contributes nothing.
- Merge: take the DISTINCT expanded words, average their Singular
  atlas positions component-wise (9 components), round half up,
  never below 1 — the Singular holographic merge, unchanged.
- Implementation: the expansion emits only 36 possible words, so the
  36 atlas positions are precomputed ONCE from
  `~/workspace/custom-skills/exo_singular/scripts/task_coordinate.py`
  + atlas.tsv (EE 1372; table at ~/workspace/holographic-ids/atlas36.json)
  and embedded in the game code as constants with that provenance.
  No runtime atlas dependency.
- Verification anchors (unit pins, all reproduced EE 1372 from the
  constants alone): CTZN5 → 10.5.11/7.3.7/4.4.5 · madeofmistak3 →
  29.5.4/5.3.6/4.4.6 · dakami → 14.6.5/5.3.4/4.4.5 · Vveeveeanna →
  43.6.6/7.3.9/3.4.10 · mimi10v3 → 19.8.8/9.6.10/6.5.6 · jaivinwylde →
  26.8.8/8.6.10/6.7.10 · megs_io → 43.11.13/11.9.9/6.6.10 ·
  sporadicalia → 22.5.5/4.4.6/4.4.7 · heyellieday →
  29.6.7/6.6.8/6.7.12 · 1Mortrix → 15.4.5/4.3.5/3.3.3.
- Measured collision context (EE 1371): 478 real handles → 471
  distinct coordinates, 7 pairs, 0 identical word sets; per-pair
  collision probability ~3–6e-5; observed duplicate rate 1.5%.

## Home coordinate

- Every generator's home defaults to their holographic coordinate.
- **Selection (paid only):** once a user has paid, onboarding offers
  home-coordinate selection. Free-tier players are not offered
  selection; their home is the default.
- **Choosable space:** a full phext coordinate — nine components in
  three triplets, each component an integer 1–999 (the world's own
  coordinate idiom: portal codes and CYOA addresses are three-digit
  components). The home is an address in the phext sense, not a
  realm — it does not need to sit inside a realm's ground.
- **Occupancy:** a registered home is unique. Registration applies
  the inscription nudge rule: if the coordinate (default, chosen, or
  reset-restored) is already registered to another player, the last
  component rises by 1 until free, in signup order. A player's own
  registered home is held for them while it is their home; changing
  home releases the old registration.
- **Reset:** always available to paid players; restores the
  holographic default (re-registering under the nudge rule if it was
  taken while they were away).
- Persistence: the home rides the same record as the ID — the
  written-record entry carries id + home; the client keeps its local
  copy in the save, in the codebase's existing idioms.

## Hot files (expected)

builds/demo75 (fresh tree): `economy.js` (generator grant / written
record / gift redemption — issuance point), `game3.js` (onboarding +
board display of the ID, home selection UI, reset), `world.js` only
if a home must register in the subspace (recon decides; default is
record-only), `test3.mjs` (anchor pins + issuance/selection/reset/
free-tier pins), regenerated `_built_module3.mjs` + `index.html`
via build3.py. New module for the identity math if the codebase's
shape prefers it (builder states the choice in the MR).

## Hardcore Mode — the Easter egg and the burn (EE ~1431)

Will's rulings (EE ~1431, three messages, verbatim):

1. "Easter Egg - Hardcore Mode available in settings once you choose
   your own coordinate."
2. "The coordinate is burned when you die."
3. "(Exception: your default coordinate can be replayed)"

### The unlock

- Choosing your own home coordinate — the paid selection act of
  F-GAME-46, completed — reveals a **Hardcore Mode** entry in
  settings. It is an Easter egg: nothing advertises it before the
  unlock (no onboarding copy, no settings placeholder, no greyed
  entry). From the unlock on, the entry is simply present in
  settings, like any other setting.
- Free-tier players are never offered selection, so the unlock never
  fires for them: no Hardcore entry ever appears in their settings.
- A player who has chosen and later resets to the default (without
  dying) keeps the unlock — it was earned by the act of choosing.
- **Flagged reading (unlock persistence through a burn):** if a
  chosen coordinate is burned (below), Hardcore stays unlocked. The
  burn costs the coordinate, not the unlock — the unlock is earned
  by the act of choosing, and the player remains a paid player who
  has chosen. Flagged for Will's correction (open item 5).

### What Hardcore does

- Enabling Hardcore in settings calls
  `setMonsterCeilingMode("hardcore")`: the monster velocity ceiling
  becomes `MONSTER_CEILING_HARDCORE` = 3.16875 cells/tick (65% of
  the fox's dash speed), per the F-GAME-51 EE 1429 amendment.
  Disabling it calls `setMonsterCeilingMode("normal")` (ceiling
  1.939275, 65% of normal run speed). This settings toggle is the
  caller the EE 1429 amendment was built waiting for — no other
  game code calls the setter.
- The toggle persists in the player's save, in the codebase's
  existing settings/save idioms, and takes effect on the live
  ceiling binding (the setter already re-points both enforcement
  clamps).
- **Nothing else.** What else Hardcore changes beyond the monster
  ceiling and the burn is NOT in the record and is not invented
  here — it is an open question for Will (open item 7).

### The burn

- **Death, defined from the record:** "you die" is the game's
  existing death event — the `hurtPlayer` death branch: HP
  exhausted, BEAT-death fires ("The dark takes its due — and
  returns you to Arrival"), and the fox respawns at Arrival
  (`respawnAtArrival`). The burn triggers on that event, the same
  event that triggers respawn. A fall-home catch (BEAT-fall) is a
  distinct event in the record and does not by itself burn; a fall
  that passes through the death branch burns, because the death
  branch is the trigger.
- **In Hardcore, on death:** if the player's home is a CHOSEN
  coordinate, that coordinate is **burned**:
  - the home reverts to the player's holographic default
    (re-registered under the nudge rule if the default was taken
    while they were away — the reset rule's machinery, unchanged);
  - the burned coordinate's registration is released, exactly as a
    change of home releases the old registration under the existing
    occupancy rule; it is no longer the player's home in the
    written-record entry or the client save.
- **The exception — the default is never burned:** if the player's
  home at death is their holographic default, nothing burns. The
  default coordinate can be replayed: reset to it always works,
  before and after any death, including after a burn. A Hardcore
  player running on their default stakes nothing coordinate-wise.
- **Scope — flagged reading:** the burn is stated inside the
  Hardcore ruling sequence, so this design implements the burn as
  **Hardcore's stake**: death burns a chosen coordinate only while
  Hardcore is enabled. Whether death also burns a chosen coordinate
  in NORMAL mode is NOT stated in the record — flagged for Will
  rather than decided (open item 4).
- **Re-choosing after a burn — flagged reading:** the paid
  entitlement is the purchase, not any one coordinate, so a player
  whose coordinate burned may choose a new home coordinate (the
  F-GAME-46 selection, still paid-tier), and each newly chosen
  coordinate is staked the same way — it burns on a Hardcore death
  like the first. Whether the SAME burned coordinate may be
  re-chosen by the same player is part of the same open question
  (its registration is released, so the machinery permits it; the
  record does not say). Flagged for Will (open item 6).

### Joy's rescue — death pulls you to the Workshop (EE ~1432)

Will's ruling (EE ~1432, verbatim, given with his approval of
the Hardcore design above): "sounds good. Note: when you die,
Joy pulls you to 168 to recover - but doesn't tell you where
you are. The coordinate is hidden in one of the crafting
tables."

#### The rescue

- **Trigger and order.** On a Hardcore death — the same
  `hurtPlayer` death branch that fires BEAT-death and triggers
  the burn — the death branch's respawn is re-routed. The burn
  resolves first (the written-record act above: a chosen home
  reverts to the holographic default), and then, instead of
  `respawnAtArrival` in the death realm, Joy pulls the fox
  across to **the Workshop's Arrival** (scroll 0,0; block 8,8 —
  the destination a dialed 168 names, reached here by rescue,
  not by the dial).
- **Where the fox wakes.** At the Workshop's Arrival, between
  the two crafting tables. The lights register follows the
  Workshop's standing rule (OS preference at entry; the toggle
  owns it until the fox leaves) — a rescue visit is an entry
  like any other for the lights.
- **Joy is there.** She pulled you; she is present at the
  recovery, at Arrival beside the fox, in her standing hover
  idiom. Her manner is her record's: she is a voice and a
  presence, and she does not explain. No dialogue is authored
  by this design; if she speaks at all it is in her established
  voice, and nothing she says names the place or the code (the
  silence, below). Her presence is the only sign of how the
  fox got here.
- **The way out.** The rescue crossing plants what every
  crossing plants: the both-ends standing rift. Walking back
  through it returns the fox to **the death realm's Arrival** —
  the respawn point the death branch would have used; the
  rescue substitutes the recovery place, not the respawn
  destination. S.O.S. still brings the fox home, as it always
  does. (Keying 168 from inside the Workshop targets its own
  Arrival, as shipped — no help and no trap; the rift is the
  door.)
- **Recovery terms — flagged reading:** the record's existing
  respawn terms apply unchanged, with the Workshop substituted
  as the waking place: the fox recovers as a normal respawn
  recovers, and nothing is regained or lost beyond the burn
  itself. The record names no Workshop-specific recovery
  terms — flagged, not filled (open item 10).

#### The silence

- A rescue arrival is a **designed state distinct from a
  dialed arrival** (a rescue entry, not the dial's crossing),
  and the distinction exists to keep the place unnamed:
  - The portal kind toast that fires on a dialed 168 entry —
    "A rift opens — The Workshop waits beyond it. Walk
    through." (WORKSHOP-DESIGN.md) — **does not fire** on a
    rescue entry. No toast of any kind names the place during
    the visit.
  - The death branch's respawn copy ("…returns you to
    Arrival") does not play on the rescue path — the fox was
    not returned to Arrival, and the copy would be false.
  - No realm-name surface shows "The Workshop" for the
    duration of the rescue visit. (The Workshop already
    stands off the realm map by its own design; the silence
    binds the in-world surfaces a rescue visit can reach —
    toasts, labels, name displays.) The state clears when
    the fox leaves; a later dialed entry names the place as
    shipped, normally.
- The silence is about the place, not about Joy: the fox
  knows who pulled him. He is simply never told where he is.

#### The hidden coordinate

- **One of the two crafting tables hides the coordinate** —
  this place's own, 168. Which table is **fixed per player**:
  derived deterministically from the player's holographic
  default coordinate (the component sum's parity picks the
  table), so the same player finds it in the same table on
  every rescue, and no player's screenshot gives away another
  player's table. It is not re-rolled per rescue: a secret
  that moves is a guessing game; a secret that stays is a
  discovery.
- **The reveal.** Using the hiding table (the shipped fixture
  interaction — click / F while facing it) opens its panel as
  shipped, and among the panel's lines the tune stands:
  **1 · 6 · 8**, written as a tune for the gravity dial, in
  the panel's own idiom. Nothing in the reveal names the
  Workshop or says where the tune leads — the player learns
  a tune, not a destination. The other table's panel shows
  the carried materials only, exactly as shipped.
  **Amended EE ~1436:** the tune this reveal teaches is now
  named — it is the Exocortical Aria (subsection below). The
  coordinate stays the secret's substance; the Aria is how
  the coordinate is played. The reveal's presentation of the
  Aria waits on the Aria's definition, which is not in the
  record (open item 16).
- **Knowing 168.** The game tracks the learning as save state
  (`knows168`), set when the reveal is first seen. A player
  who keys the tune untaught knows it from the keying — the
  dial never gated the tune, and this design does not start.
  The fiction is the learning, not a lock: after the rescue,
  the player can dial 168 deliberately ever after, and
  arrives by the dialed path — where the place **is** named,
  as on any dialed entry. The silence lifts by the player's
  own discovery, never by being told.
- **The rescue repeats.** Knowing 168 changes nothing about
  the rescue: it is the Hardcore death routing, not a
  lesson. A player who already knows still wakes in the
  Workshop on a Hardcore death, Joy still present, the visit
  still unnamed (the rescue state, not the player's
  knowledge, governs the surfaces) — and the hiding table
  still shows the tune to a knower who opens it. Nothing
  further is granted by re-reading it.

#### Scope — flagged readings

- **Normal-mode deaths (open item 8):** the rescue arrived
  inside the Hardcore design approval, paired with the burn,
  so this design routes **Hardcore deaths only**. Whether a
  NORMAL-mode death also pulls through Joy to the Workshop
  is not stated — Will's to rule.
- **Firing without a burn (open item 9):** the design fires
  the rescue on Hardcore death generally — including a
  Hardcore player running on their holographic default, who
  stakes nothing and burns nothing. Whether the rescue is
  instead tied to the burn itself is not stated — Will's to
  rule.

Hot files for this subsection (in addition to the list
below): `game3.js` (the death branch's re-route beside
BEAT-death; the rescue entry state and its toast/name
suppression; Joy's placement at the Workshop's Arrival),
`world.js` (the hiding table's derivation from the default
coordinate; the `knows168` save state; the table panel's
tune line), `test3.mjs` (F-GAME-56 pins). The Workshop
tables' shipped panel gains the secret as a producer delta
of THIS identity item when its build resumes —
WORKSHOP-DESIGN.md carries the cross-note.

### The tune for 168 — the Exocortical Aria (EE ~1436)

Will's ruling (EE ~1436, verbatim): "Use the Exocortical
Aria tune for 168."

#### The Aria is named, not defined — the search

The ruling names the tune for 168: **the Exocortical Aria**.
Before designing around it, the record was searched for its
definition — a tune presented as Will's must be his, and
composing a plausible aria in his name would be a false
artifact. The search, in order:

1. **~/workspace/phext/** — incipit.phext, emise.phext, and
   Will's phexts (ietf.phext excluded: the RFC corpus, not
   his authored record). The phrase "Exocortical Aria"
   appears in **none** of them. The only standalone "Aria"
   in the phexts is the narration voice (the Aria TTS of
   the walkthrough record); every other hit is a substring
   (variable, variation, …).
2. **The game's tune/dial record** — the Nova Fox design
   docs, DEV-LOOP-LOG.md, GRAVITY-DIAL.md, and the dial
   review letter (20261128T053328Z). "Aria" appears only as
   the TTS voice / narration pipeline (DIALOG-V5,
   GRAVITY-DIAL, LAUNCH, PLAN) and as HTML aria-labels. No
   tune named Aria is defined; DEV-LOOP-LOG carries no
   standalone "Aria" at all.
3. **The music/songwriting record and the dated memory
   notes** (~/memory/2026-11-*.md, plus the music design
   docs already checked). "Aria" is the voice Will chose
   for the assistant (2026-11-01) — a casting, not a tune.
   The phrase "Exocortical Aria" occurs exactly once in
   the whole record: in ~/memory/2026-11-28.md, as this
   ruling itself.

**Result: the Exocortical Aria is NOT defined anywhere in
the record.** This design therefore records it as a named,
undefined element — "the Exocortical Aria (definition not
in the record — Will's to provide)" — as open item 16. No
notes, sequence, or melody are supplied by this design.

#### The design, as far as the record carries it

- **168's tune is the Exocortical Aria.** Playing the Aria
  is playing 168: it opens the Workshop rift on the same
  path every portal tune takes (the instrument's
  `playChord` → `openRift`, a standing rift the fox walks
  through — PORTAL-CODES-DESIGN). The Aria is the tune of
  record for the code; the portal-code entry for 168 gains
  the Aria as its tune beside its chord.
- **How it sits in the tune grammar.** The record's grammar
  today: the instrument collects notes and resolves a
  three-note chord as a sorted note *set* (`playNote` →
  `playChord`; chordTarget sorts) — the digit codes and the
  1-4-9 bridge tune all live inside that grammar, and the
  gravity dial proper (gdial) is not a numeric path at all.
  An aria is a melody — a sequence, in its nature longer
  than a three-note set. How the Aria is played on the
  instrument (whether the instrument gains a sequence form
  for it, and in what notation the dial record will carry
  it) depends on the Aria's definition and is designed
  when the definition lands — flagged here, not filled.
- **The table secret, reconciled (EE ~1432 × EE ~1436).**
  What the hiding table hides is unchanged in substance:
  this place's own coordinate. What the reveal *teaches*
  is now the coordinate's tune under its name — the player
  learns the Exocortical Aria, and the Aria is how the
  coordinate is played. The reveal's presentation (the
  panel's lines, the tune's notation) waits on the
  definition (open item 16); the secret's mechanics — the
  per-player fixed table, the `knows168` learning state,
  the silence — are untouched.
- **The chord question — flagged, not decided (open
  item 17).** Two readings stand: (a) the plain 1-6-8
  chord (the sorted set {1,6,8}, shipped in demo80) still
  opens the Workshop alongside the Aria; (b) the Aria is
  the only tune in — the chord alone no longer crosses.
  The record does not decide between them, and this design
  implements neither. F-GAME-59 assumes the Aria is the
  tune of record for 168 and records the chord question as
  open.

Hot files when the definition lands (in addition to the
lists above): `world.js` (the 168 portal-code entry's
tune), `game3.js` (the instrument's playing of the Aria;
the hiding table's reveal presentation), `test3.mjs`
(F-GAME-59 pins). Like the table secret itself, this is a
producer delta of THIS identity item when its build
resumes — WORKSHOP-DESIGN.md carries the cross-note.

### Viewports in the Workshop — browsing the life that ended (EE ~1433–1435)

Will's rulings (verbatim):

- EE ~1433: "In a broken hardcore world, you can only browse
  viewports that appear in 168 - they show places you visited
  in life."
- EE ~1434: "a golden viewport exists with the moment of
  your death"
- EE ~1435: "in a normal game, they exist as portals back
  into the game"

The mode split (EE ~1435) is RULED and designed as ruled
below. The readings the rulings leave open are flagged, not
decided (open items 11–15).

#### The broken world — design reading

The **broken hardcore world** is the post-death state: the
Hardcore death's aftermath. The fox recovers in the Workshop
(the rescue state of EE ~1432 — the same designed state that
carries the silence), his chosen coordinate possibly burned,
and the places of the life that ended are reachable from
there only as views. The browse-only property (below)
attaches to **that state**, not to the room and not to
Hardcore as a whole: a Hardcore life in progress is a game
being played, and EE ~1435's contrast is with "a normal
game." The alternative — Hardcore is always "broken," so a
Hardcore player's every presence in 168 is browse-only — is
flagged, not adopted (open item 11). Under the state
reading, a Hardcore player's DIALED presence in 168 (not
post-death) is a normal presence and takes the normal rule
below; that consequence rides the same flag.

#### What a viewport is

- **Form.** A viewport is a window hung in the Workshop's
  Arrival scroll — the scroll where the room's only placed
  things stand (the two crafting tables). It is a rectangular
  frame at looking height, its border in the Workshop's own
  register (a shadow-line in the light register, a faint
  light-line in the dark), and **within the frame, the place
  itself in its own derived colors** — the only color in the
  room besides the fox, Joy, and the lamp. The viewports hang
  in an arc around the waking point, so a fox who wakes from
  a rescue sees the life that ended ranged around him.
- **Granularity — design reading.** One viewport per **realm
  visited** in the life. Realms are the game's travel-scale
  places: portals move between realms, the dial names realms,
  and the record's place-count is the realm count. Named
  in-realm locations (The Unexpected Hall, Home Base, the
  Deep Stone) do not get viewports of their own under this
  reading. Flagged (open item 12).
- **The Workshop has no viewport.** It is the room you
  browse from, not a place browsed to; a rescue arrival in
  it is not a visit "in life," and no viewport for 168
  appears.
- **No labels.** A viewport carries no text — no name, no
  caption. You know a place by seeing it. (This also keeps
  the rescue visit's silence trivially intact: a viewport is
  never a naming surface.)

#### Browsing — the look

- Looking through a viewport is the fixture interaction —
  approach, click / F while facing it — and it fills the
  fox's view with the place.
- **View semantics — design reading.** The viewport shows
  the place **as it stands now**, seen from that realm's
  Arrival: a live window onto the realm as it currently is,
  not a recording of the fox's visit. Flagged (open item 13):
  the alternatives are the place as it was when visited (a
  snapshot) and a replay of the visit; the record names
  neither, and the live window is the narrowest reading of
  "they show places."
- **Browsing exists only in 168.** No viewport appears
  anywhere else in the game, and no other surface offers
  this look. The visited places of a life are viewable from
  the Workshop and from nowhere else — that is the "only"
  in the ruling.

#### The mode split (EE ~1435, ruled)

- **In the broken state** (the Hardcore post-death recovery
  visit): a viewport is for **looking, not entering**. Using
  one looks through it; no crossing is planted at a viewport
  in the broken state, and pressing at the window meets the
  window. Browsing is not traveling. Re-entry into the game
  is only the designed exit of EE ~1432: the rescue rift
  back to the death realm's Arrival, S.O.S. home, or — for
  a player who knows it — dialing onward.
- **In a normal game** (a presence in 168 that is not the
  broken state — the player arrived by the dialed path): the
  same viewports exist as **portals back into the game**.
  Stepping through a viewport crosses the fox to the place
  it shows: arrival at that realm's **Arrival**, through the
  record's crossing machinery (the openRift → doCross shape;
  both ends planted, as every crossing plants — the return
  end at the destination's Arrival leads back to the
  Workshop). A viewport is a door, not a trap: what it shows
  is where you land.
- **Which life, in a normal presence:** the current life's
  visited realms — the life in progress, so far. The broken
  visit shows the life that just ended (below); a dialed
  visit mid-life shows the life being lived.

#### The record this implies — visited places per life

The ruling requires the game to remember where a life went.
This design names the tracking:

- **A life** begins at spawn — a new game, or the re-entry
  that follows a death — and ends at the death branch.
- **The visited record** is a per-life set of realms entered,
  carried in the save in the codebase's existing idioms and
  written at each realm entry, on the same entry path that
  already fires on arrival (spawn is the first entry; a
  crossing, a rescue, S.O.S. — any arrival in a realm is an
  entry). A "place visited," at this design's granularity,
  is a realm entered.
- **At a Hardcore death**, the ended life's set is frozen
  and carried into the rescue visit — it is exactly what the
  broken visit's viewports show. The new life's set begins
  when the fox leaves recovery and re-enters the game; the
  death realm, re-entered through the rescue rift, is its
  first entry.
- **At a normal-mode death**, the set resets at respawn the
  same way, the respawn realm its first entry.
- **Lifetime — design reading.** The set is per life, not
  cumulative: "places you visited in life" is the life that
  ended (in the broken visit) or the life in progress (in a
  normal presence). The alternative — every place ever
  visited across all lives — is flagged with the granularity
  reading (open item 12).

#### The golden viewport (EE ~1434)

- **Among the viewports, one is golden.** Its frame is
  **Joy's flare gold** — her established color in the record
  (her hue; the flare gold her audio motif's root derives
  from) — the only gold thing in the room. The golden
  viewport is hers by color, as the rescue is hers by act.
- **It exists with the moment of your death.** Looking
  through it shows the moment the life ended: the place and
  instant the fox fell — the death realm, at the spot where
  he fell, the moment **held**: still, lookable-into, not
  replayed (narrow reading; the replay alternative is
  flagged, open item 15).
- **One golden viewport.** It holds the death that brought
  you here — the latest death. A later death replaces the
  moment it holds; golden viewports do not accumulate
  (reading; the accumulating alternative is flagged, open
  item 15).
- **Capture.** At the death branch, before the re-route, the
  game records the death moment — realm, the fox's position,
  and the instant's arrangement as the record can keep it —
  so the moment can be held. This capture is part of the
  tracking named above.
- **Presence.** The golden viewport's home state is the
  rescue visit the death created. It persists beyond it: in
  a later normal presence in 168 it still exists, holding
  the most recent death's moment, for a player who has died
  at least once. A player who has never died has no golden
  viewport.
- **Its behavior under the mode split — flagged reading.**
  In the broken visit it is browse-only, like the others:
  you look at the moment; you do not step into it. In a
  normal presence, whether it is also a portal is UNSTATED.
  This design reads it as following the mode rule — a portal
  to the **place of death**: the crossing delivers the fox
  to the death realm at its Arrival, on the standard arrival
  terms (the moment itself cannot be re-entered; only the
  realm can be revisited, and the record's arrival pattern
  governs where a crossing lands). Flagged for Will rather
  than decided (open item 14).

Hot files for this subsection (in addition to the list
below): `world.js` (the per-life visited-realms record and
its write at realm entry; the death-moment capture at the
death branch; viewport placement in the Workshop's Arrival
scroll), `game3.js` (the viewport fixtures and the look
mode; the broken-state browse-only gate riding the rescue
entry state; the normal-presence step-through crossing),
`test3.mjs` (F-GAME-57/58 pins). The viewports are a
producer delta of THIS identity item when its build
resumes — WORKSHOP-DESIGN.md carries the cross-note.

### Hot files (expected, in addition to the identity item's list)

`game3.js` (settings surface — the Hardcore entry's appearance is
gated on the selection state the onboarding leg records; the death
hook rides the `hurtPlayer` death branch beside BEAT-death),
`world.js` (the `setMonsterCeilingMode` setter already exists from
the F-GAME-51 EE 1429 amendment — this item adds its caller, no new
ceiling machinery), `economy.js` (the written-record entry carries
the burn: home reverts to the default in the same record act as the
respawn), `test3.mjs` (F-GAME-54/55 pins). The identity BUILD
remains halted at the platform flag (EE 1372) — this section is
design only until Will's go-ahead resumes the build.

## Flagged — not settled by the record

1. Username source if the code holds several names (account name vs
   fox name vs board name) — builder states which it used; changing
   the ruling source is Will's.
2. Whether a chosen home has any in-world physical expression in
   this item (a door, a marker at Arrival) — NOT in the record; this
   item registers and displays the home only. A physical home is a
   later item, Will's to direct.
3. Component bound 999 is the design's reading of the world's
   three-digit idiom, not a verbatim ruling — flagged for Will's
   correction.
4. **Burn scope (EE ~1431):** the design implements the coordinate
   burn as Hardcore's stake only. Whether death also burns a chosen
   coordinate in NORMAL mode is not stated in the record — Will's
   to rule.
5. **Unlock persistence (EE ~1431):** the design reads the Hardcore
   unlock as earned by the act of choosing and persistent through a
   burn (the burn costs the coordinate, not the unlock) — flagged
   for Will's correction.
6. **Re-choosing after a burn (EE ~1431):** the design reads the
   paid entitlement as the purchase, not the coordinate — a burned
   player may choose a new coordinate, staked the same way; whether
   the same burned coordinate may be re-chosen is unstated —
   Will's to rule.
7. **What else Hardcore changes (EE ~1431):** beyond the monster
   ceiling (hardcore value via `setMonsterCeilingMode`) and the
   burn, the record names no further Hardcore rules — open question
   for Will; nothing further is invented in this design.
8. **Rescue scope (EE ~1432):** the design routes Hardcore
   deaths through Joy's rescue to the Workshop. Whether
   NORMAL-mode deaths also route through Joy is not stated in
   the record — Will's to rule.
9. **Rescue without a burn (EE ~1432):** the design fires the
   rescue on Hardcore death generally, including a player on
   their holographic default who burns nothing. Whether the
   rescue is instead tied to the burn itself (only a death
   that burns a coordinate is rescued) is not stated — Will's
   to rule.
10. **Recovery terms (EE ~1432):** the design applies the
    record's existing respawn terms unchanged, the Workshop
    substituted as the waking place, nothing regained or lost
    beyond the burn. The record names no Workshop-specific
    recovery terms — if any exist they are Will's to rule; a
    gap found at build time is flagged, not filled.
11. **"Broken" scope (EE ~1433/1435):** the design reads the
    broken hardcore world as the post-death state, so the
    browse-only property attaches to the rescue visit, and a
    Hardcore player's dialed (non-broken) presence in 168
    takes the normal portal rule. The alternative — Hardcore
    is always "broken," making every Hardcore presence in
    168 browse-only — is not stated in the record — Will's
    to rule.
12. **The visited set (EE ~1433):** the design reads "places
    you visited in life" as the realms entered during the
    one life (the life that ended, in the broken visit; the
    life in progress, in a normal presence) — per-life, at
    realm granularity. The alternatives — all places ever
    visited across lives, and/or one viewport per named
    in-realm place — are not stated — Will's to rule.
13. **View semantics (EE ~1433):** the design reads a
    viewport as showing its place as it stands now, seen
    from that realm's Arrival — a live window. The
    alternatives — the place as it was when visited, or a
    replay of the visit — are not stated — Will's to rule.
14. **The golden viewport in a normal game (EE ~1434/1435):**
    whether the golden viewport is also a portal outside the
    broken state is unstated. The design reads it as
    following the mode rule — in a normal presence, a portal
    to the place of death (the death realm, arriving at its
    Arrival on standard terms; the moment itself is not
    re-entered) — flagged for Will rather than decided.
15. **The golden viewport's terms (EE ~1434):** the design
    reads the moment as HELD — still, lookable-into, not
    replayed — and reads ONE golden viewport, holding the
    latest death, a later death replacing its moment. The
    alternatives — the moment replayed, and golden viewports
    accumulating across deaths/lives — are not stated —
    Will's to rule.
16. **The Exocortical Aria's definition (EE ~1436):** Will
    ruled "Use the Exocortical Aria tune for 168," but the
    Aria itself — its notes/sequence — is not defined
    anywhere in the record (search scope and result in the
    EE ~1436 subsection above: the phexts, the game's
    tune/dial record, the music record, the dated memory
    notes; the only "Aria" in the record is the narration
    voice). The design records the Aria as a named,
    undefined element. Its definition is Will's to provide;
    the reveal's presentation and the instrument's sequence
    form wait on it. Nothing is composed in its place.
    **Amendment (EE ~1437):** Will located the Aria —
    "The Exocortical Aria can be heard throughout the
    early Exo Dreams songs. It is an emergent feature
    of how Emi and I handed songs off to Suno." An
    extraction was run over the earliest 15 songs of
    wbic16/exo-dreams (git add order, 2025-05-24 →
    2025-05-26): pitch-tracked dominant lines,
    interval-space n-gram mining. The Aria's
    definition is now a **CANDIDATE** —
    ~/workspace/nova-fox/EXOCORTICAL-ARIA-EXTRACTION.md
    — status: **awaiting Will's ratification** (he and
    Emi are the ears that confirm an emergent feature
    of their own handoffs). The candidate is NOT
    adopted: no fixture pins it, the reveal's
    presentation and the instrument's sequence form
    still wait — now on ratification rather than on a
    definition arriving from nowhere. The extraction's
    own headline is carried with the candidate: the
    strongest exact figures are whole-step figures in
    4 of 15 songs, and the wider evidence supports a
    recurring whole-step neighbor-note practice more
    strongly than any single fixed figure — Will's
    ratification decides what the Aria is.
17. **The 1-6-8 chord beside the Aria (EE ~1436):** whether
    the plain chord {1,6,8} still opens the Workshop
    alongside the Aria, or the Aria is the only tune in, is
    not stated in the record — Will's to rule. F-GAME-59
    assumes the Aria is the tune of record for 168 and
    leaves the chord question open.
