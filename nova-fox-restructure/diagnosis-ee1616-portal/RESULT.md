# EE 1617 — Portal-journey played-path diagnosis (F-GAME-52 integration failure)

**EE 1617** (diagnosed 2026-11-29 ~20:40 CST). Diagnosis ONLY — no code
was changed, nothing was built. Tree of record: the shipped EE 1603
build, `builds/demo126` in `~/nf-repo` on aletheia-core, exo head
`e0d4a67`, read-only throughout (replay scripts ran from a scratch
dir on the hub, `~/nf1616diag/`).

Will's played verdict on the EE 1603 build (EE 1616, verbatim):
*"still glitchy - portals don't integrate well with the game - they
feel tacked on and clumsy."*

Method: source read of the whole journey in demo126's `world.js` /
`game3.js`, plus a headless-Chromium replay (this directory:
`diag-portal.mjs` v1, `diag-portal2.mjs` v2 — v1's walks are invalid,
it sent virtual-key-code 0 and Chrome mapped the walk key to a
strafe; v1's rift/link/tunnel snapshots stand. v2 is the played path
of record) that played the journey end to end through the game's own
keys and physics: bridge tune → ring → tunnel → Ashfall → return;
portal code 168 → Workshop → return; realms-panel → Logos → return;
a diagonal-yaw crossing; a transit abort; key-conflict and
wrong-tune probes.

**The journey as shipped, in one paragraph.** Nothing in any realm
is a portal. The player plays three notes (number row, letter row,
on-screen pads, drawn gesture, or flute — all route through
`playNote` → `playChord` → `openRift`); a ring appears 3.4 blocks
ahead of where he stands, wearing the destination's accent, with a
live camera view of the far side; a wormhole bore is simultaneously
crafted and stamped into the terrain from the ring's cell. He walks
into the disc, a white flash fires, and he walks a 15-block
axis-aligned bore; at 12 blocks the crossing executes as an instant
cut — second white flash, velocity zeroed, sky/fog/atlas/monster
meshes swapped in one frame — and he stands on the destination's
Arrival square (block 8,8 in every realm), facing his departure
heading, the return ring 3.4 blocks behind him. The routing is real
(F-GAME-52 held: codes name genuinely different realms). Everything
around the routing is where the clumsiness lives.

---

## Findings, ranked worst-first

### 1. Arrival lies about where you are — wrong name spoken, right name displaced
**Beat: arrive.**

`doCross`'s realm branch has exactly two arrival beats, chosen by a
binary test (game3.js:8526–8528): `realmId === "ashfall"` →
BEAT-cross-ashfall; **anything else** → BEAT-cross-nova, whose line
is *"Nova Prime! Home Base and safety. The monsters cannot find you
here."* (BEAT_LINES, game3.js:1738). There are 14 realms. Arriving
in Logos, the Workshop, the Blade Guide, the Jenny Codex, or any of
the other nine is announced — in voice and in the 8-second toast —
as Nova Prime, home, and safety, including the false promise that
monsters cannot find you there.

Worse, on the crossings where the beat is *right*, its toast never
survives to be read: the last call in the realm branch is
`joyMorseOnExplore("enter")` (game3.js:8572), which fires Joy's
Morse-dial lesson as a 5.6 s toast into the same `#comms` slot
(joyMorseOnExplore, game3.js:8769ff), overwriting the arrival line
at the arrival instant.

Replay evidence (v2): at the crossing sample into **Ashfall**,
`#comms` read *"Joy — the dial speaks Morse. S is ... — three short
taps. Key it back when you're ready."* — not the Ashfall line. The
same Morse line was the arrival text for the **Workshop** and for
**Logos**. The narration-ended list gained **BEAT-cross-nova** on
arrival in the Workshop and again on arrival in Logos — the wrong
name, actually spoken. Only returns to Nova showed a correct
arrival line in `#comms`.

### 2. The tunnel does not run where the ring points
**Beat: transit.**

The ring is planted along the fox's yaw: `riftEnd` offsets 3.4
blocks along the facing direction (game3.js, `riftEnd`). The bore
is not: `tunnelEndSpec` (game3.js:3761–3770) snaps the walk
direction to the dominant cardinal axis. The two geometries agree
only when the fox happens to face a compass point.

Replay evidence (v2, phase E): fox at Nova Arrival facing NE
(yaw −π/4) played the bridge tune. Ring stood at offset
(+2.4, −2.4) — NE, where he faced. The crafted bore's near end was
`dx 0, dz −1` — due north. Walking straight ahead, his x froze at
11.7 (the bore's wall) while z fell: he scraped sideways along the
bore wall for the entire transit and crossed anyway, landing at
(8.8, 8.2) in Ashfall. The player experiences a tunnel that silently
bends his walk 45° with no visual or verbal acknowledgment.

And the bore is never actually walked out of: `transitStep`
executes the crossing at `along >= TUNNEL_LEN - 3` (game3.js:8206;
TUNNEL_LEN = 15, world.js:3317). The last 3 blocks and the far disc
that dresses the bore's end (buildTransitMeshes, game3.js:8080ff)
are decoration the fox never reaches — he vanishes mid-bore (see
finding 7).

### 3. Two unrelated doors: the menu list bypasses the instrument, and the instrument's realms aren't on the list
**Beat: find / tune.**

The realms panel (M / Tab / map button) lists PORTAL_ORDER's eleven
realms (game3.js:10997) and a click on a row calls `openRift`
directly (game3.js:12171–12178) — no tune, no notes, no instrument.
Replay evidence (v2, phase D): `notesPlayed` was 6 before the panel
and 6 after clicking the Logos row; a Logos rift stood planted.
The game's signature mechanic — "numbers are the teleport" — is
optional, and the panel never says tunes exist.

Conversely, the three portal-code destinations (Workshop 168,
Blade Guide 666, Jenny Codex 867/539) are deliberately absent from
PORTAL_ORDER (world.js:99–119 comments), so the panel and the
instrument each reach places the other cannot, with no surface
anywhere that presents them as one system.

### 4. No portal exists in the world to be found
**Beat: find.**

`openRift` has exactly four callers (game3.js): `playChord` (8329,
the tune), the realms-panel rows (12171/12178), Workshop viewport
stepping (8461), and the death rescue (6489, silent). No realm
generation, quest, or landmark ever plants a rift. A player who
misses the guide's one bridge step (N-05, game3.js:9097–9105:
*"Here's your first tune: 1, 4, 9…"*) can walk every realm forever
and never see the game's central object. The portal system has no
presence in the world it connects — it exists only as a UI act
(a tune, or a menu click). This is the root of "tacked on": the
journey's first beat is not in the world at all.

### 5. Every tune succeeds at something — a mistyped tune is a silent long-distance door
**Beat: tune.**

There is no wrong tune. `chordTarget` (world.js:3897ff): bridge →
realm crossing; a portal code → its realm; the current page's tune
→ stay; **every other 3-note set** → a hash-derived pocket hop
(world.js:3905–3907, dx/dy in −2..2 scrolls). `playNote` accumulates
any 3 notes within a 4 s window (game3.js:7569–7595; the window
expiry at 7586 silently discards a partial tune — no feedback that
the tune evaporated either).

Replay evidence (v2, phase G): playing 1, 4, **5** — one digit off
the bridge tune — opened a rift whose far end lands at
(96.5, 32.5) in Nova, ~90 blocks away, announced only by the generic
*"A rift opens — a far-off place in this world."* A fumble at the
instrument doesn't read as a mistake; it reads as the game deciding
to send you somewhere unexplained.

### 6. The instrument is laid over the movement keys
**Beat: tune.**

In the default WASD scheme the letter row is the instrument:
LETTER_KEYS maps Q W E R T Y U I O P [ to notes 1–11
(game3.js:7566), and the keydown handler plays them
(game3.js:12068). W is special-cased: a tap under 200 ms that moves
under 0.5 blocks sounds note 2 on keyup (game3.js:12142–12148).
Replay evidence (v2, phase G): pressing **E** — a key a WASD player
reaches for as a verb/strafe in every other game, and the AWEF
scheme's forward key — put note **3** in the tune buffer; a short
**W** tap put note **2** in it. Only the number row is a clean
surface, and the only place that is ever said is the guide's
"See the numbers along the top?" step (game3.js:9092–9098).
Tuning also never pauses or protects: `playNote` touches no game
state besides the note buffer, so the world (and anything hunting
the fox) runs at full speed while he plays — combined with the key
overlap, tuning under pressure means moving wrong or tuning wrong.

### 7. The crossing itself is a flash-cut wearing a tunnel costume
**Beat: transit.**

`flashPortal` — a full-screen white element struck to opacity 0.85
and faded over 0.9 s (game3.js, `flashPortal`) — fires **twice** per
crossing: at `beginTransit` (game3.js:8070) and again at `doCross`
(game3.js:8469). Between the flashes the player walks; at the
second, everything changes in one frame, mid-stride: position
teleported, `state.vel.set(0, 0, 0)` (game3.js:8516 — momentum
killed), all monster meshes removed from the scene (8524–8525),
palette/fog/sky re-projected (applyRealmSky, 8521), gravity
re-read (enterRealmGravity). The walked tunnel promises continuity;
the delivery is the old instant jump, postponed by 12 blocks of
bore and upholstered with two flashes.

### 8. The door is temporary; the hole it bores is permanent
**Beat: find / transit.**

At `openRift` — before the fox has taken one step — a wormhole is
crafted and inscribed on the shared tunnel scroll
(`ensureTunnelsForLink`, game3.js:7947), and chunk generation
stamps it into both realms' terrain: a 15-block bore, interior
carved to AIR, lat ±2, rel 0..5 (world.js, `tunnelBlockAt`,
3386ff), through whatever hill, hall, or structure stands there.
The *link* is fragile — it folds when the fox wanders 30 blocks
from his end (riftStep, game3.js, RIFT_RANGE) — but the bore
persists until the same fox re-crafts the same realm pair. Every
tune, including a mistyped pocket tune (replay phase G's 1-4-5 link
carried a crafted tunnel), leaves a permanent tunnel pair scarred
into two landscapes, at spots chosen by where the player happened
to be standing when he played. The world accumulates unexplained
holes; none of them reads as "a portal was here."

### 9. Arrival is the same square everywhere, facing your old heading, door at your back, nothing points home
**Beat: arrive / return.**

ARRIVAL is `{x: 8, z: 8}` for all 14 realms (world.js:171–176), and
a via-link landing puts the fox exactly on the far end's landing
ground — that same square (doCross, game3.js:8513–8519).
`doCross` never touches yaw or pitch: the fox arrives facing
whatever heading he departed with. The return ring stands 3.4
blocks **behind** the landing (riftEnd's `behind: true`,
game3.js, `riftEnd`), i.e. behind his back if he kept his heading.
Replay evidence (v2, phase A): landed in Ashfall at (8.5, 8.08),
yaw 0 (unchanged), return ring at dz **+3.82 behind him**. His
orientation information on arrival is: the palette changed, the
(wrong/displaced — finding 1) beat, and nothing else. The guide's
Ashfall step teaches *"Ready to head back? 1, 4, 9"* — re-tune —
not that a door is standing at his back; and re-tuning works only
because `openRift` folds the standing link and plants a fresh one
(finding 11). A player who turns around finds a door he was never
told about; a player who doesn't never learns it exists.

### 10. One link only: any new tune silently destroys your standing way home
**Beat: return.**

`openRift` begins with `closeRift()` (game3.js:7914–7915), folding
whatever link stands, with no toast and no mention. (The only fold
that is ever announced is the 30-block range leash, in `riftStep`.)
So the ruled promise — *"portals remain open and traversable… it's
not a 1-way trip"* (header comment, game3.js:7606ff) — holds only
until the player plays any other tune for any reason: one pocket
hop in Ashfall and the door back to Nova is gone, silently. He can
re-tune the bridge home, but the *standing return* the design
promises evaporated without a word, and nothing in the new realm
tells him so.

### 11. State drops at the seam (enumerated)
**Beat: transit / arrive.**

What a crossing drops or resets that ordinary walking preserves:

- **Momentum**: velocity zeroed at the cut (game3.js:8516).
- **Flight**: `beginTransit` sets `state.flying = false`
  (game3.js:8066) — a flying fox is grounded to walk the bore, and
  flight is not restored on arrival.
- **Pocket state**: `pocketChord` / `pocketScroll` cleared
  (game3.js:8495–8496).
- **Companionship (monsters)**: any dark thing within 6 blocks of
  the ring is carried across involuntarily (`computeCarried`,
  game3.js:7992ff; RIFT_CARRY_RANGE), relocated to the far realm
  with its mode nulled and its trail cold (world.js:2690,
  `carryMonster`). Symmetrically, a monster that blunders into the
  standing ring crosses *by itself* (riftStep) — a fight the fox is
  in can simply leave the realm without him.
- **Glimpse state**: `banterVis.clear()` (game3.js:8560) — the old
  realm's glimpses end at the seam.
- **Joy**: she is not carried; `stepJoy` (game3.js:5949ff) lerps
  her mesh toward the anchor recomputed around the fox in the new
  realm. Replay (v2, phase A): 300 ms after arrival she was still
  3.6 blocks off — briefly absent, then converged. The mildest drop
  on this list, but she visibly isn't *with* you at the cut.
- **Not dropped** (for the record): hp, charms, inventory/economy,
  gravity reading is re-derived per realm by design
  (enterRealmGravity + applyDialReading), and **music is the one
  fully integrated leg** — a dedicated TRANSIT track
  ("12-rift-traversal.ogg", game3.js:632) crossfades in over 1.2 s
  at transit entry and the destination realm's BASE track over
  2.5 s on arrival (game3.js:622, 903–906), with the rift-shift
  motif bound to the link's lifecycle (motif.onLinkEstablished /
  onTransitBegin / onArrival, game3.js:7948, 8068, and
  crossThroughRift). One replay caveat: at the Ashfall arrival in
  phase E the music state read FIGHT — a thing of the dark near
  Arrival had already engaged; arrivals land in the realm's live
  state, with only the 14-block Arrival ward (isWarded,
  game3.js:6440ff) as protection.

---

## The standard the game itself sets (§8)

**The monster intro hold** (`startIntro`, game3.js:5383ff). The
first time a kind of dark thing shows itself, the game: stops the
threat (the thing cannot aggro or harm while `introUntil` stands —
game3.js:5488), **names it on a card with an epithet that teaches
its rule** (MONSTER_INTROS, game3.js:5367ff: name + portrait +
how-to-fight, e.g. the Whistler's *"strike it on the stop, and do
not trust the grin"*), dims the world around it (hemisphere
intensity ×0.45), and holds for 2,100 ms while the player reads.
A new thing is introduced: named, taught, and made safe to meet.

The portal journey does the opposite at its own new-thing moment:
the destination is mis-named (finding 1), its name toast is
displaced by an unrelated lesson (finding 1), no hold or card
exists, and the crossing that delivers the player there is a
flash-cut (finding 7). The craft exists in this codebase — the
intro hold, and the transit music's crossfades (finding 11) —
it has simply never been applied to the arrival.

---

## The worst seam

**The arrival: the stretch from the along-12 cut to the first
seconds standing in the new realm — a flash-cut landing on the
same (8,8) square as everywhere else, facing your old heading,
announced by the wrong realm's name while the right name's toast
is overwritten by a Morse lesson, with your way home standing
behind your back, unmentioned.** Repair that one stretch and the
tunnel, the ring, and the tunes would finally read as one journey;
leave it, and every crossing ends by telling the player he is
somewhere he is not.

## Unproven / limits

- Replay frame rates under SwiftShader are far below a real client;
  all replay timings are therefore reported as distances/blocks and
  event order, never as felt seconds. Walk *speeds* in seconds are
  harness-bound; the geometry (ring 3.4 ahead, bore 15, cut at 12)
  is code-exact.
- The replay's guide state: banter was made live via the shipped
  guide-dismiss path, as in the F-GAME-92 diagnosis. The portal
  mechanics themselves are not guide-gated (playChord/openRift have
  no guide check), so the journey measured is the journey shipped.
- Headless audio: music *state* transitions were read from
  `musicState()`; track files do not load in the harness
  (trackId null throughout), so the crossfade claims rest on the
  music machine's code (game3.js:610–945), not on heard audio.
- The Workshop viewport crossing (game3.js:8440ff) and the death
  rescue's silent rift (game3.js:6460ff) were read but not replayed;
  they share `openRift`/`crossThroughRift`, so findings 2, 7, 9, 11
  apply to them by the shared code path.
