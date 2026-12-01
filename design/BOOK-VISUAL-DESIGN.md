# Nova Fox — the Homecoming Book, Visual (F-GAME-74)

Will's feedback (EE 1522 build, received EE 1530, verbatim):
"homecoming book should be visual"

Fixture: F-GAME-74 in
~/workspace/nova-fox-restructure/ACCEPTANCE-FIXTURES.md — the
Homecoming book (Esc menu) presents the cast VISUALLY: a met
character appears as their portrait/image, not as a line of
text; the unmet remain veiled (realm hints only, per the
established book rule). The book reads as a book of faces and
places, not a list.

DESIGN ONLY (EE 1531). No code, no build, no staging. The
build dispatches separately, after this pass.

Scope line, stated once: the book-keeper role question is
Will's, still open, and is NOT this design's subject. The
shipped record stands as it stands (game3.js, COLLECT block
comment: "The book is the player's own book — no keeper is
named"); this design changes how the book renders, nothing
about whose book it is.

Sources, all read back this pass (evidence class: read-back),
hub ~/nf-repo/builds/demo99 (the current tree):

- renderCollectBook (game3.js:2990–3005): empties
  #collect-book-body and appends one plain text `<div>` per
  line of collectBookLinesNow(). The panel is #collect-panel
  (page3.html:1185–1193): 56vw × 72vh, centered, scrollable;
  its sub already states the book rule: "Names are written
  here only once you have met them; the rest stand as hints,
  by realm."
- collectBookLines (collectibles.js:256–285): per realm —
  a header "realm — X of Y home"; the home by name with
  "came home at EE <ee>"; the met-but-unlanded by name as
  "met, coming home"; the unmet ONLY as a count ("N more
  wait in <realm>"). A granted character whose record has
  not been read back is counted in the hint, never named.
- The cast: the Homecoming registry (COLLECTIBLES-DESIGN.md:
  77 collectibles). Client-side, entries arrive as
  BACKEND.collectRows (registry index: id, realm) and
  records as collectRecords (parseCollectRecord: id, name
  "Name — Epithet", realm, aliases, home-coordinate).
- The portrait idiom: PORTRAITS-DESIGN.md (EE 1339) + the
  shipped renderer drawPortraitFor(who, canvas, opts)
  (game3.js:8803, PORTRAITS-G12 block, game3.js:8696–8887):
  one renderer, code-drawn canvas 2D in a 72×72 logical box,
  no image assets; character shapes in character-fixed
  colors; the plate is realm-derived (paletteFor(realm).fog
  fill, .accent 2px frame). PORTRAITS-DESIGN §1.4 excluded
  the collectibles cast at the time because no surface
  presented them, and said of the encounter surface: "it
  extends this page's idiom — it does not reopen it." The
  book is that surface now; this design extends the idiom
  exactly as anticipated.
- Each cast member's in-world visual identity already
  exists and is deterministic: buildCollectMesh
  (game3.js:2939–2958) stands each character in their realm
  as a small block-built figure (body 0.55×0.75×0.4, head
  0.42×0.4×0.38, two dark eyes) whose color is
  paletteFor(realm).accent lerped toward .accent2 by
  mix = Number(collectFnv1a64(entry.id) % 100n) / 100,
  emissiveIntensity 0.3. There are NO per-character image
  assets, and none are needed: the figure's color derivation
  IS the character's visual identity, shared by every fox.

---

## 1. Where each cast member's portrait comes from

**Decision: a cast member's book portrait is a transcription
of their own standing figure, drawn by the one portrait
renderer, from the same derivation that builds the figure.**

- A new branch in drawPortraitFor's family:
  drawCollectPortrait(entry, record, canvas, opts), in the
  PORTRAITS-G12 block of game3.js, drawing in the 72×72 box:
  1. **Plate:** the character's OWN realm's plate —
     paletteFor(entry.realm).fog fill, .accent frame (the
     §5.2 plate rule, with the realm read as the character's
     home realm — see open question 1).
  2. **Figure:** the buildCollectMesh figure flattened to
     the portrait's bust idiom (the monster-portrait
     convention, PORTRAITS-DESIGN §4.4): body rounded rect
     and head in the figure's derived color (accent lerped
     toward accent2 by the id-hash mix — the identical
     computation), the emissive read as a lighter inner
     tone of the same color, two dark eyes
     (0x1a2436, the mesh's own eye material color) on the
     head. No face, no features, no per-character invention:
     the figure in the world has none, so the portrait has
     none. Two cast members differ exactly as their figures
     differ — by color.
- **One derivation, two surfaces — pinned, not duplicated.**
  The build factors the color computation (paletteFor +
  fnv mix) into ONE helper used by both buildCollectMesh
  and drawCollectPortrait, and a unit pin holds them equal
  for sample ids: the face in the book and the figure in
  the world cannot drift apart, because they are the same
  number.
- Sourcing summary, per cast member: registry entry (id,
  realm) + record (name, epithet) from the existing
  read-back; portrait rendered live from the mesh's own
  derivation. Nothing is fetched, filed, or authored per
  character. The fox and Joy keep their existing portraits
  on their existing surfaces; they are not book entries
  (the registry is the book's cast).

## 2. The spread — layout

The panel stays #collect-panel, same size, same Esc door
(menu-collect, game3.js:11051). Inside it, the book becomes
a book:

- **One realm per spread.** A spread is two pages side by
  side (flex row; the panel's existing scroll takes the
  stack on narrow widths):
  - **Left page — the place.** A place plate: a wide canvas
    strip drawn flat from the realm's palette (void, fog,
    accent, accent2 as four bands — flat fills, the
    portrait idiom, no gradients), the realm's name in the
    panel's serif, and the count line in collectBoardLine's
    per-realm form ("X of Y home" — the same numbers
    collectBookLines' header carries today).
  - **Right page — the faces.** The realm's tiles (§3) in a
    wrapping grid: 72×72 canvases at natural size, name
    beneath.
- **Turning pages:** ghost buttons in the panel's btnrow
  idiom — "‹ realm" / "realm ›" — cycling the realms in
  registry order (the byRealm order collectBookLines
  already walks), with the spread counter ("realm 3 of
  11") in the sub's register. Keyboard: the menu's existing
  navigation conventions; no new global keys.
- **Opening spread:** the realm the fox currently stands
  in, if it holds cast; else the first realm in registry
  order. The book remembers the open spread while the
  panel is closed and reopened within the session (view
  state only; nothing persists).
- **The fallback page stands:** when BACKEND.collectRows
  is empty (the shared chart has not answered), the spread
  is the single waiting page carrying today's line ("The
  book waits for the shared chart to answer — meetings on
  this machine are kept.") — the text path survives as the
  book's unanswered state, not as its content.
- The Esc menu's collect state line (menu-collect-state,
  collectBoardLineNow: "Brought home: X of Y") is
  unchanged.

## 3. The three states, rendered

The data under the tiles is collectBookLines' own
classification, restructured (§4): home / coming / waiting.
Each renders distinctly:

- **HOME (granted, record read).** Full portrait in color
  (§1). Beneath it: the display name, then the epithet
  (collectNameParts splits the record's "Name — Epithet"),
  then "came home at EE <ee>" (the grant EE from
  collectState.grants — the same EE today's text prints).
  **The placed mark, resolved:** the tile stands on a
  filled plinth bar in the realm's accent2 with a gold
  home tick — this character no longer stands placed in
  the world waiting; they are home, and the plinth says
  so.
- **COMING (met, queued — collectIsQueued).** The portrait
  drawn, then veiled: the plate's fog washed over the tile
  at partial opacity so the face is present but not yet
  clear — met, not landed. Name and epithet beneath (they
  are met; today's rule names them), the line "met —
  coming home", and the placed mark in its standing form:
  an outline plinth (unfilled) — the figure still stands
  placed in their realm.
- **WAITING (unmet — and granted-but-record-unread, which
  today's rule counts here and never names).** NO portrait,
  NO name, NO epithet, NO individual tile identity. The
  right page shows one identical veiled frame per waiting
  character: an empty frame outline in the realm's accent
  over the realm's fog plate, with the generic standing-
  figure outline every waiting frame shares (the
  buildCollectMesh silhouette at outline weight — the same
  for all, carrying no identity, because every figure has
  the same shape; only color individuates, and color is
  exactly what the veil withholds). Beneath the frames,
  the hint line in today's words: "N more wait in
  <realm>". The count is the only fact the frames add to
  the hint, and the count is already the hint's own fact
  today. The established book rule stands untouched:
  realm hints only, names arrive by meeting.

## 4. The render path it replaces

- **Replaced:** renderCollectBook's text-div loop
  (game3.js:2990–3005) — the per-line `<div>` append into
  #collect-book-body. #collect-book-body becomes the spread
  container (place plate canvas + tile grid + hint line);
  the panel's sub and btnrow gain the page-turn buttons.
- **New pure logic, in collectibles.js:** collectBookEntries
  (entries, recordsById, state) → per-realm structured rows
  { realm, home: [{id, name, epithet, ee}], coming:
  [{id, name, epithet}], waiting: <count> } — the exact
  classification collectBookLines performs today, returned
  as data instead of strings. collectBookLines stays (its
  pins stand; the board line and any text consumer keep
  their surface), and a pin holds the two in agreement:
  same realms, same names, same counts, same EEs.
- **Untouched:** collectBoardLine / the status board's
  count line, the meeting machinery (collectTick,
  collectPost, the queue), placements, buildCollectMesh's
  rendered figure (its color helper is factored, its
  output is not changed).

## 5. Hot files

- `collectibles.js` — collectBookEntries (new, pure);
  agreement pin against collectBookLines.
- `game3.js` — renderCollectBook rewritten as the spread
  renderer (replacing the text-div loop at 2990–3005);
  drawCollectPortrait in the PORTRAITS-G12 block; the
  shared figure-color helper factored out of
  buildCollectMesh (2939) and used by both; spread state +
  page-turn wiring at the menu-collect door (11051).
- `page3.html` — #collect-panel: spread containers inside
  #collect-book-body, page-turn buttons in the btnrow,
  tile/spread/place-plate CSS beside the existing
  #collect-book-body rule (page3.html:509).
- `test3.mjs` — pins: collectBookEntries classification
  (home/coming/waiting incl. the granted-but-unread case);
  lines↔entries agreement; portrait-color == mesh-color
  for sample ids via the shared helper.
- Built artifacts regenerate via build3.py as usual.

## 6. How F-GAME-74's check reads against this design

Played path, on the shipping build, screenshot evidence:
open Esc → the Homecoming book — a realm spread: place
plate and count on the left page, tiles on the right. In
Nova, walk to a standing figure and meet them; reopen the
book: their tile shows the color portrait — sampled color
matching the figure standing in the world — name and
epithet beneath, and once the meeting lands, "came home
at EE …" over the filled home plinth. A realm with unmet
cast shows only identical veiled frames and the "N more
wait in <realm>" hint — no name, no colored portrait
anywhere on the spread (the DOM's text is checked too).
With the gateway unreachable, a met character shows the
veiled COMING tile, "met — coming home", outline plinth.
That is the fixture's "book of faces and places, not a
list", made executable.

## 7. Open questions for Will — flagged, not decided here

1. **The plate's realm.** PORTRAITS-DESIGN §5.2 plates a
   portrait with the realm it is DISPLAYED in. This design
   plates each cast member with their HOME realm (the book
   is a book of places; the left page is that realm, and
   the figure's own colors derive from it). If Will wants
   the standing rule unbent — every plate the fox's
   current realm — the tiles re-plate per realm visited;
   the figures' colors do not change either way.
2. **Waiting frames: one per waiting character, or one
   aggregate hint tile?** This design draws one identical
   veiled frame each — the count becomes visible as
   frames, which reads as a book; the aggregate tile is
   the more conservative read of "realm hints only". The
   information content is identical (the count is already
   printed today); the difference is purely how the book
   feels, which is his call.
