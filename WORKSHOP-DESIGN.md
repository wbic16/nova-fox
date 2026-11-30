# Nova Fox — Portal Code 168: The Workshop — Design Note

**Stamp:** EE 1392 (coordinator entry) · **Status:** DESIGN — producer item, CLAIMED-BY-CHAT.
**Rulings of record:** Will, EE ~1395 (verbatim): "168 is a nod to God (not stated) - it
teleports you to The Workshop - an all-white world that unlocks crafting tables" ·
EE ~1396: "note: 168 is all light or all dark, depending upon your OS preference" ·
EE ~1397: "you can choose to turn the lights on or off in the workshop, as you wish".
**Fixture:** F-GAME-47 (ACCEPTANCE-FIXTURES.md), inscribed before this note.
**Supersedes:** the EE 1339 record (PORTAL-CODES-DESIGN.md) that found 168 UNGROUNDED and
the world.js comment that kept it deliberately absent. That absence was a ruling of its
time; this ruling replaces it. 539 is untouched, exactly as shipped.

**The nod is dev-record only.** "(not stated)" binds every player-visible surface: no
toast, label, guide line, name, or string in the build states or hints why 168 is the
code it is. The destination is simply The Workshop. The nod lives in this note, the
fixture, and the log — the dev record — nowhere else.

---

## The code

- `PORTAL_CODES` (world.js) gains `{ code: 168, chord: [1, 6, 8], kind: "workshop" }`,
  in the table's own grammar (sorted note set; `portalCodeFor` unchanged). The world.js
  comment recording 168's deliberate absence is rewritten to record both rulings: absent
  per EE 1339 (UNGROUNDED), a destination per EE ~1395.
- Routing: `chordTarget` returns a portal target for kind "workshop" whose destination
  is **The Workshop realm's Arrival** (scroll 0,0; block 8,8) — not the hash pocket the
  other three pocket-kinds land on. The crossing runs through the existing rift
  machinery (openRift → doCross), both ends planted, **not a one-way trip**; S.O.S still
  brings the fox home, as the dial's standing rule promises. Keying 168 from inside the
  Workshop targets the Workshop's own Arrival — a stay in effect; the code can never
  strand the player.
- No new gate: 168 rides the free dial like the other four codes. (The purchase gate
  binds the dial's magnitude/frequency sweep, not tune-playing.)

## The place

- `REALMS` gains `{ id: "workshop", name: "The Workshop", seed: "the-workshop",
  coord: [168,168,168, 168,168,168, 168,168,168] }`. Coordinate basis: the Blade Guide
  precedent — a code's destination coordinate repeats the code (666 stands at
  666.666.666/666.666.666/666.666.666 in CYOA). The Workshop's color does **not** derive
  from this coordinate (the exception below), so the coordinate serves ring geometry,
  distance, and the subspace record only.
- `ARRIVAL.workshop = { x: 8, z: 8 }` — the universal arrival pattern.
- **Not on the realm map.** The Workshop is not one of the eleven realms the map offers
  portals to; the dial alone names it. The build excludes it from the map's
  choose-a-realm list by that enumeration's own mechanism and states which in the MR.
  Enumerations that must tolerate it (test-console route checks over REALMS) pass on
  its defined generation.
- **Generation: flat.** Every scroll of the Workshop generates as one level floor —
  no terrain undulation, no trees or rocks, no monsters, no guardian, no muffins or
  gummies, no collectibles, no realm items. One block material throughout. The only
  placed things are the crafting tables (below). Seam (REALM_GEN entry vs gen
  special-case) is the builder's, stated in the MR; the requirement is the flat,
  featureless generation itself, on the real gen path.

## The lights — the ruled exception to the color rule

The coordinate→color rule (WORLDGEO-DESIGN §2, `derivedPaletteFor`) does **not** apply
to the Workshop. It joins the standing exemptions (void stays 0x000000; the
void/galaxy/atlas-art exemptions) as a named, ruled exception — not a formula change.

- A pure function of the lights state, in world.js, in `paletteFor`'s record shape:
  `workshopPalette(lightsOn)` —
  - **ON:** void, fog, hemiSky, hemiGround, sun, tint, accent, accent2 all `0xffffff`;
    atlas hue 0 with the grey-rule saturation (a grey accent → sat 1.0).
  - **OFF:** all of them `0x000000`.
  - Lighting magnitudes (fogNear/fogFar/hemiI/sunI) are HOME_PALETTE's in both
    registers, so the fox's lamp and emissive accents still read in the dark.
- **State is a view property**, like `state.lamp` — the player's own rendering, never a
  world fact. Two foxes in the Workshop at once each see their own register.
- **Initial state, at each entry:** ON iff the OS reports a light preference —
  `matchMedia("(prefers-color-scheme: light)").matches` — else OFF. Basis: no game
  surface reads the OS scheme today; the pages declare `color-scheme: dark`
  statically, the game's standing register, so the absence of a light preference falls
  to dark. The toggle then owns the register until the fox leaves.
- **The toggle:** a new rebindable action in the bindings table ("Workshop lights"),
  active only in the Workshop, re-applying the palette at once through the same
  application path realm entry uses. **Decision: it does not ride the lamp verb V.**
  Basis: V is the fox's own light (feedback #12) and keeps that meaning inside the
  Workshop too — in the dark register the lamp is how you look closely at a table; if
  V switched the room, the lamp could never shine there. Two lights, two controls;
  they compose. The builder assigns the default key from a verified-unbound key in
  the actions table and states it in the MR.

## Crafting tables — the unlock reading (flagged in the MR)

The record holds **no crafting system**: no recipe, bench, or table exists in code or
guide, and DESIGN.md cut flux-as-a-crafting-input explicitly. The narrow reading is
therefore the implemented one:

- Crafting tables exist **only** in the Workshop — fixtures in the arrival scroll, in
  the telling-door / status-board fixture idiom.
- Using one (the fixture interaction: click / F while facing it) opens the crafting
  table's panel, which shows the materials the fox carries — the dig-carry record
  ("what the chisel breaks, you carry", the record the field guide's digging section
  documents). The bench is where carried material is worked. **No recipes are
  implemented, because none are in the record**; recipes are a ruling Will can give.
- The unlock **does not persist**: tables are a Workshop feature, usable while there.
  Leaving leaves them behind; nothing portable is granted.

## Player-visible copy

One line, in the portal kind-message idiom: "A rift opens — The Workshop waits beyond
it. Walk through." Nothing else is added that names or explains the code. (If the field
guide enumerates realms mechanically from REALMS, its Workshop line follows from the
realm record itself — a place where crafting tables stand — and is acceptable; it
carries no hint of the nod.)

## Hot files

- `world.js` — PORTAL_CODES + its comment, REALMS, ARRIVAL, chordTarget routing,
  workshopPalette + the palette seam, generation seam (REALM_GEN / gen).
- `game3.js` — portal toast map, palette application for the workshop register,
  lights state + the new binding/action, table fixture + panel, realm-map exclusion
  (if the map's list lives here).
- `test3.mjs` — unit pins (below).
- Built artifacts (index.html et al.) regenerate via build3.py as usual.

## Unit pins (on the real code paths)

1. `portalCodeFor` resolves [1,6,8] (and its sorted permutations under the chord
   grammar) to code 168 / kind "workshop"; 666/867/539/314 resolve exactly as before.
2. `chordTarget` for the 168 chord, from a non-Workshop realm, returns the Workshop
   destination (Arrival of realm "workshop"); from inside the Workshop it targets the
   Workshop's own Arrival.
3. `workshopPalette(true)` is the all-white record; `workshopPalette(false)` the
   all-dark record; the Workshop's applied palette does not come from
   `derivedPaletteFor` (the exemption seam, as implemented).
4. The initial-lights seam: a light OS preference yields ON, a dark preference OFF.
5. Realm record: `realmCoord("workshop")` = the 168 coordinate; `ARRIVAL.workshop`
   present.
6. Generation: the Workshop's arrival scroll generates flat with crafting tables
   placed; a non-Workshop realm's generation places no crafting tables.

---

## Cross-note (EE ~1432): Joy's rescue — the tables hold a secret

Will's ruling (EE ~1432, verbatim): "when you die, Joy pulls you to
168 to recover - but doesn't tell you where you are. The coordinate
is hidden in one of the crafting tables." The design lives in
PLAYER-IDENTITY-DESIGN.md (Hardcore section, "Joy's rescue") and is
pinned by F-GAME-56. What touches this design:

- **A second way in.** A dialed entry remains exactly as designed
  above. A **rescue entry** — Joy pulling a Hardcore-dead fox here
  to recover — is a distinct entry state: the portal kind toast
  that names the Workshop does NOT fire, and no player-visible
  surface names the place for the duration of the visit. The
  lights rule is unchanged (OS preference at entry; the toggle
  owns the register until the fox leaves).
- **One table hides the tune.** Of the two tables flanking
  Arrival, one — fixed per player, derived from their holographic
  default coordinate — hides this place's own coordinate. Using
  it opens its panel as designed above, with the tune **1 · 6 · 8**
  standing among the panel's lines; the other table's panel is
  unchanged. The reveal names no destination: the player learns
  a tune, and the dial teaches the rest on the dialed path.
- **The delta rides the identity item.** The tables' panel gains
  the secret as a producer delta of the player-identity item when
  its build resumes (halted at the platform flag, EE 1372) — not
  as a change to the shipped Workshop item, which stands as built.

---

## Cross-note (EE ~1433–1435): viewports in the Workshop

Will's rulings (verbatim): EE ~1433: "In a broken hardcore
world, you can only browse viewports that appear in 168 - they
show places you visited in life." · EE ~1434: "a golden
viewport exists with the moment of your death" · EE ~1435:
"in a normal game, they exist as portals back into the game".
The design lives in PLAYER-IDENTITY-DESIGN.md (Hardcore
section, "Viewports in the Workshop") and is pinned by
F-GAME-57 and F-GAME-58. What touches this design:

- **Windows in the Arrival scroll.** Viewports hang in the
  Workshop's arrival scroll, in an arc around the waking
  point — rectangular frames in the room's own register, the
  visited place visible within in its own derived colors.
  One per realm visited in the life (design reading), no
  labels, and no viewport for the Workshop itself. They join
  the crafting tables as the room's placed things; the flat,
  featureless generation is otherwise unchanged.
- **Behavior splits by the visit's state (EE ~1435, ruled).**
  In the broken state — the Hardcore post-death rescue visit
  of the EE ~1432 cross-note above — a viewport is
  browse-only: using it looks through at the place as it
  stands; no crossing is planted at it, and the exit remains
  the rescue rift / S.O.S. / the dial. In a normal presence
  (arrived by the dialed path), the same viewports are
  portals back into the game: stepping through crosses to
  the shown realm's Arrival, both ends planted as crossings
  plant.
- **One viewport is golden** — framed in Joy's flare gold —
  and holds the moment of the player's death: the death
  place at the death instant, held still. It is the rescue
  death's own window in the broken visit, and persists in
  later presences holding the most recent death. Whether it
  is a portal in a normal presence is a flagged reading in
  the identity design (open item 14), not decided here.
- **The delta rides the identity item**, like the tables'
  secret above: the viewports are a producer delta of the
  player-identity item when its build resumes — not a change
  to the shipped Workshop item, which stands as built.

---

## Cross-note (EE ~1436): the tune for 168 is the Exocortical Aria

Will's ruling (EE ~1436, verbatim): "Use the Exocortical
Aria tune for 168." The design lives in
PLAYER-IDENTITY-DESIGN.md (Hardcore section, "The tune for
168 — the Exocortical Aria") and is pinned by F-GAME-59.
What touches this design:

- **The tune gains its name.** The code section above
  stands as shipped — `PORTAL_CODES` carries 168 with
  chord [1, 6, 8]. The tune for that code is now named:
  the Exocortical Aria. Playing the Aria opens the
  Workshop rift on the standing tune path.
- **The Aria is not defined in the record.** A search of
  the phexts, the game's tune/dial record, the music
  record, and the dated memory notes found no definition
  — the only "Aria" in the record is the narration voice.
  The Aria is recorded as a named, undefined element
  (identity design open item 16); its definition is
  Will's to provide, and none is composed in its place.
  The EE ~1432 cross-note above is read with this one:
  what the hiding table's reveal teaches is the Aria —
  the coordinate is the secret's substance, the Aria is
  how the coordinate is played — and the reveal's
  presentation waits on the definition.
- **The chord question is open.** Whether the plain 1-6-8
  chord still opens the Workshop alongside the Aria, or
  the Aria is the only tune in, is not decided (identity
  design open item 17). The shipped chord stands until
  Will rules.
- **The delta rides the identity item**, like the tables'
  secret and the viewports above — not a change to the
  shipped Workshop item, which stands as built.
