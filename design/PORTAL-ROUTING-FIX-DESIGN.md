# Nova Fox — Portal Routing Fix: portals connect realms (F-GAME-52)

**Stamp:** EE 1420 · **Stage:** DESIGN (producer item, CLAIMED-BY-CHAT)
**Will's words (EE ~1416, verbatim):** "portals do not actually
connect realms - they often just travel around the same single map"
**Fixture:** F-GAME-52, OPEN in ACCEPTANCE-FIXTURES.md — stays OPEN
until the ship's played-path pass.
**Recon of record:** FEEDBACK-PLAY-EE1405.md item 3 + coordinator
read-back on hub builds/demo82 (EE 1420): chordTarget (world.js),
doCross / portalDestInfo / openRift (game3.js), REALMS / REALM_GEN /
TUNNEL_BLOCKS and the Workshop guards (world.js).

## The defect, in one paragraph

chordTarget resolves portal codes 666 / 867 / 539 / 314 to
`{type:"portal", kind, realmId: <the fox's CURRENT realm>}` (314 to
his current scroll; the others to a hash-offset scroll of the same
realm). doCross changes `state.realm` only in its `type:"realm"`
branch, so every non-Workshop portal code takes the pocket branch:
`getScroll(state.realm, …)` loads another scroll OF THE SAME REALM
and the code's effect (a card, a toast, a severance) rides the hop.
portalDestInfo's fallthrough has the same shape, so the rift's far
ring is planted mid-scroll of the origin realm and the portal view
shows the origin realm. The destination realm is never loaded
because the target was built carrying the origin realmId. Code 168
is the exception that proves the machinery: chordTarget names the
Workshop realm, portalDestInfo special-cases it, and doCross
converts it to a realm target and crosses for real.

## Destinations table — where each code actually goes now

Destinations are the GROUNDED ones of PORTAL-CODES-DESIGN.md
(EE 1339), given realm records the way 168's ruling gave the
Workshop one (EE ~1395): a realm of its own, named only by its
tune, absent from the realm map (PORTAL_ORDER) and the dial's
realm list — present in REALMS so every enumeration meets a
defined realm.

| Code | Kind | Destination realm | Coordinate | Basis |
|---|---|---|---|---|
| 666 | blade-guide | `blade-guide` — "The Blade Guide" | [666×9] | CYOA @ 666.666.666/…: "Aetheris: Blade Guide". A code's destination coordinate repeats the code (the record's own precedent, cited in the Workshop's REALMS comment). The fox arrives on the Guide's own ground and the recorded encounter fires there (below). |
| 867 | call | `jenny-codex` — "The Jenny Codex" | [8,6,7,5,3,9,7,3,6] | The Jenny Codex scroll's own coordinate, 8.6.7/5.3.9/7.3.6, read as the realm's 9-component coordinate. The Call wakes the place; the wake fires on arrival there. |
| 539 | weave | `jenny-codex` — the same realm | [8,6,7,5,3,9,7,3,6] | The recorded reading, not re-decided: 539 is the same scroll's second triplet — the Weave the Call reveals. One scroll, one coordinate, one destination realm; 867 and 539 are two tunes to the same ground, their crossing character (Call / Weave) distinct, as the passage's two halves are. |
| 314 | round | the fox's origin realm — the loop | — (origin) | The passage's own definition: the Round Rift "brings the fox around in a circle to its own starting threshold… the tune for coming home by going all the way around." Its destination IS home; what was false was never the destination but the mechanism — a hash pocket-hop wearing a portal's name. Fixed as a true crossing (below), not re-aimed. |
| 168 | workshop | `workshop` — The Workshop | [168×9] | Already crosses correctly (EE ~1395). NOT TOUCHED. |
| 1-4-9 | bridge | nova ⇄ ashfall | — | Already a realm crossing. NOT TOUCHED. |

## The routing change

1. **chordTarget (world.js)** — the portal pre-check returns the
   workshop-shaped target for every code kind:
   - blade-guide → `{type:"portal", code, kind, realmId:"blade-guide", sx:0, sy:0, chord}`
   - call / weave → `{type:"portal", code, kind, realmId:"jenny-codex", sx:0, sy:0, chord}`
   - round → `{type:"portal", code, kind, realmId: <current realm>, sx:0, sy:0, chord}`
     (the origin realm named as the destination — the loop, stated
     in the target, not implied by a scroll offset)
   - workshop → unchanged.
   The hash offset (dx, dy) is no longer computed for portal codes;
   it still serves generic pockets.
2. **portalDestInfo (game3.js)** — portal targets resolve like the
   workshop branch already does: the destination realm's Arrival
   (scroll 0,0, block 8,8) for blade-guide / call / weave, and the
   named realm's Arrival for round. The fallthrough's pocket
   arithmetic remains ONLY for genuine pocket targets. Consequence,
   intended: openRift plants the far ring on the destination's
   ground, buildPortalView renders the destination realm (its
   chunks, its derived palette, its population), and the ring
   geometry spans the true subspace jump.
3. **doCross (game3.js)** — the workshop conversion generalizes:
   any `type:"portal"` target converts to
   `{type:"realm", realmId: target.realmId, code, kind}` and runs
   the realm branch: `state.realm` changes (for round it is set to
   the origin realm it already names — the full realm-entry
   ceremony runs: Arrival landing, sky, gravity, log), pocket
   state clears, `state.lastPortal` and the portal log line record
   the code, exactly as the workshop conversion does today.
4. **Arrival effects relocate, unchanged.** The four kind effects
   that ride the pocket branch today — blade-guide (card +
   severance: a spent Ward Charm cut away, else the pocket's hold
   cut), call (card + wake toast), weave (toast), round (toast) —
   fire on arrival in the realm branch when the crossing carries
   that kind, with their recorded texts and mechanics unchanged.
   (In the realm branch the pocket state is already clear, so the
   severance's else-arm lands exactly as written.) After this
   change no portal target ever takes the pocket branch; the
   pocket branch serves generic pockets only.

## The two new realms, as worlds

Both follow the Workshop's build pattern (REALMS + ARRIVAL +
REALM_GEN + TUNNEL_BLOCKS + named guards), with their own seeds —
generation derives from identity, so each generates its OWN
terrain, palette (the pure coordinate rule, no exceptions), and
life. Neither joins PORTAL_ORDER or the dial's realm list.

- **blade-guide** ("The Blade Guide", seed "blade-guide"):
  REALM_GEN character — stepped, symmetric ground (terrace),
  bare: no canopy, no tree density. Population: the Guide only —
  monster seeding skips this realm and it holds no muffins (named
  guards mirroring the Workshop's, reason of record: the design
  note's encounter is "not a fight, a cutting-away" — the Guide's
  ground is an audience, not a hunting ground). TUNNEL_BLOCKS: a
  distinct lining (a standing pin requires one per realm).
- **jenny-codex** ("The Jenny Codex", seed "jenny-codex"):
  REALM_GEN character — woven, stepped ground (terrace) under its
  own seed. Population: the world's general law (scroll-seeded
  monsters, muffins) — it is a place that sleeps and wakes, not a
  steward's audience. TUNNEL_BLOCKS: a distinct lining.

## Portals vs pockets — the distinction, stated plainly

- **Realm portals** (cross realms through the realm branch):
  the bridge tune 1-4-9, the five portal codes (666, 867, 539,
  314 — 314's destination being the origin realm by its passage's
  definition), standing links, and S.O.S. homing.
- **Pockets** (intra-realm travel, by design): every other
  three-note tune — a hash-named page of the realm the fox is
  already in. The mechanic stays; the masquerade ends: after this
  fix no portal code routes to a pocket, and no player-visible
  surface may present a pocket hop as realm travel. The builder
  audits the pocket's player-visible copy (the BEAT-pocket toast
  line) and reports it in the MR; if the line claims a realm
  crossing, it is corrected to name a page of the same realm —
  wording only, no mechanic change.

## Return travel — reading

A crossing is not one-way unless the record says so, and the
record says so nowhere for these codes. The both-ends return the
Workshop uses applies unchanged: openRift plants both ends, the
standing rift remains behind the fox after a realm crossing, and
stepping back through it is a viaLink crossing home
(portalDestInfo's `point` targets resolve the far end). Each
code's tune also re-resolves from inside its destination (the
target names the destination's own Arrival), so the tune can
never strand the fox — the Workshop's recorded guarantee, now
general. S.O.S. homing is untouched.

## Hot files (one line, for later producers)

world.js (REALMS, ARRIVAL, REALM_GEN, TUNNEL_BLOCKS, chordTarget,
the monster-seed and muffin guards), game3.js (portalDestInfo,
doCross conversion + effect relocation), test3.mjs (portal pins —
existing pins that assert origin-realm routing move to the new
destinations; realm-count pins move 12 → 14), gdial.js (verify
only: the dial's realm list must not gain the new realms), plus
build3.py regeneration of the built module / pages. page3.html
only if the pocket-copy audit lands there.

## Pins the build must carry (unit, on the real paths)

- chordTarget: 666 → blade-guide realm target; 867 → jenny-codex;
  539 → jenny-codex; 314 → origin realm named, no scroll offset;
  168 → workshop (unchanged); a generic tune still → pocket of the
  current realm; the stay replay still → stay.
- portalDestInfo: each portal kind resolves to its destination
  realm's Arrival (never a scroll center of the origin realm).
- Crossing level (at the depth the suite's existing portal tests
  operate): a portal crossing changes state.realm to the
  destination; the return crossing lands home; a 314 crossing
  lands at the origin realm's Arrival with the round kind
  recorded.
- The new realms: REALMS / ARRIVAL / REALM_GEN / TUNNEL_BLOCKS
  entries present and distinct; realmGenKey lines for both differ
  from Nova's (no fallback re-skin); PORTAL_ORDER and the dial
  list do not name them.
