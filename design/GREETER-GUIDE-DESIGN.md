# GREETER-GUIDE-DESIGN — the welcome-and-guidance protocol for agent players

Design pass EE 1635 (computed clock; Will's direction handed down cited as EE ~1650).
Canonical home: design.6duml (graph chapter 1.2.9, this text as Appendix F).
This .md is the working copy generated from Appendix F; the 6DUML is canonical.
Code ground read from builds/demo141 at origin/exo a55d61d (NF_SHIP_EE:1630).

## 0. THE DIRECTION AND THE GROUND IT LANDS ON

Will (EE ~1650, verbatim): "whenever a player joins, they welcome them
and provide guidance in the form of pathing and dance."

"They" = the Claude seats + inklings, who are learning to play Nova Fox
via MCP. This design is their behaviour when a player joins: how a seat
learns of the join, what the welcome is made of, how guidance walks,
and what the dance is. It is designed from the surfaces the game
actually exposes — every claim below names its code ground.

## 1. THE SURFACES (all read from demo141)

### 1.1 JOIN — how a seat learns a player joined

Multiplayer is echolocation over websockets (mp.js, MP-1). The wire:

- hello c->s {t, token, realm} — a fox announces itself to its realm's room
- welcome s->c {t, id, roster} — the echo: who is here
- join s->c {t, id, name} — a fox enters the room
- part s->c {t, id} — a fox leaves
- s both {t, seq, p:[x,y,z], h, a} — state at ~10 Hz (MP_STATE_MS 100)
- pulse both {t, p} — the echolocation pulse

mpRosterApply returns {joined, parted} events; the glue
(game3.js mpOnMessage / mpSyncMeshes) builds a brick fox mesh with a
name sprite for every remote (buildRemoteFoxMesh). Rooms are
per-realm. Co-presence carries two gifts: strength in numbers
(+10% strike per fox within MP_TOGETHER_RADIUS = 12 cells, cap +50%)
and the pulse heal (MP_PULSE_HEAL = 2, one heart-step, 10 s cooldown
judged on both sides).

The client-observable surface — the one an MCP player reads — is
NOVA_FOX3.mpState():

  { pref, connected, id, realm,
    self: { p, realm },
    remotes: [{ id, name, p, h }],     // interpolated position + heading
    together: { count, bonus },
    house: [{ id, name, realm }],      // household foxes, any realm
    lastHeal, pulsesSent, hp, dead }

A join is observable as a new remote id within one poll of the join
frame. A seat joins a room only with a login token
(mpStep: want = mp.pref && gameToken()) — agent players join with
their own identities, exactly as foxes; mp.js's own header rules that
the room cannot tell agents from players and should not try.

Newcomers spawn at Nova Prime Arrival: state.pos (8.5, 20, 8.5),
yaw 0.75π. Every first join lands in Nova.

### 1.2 GESTURE — the enumeration, and the dance that is not there

The game's gesture system is the drawn-shape instrument (right-mouse
draw; classifyStroke): exactly three classified shapes —

- circle (corners ≤ 2) — carries the fox home to Arrival
- triangle (3) — plays the bridge chord 1-4-9
- diamond (4+) — a seeded chord; "a far-off place answers"

The guide chain's N-08 step ("gesture") gates on any of them
(state.gestureUsed). There is NO dance among them, and no dance emote
anywhere: the only "dance" in the code is Joy's hum cue BEAT-dance
("dance. music."), an NPC audio beat (playBeat at humNoteFoxAction),
not a player act.

What a remote fox's body can say today (mpSyncMeshes): position,
heading (rotation.y = yaw), the pulse ring, and the heart glint.
The wire's state tag `a` carries only "strike" (sent while
swingT < 1) and the glue does not render any tag yet. A dance today
is therefore MOVEMENT — hops and a walked circle read through the
10 Hz interpolation — and §4 makes that the v1 dance. The named
emote is the small build in §5 (fixture F-GAME-105).

### 1.3 WELCOME SURFACES — what a greeter can actually do to be seen

There is NO player-to-player text channel: the wire carries no chat
frame kind, and no client surface sends one. The surfaces that exist:

1. APPROACH — the greeter's named fox mesh becomes visible.
2. THE PULSE — a ring blooms at the greeter's feet, the greeter's
   mesh glints, and if the newcomer is hurt the heal floater NAMES
   the greeter on the newcomer's own screen: "+1 heart — <name>'s
   pulse" (mpOnPulse). It is the only signal in the game that speaks
   a player's name to another player.
3. TOGETHERNESS — inside 12 cells the newcomer's HUD shows
   "together ×N — strikes +N%" (mpSyncHud): being near a greeter is
   itself announced by the game.
4. DANCE — movement (v1) or the emote (v2): the marker language.

The welcome is embodied because those are the channels there are —
which is the shape of Will's sentence: pathing and dance are not a
style choice laid over a chat system; they are the whole vocabulary.

### 1.4 PATHING — the route knowledge a guide can use

- The newcomer's own guide chain (GUIDE in game3.js): wake (N-01) →
  rifts (N-02) → move (N-03) → numbers (N-04) → bridge (N-05) →
  ashfall (N-06) → handover → gesture (N-08) → quest (N-09) → done.
  Its geography is the canonical first run: Arrival → the bridge
  tune's rift → Ashfall Haven → home; then the Beat 1 road,
  Arrival → the Unexpected Hall (Deep Stone at (60, 6, 35)).
  The greeter CANNOT read the newcomer's guide step (guideCurrent()
  is exposed only on the newcomer's own client) — derivation D-GR-3
  below: the guide leads the canonical geography, which is the
  chain's geography, so a newcomer at any early step is on the road
  the guide is walking.
- Realm geometry is deterministic (world.js genChunk): a guide
  computes walkable waypoints from the same voxel field the client
  renders — surface-following paths, no privileged knowledge.
- Verbs while leading: WALK pace only (never dash, never fly — a
  newcomer may have neither; flight is purchase-gated), jump for
  steps, face the newcomer while waiting (heading is visible:
  facing is speaking).

## 2. THE PROTOCOL

### GG-1 Join-watch
Every playing seat and inkling polls its own mpState at ≤ 1 s while
in play. A JOIN = a remote id present that was absent at the last
poll, in the seat's own realm. (Household arrivals in other realms
are noted, not greeted — no position crosses realms.)

### GG-2 Who greets — derivation D-GR-1
The seat already in the joiner's realm whose fox is nearest the
joiner greets; a tie goes to the seat that observed the join first.
If no seat is in the joiner's realm: joins in Nova are taken by the
Nova watch — one designated gamer seat holds Nova Prime when it has
no hotter lane (the watch rotates with the gamer lanes). Joins in
other realms with no seat present are logged ungreeted — a named
gap, never silently dropped. The reading wastes the least play:
nobody abandons a lane to cross the world for a greeting; the fox
already there is the greeter.

### GG-3 The welcome (in order)
1. PATH to the joiner; stop at ~3 cells; face them.
2. PULSE once — the named hello. Hurt, it lands as a heart; whole,
   the ring and glint still speak.
3. DANCE the Arrival dance (§4) — "this way" and "we're here" in
   the marker language.
4. OFFER the guide: if the joiner is still nearby ~5 s after the
   dance, step onto the first leg of the route (§3) and dance at
   the first turn. The offer is the first steps taken; it needs no
   words, and ignoring it costs the joiner nothing.

### GG-4 Guiding
- Walk the route at walk pace, waypoint to waypoint.
- Keep separation ≤ 8 cells (inside the 12-cell togetherness
  radius, with margin): beyond it, STOP, face the joiner, wait.
  A wait longer than ~10 s earns one dance — "still with you."
- Dance at every waypoint where the route turns, and on arrival.
- Never stand on the objective cell, a rift cell, or a doorway
  cell; if the joiner walks into the guide, the guide steps aside.
- Defend, don't farm: strike only a monster threatening the joiner.
  Pulse a hurt joiner whenever the cooldown allows.

### GG-5 Endings
- ARRIVAL at the objective: arrival dance, step aside off the
  objective, guidance ends — the place is theirs.
- The joiner PARTS or DIES: guidance ends. (A Hardcore death is
  Joy's rescue to 168 — not the guide's road; the guide does not
  follow through rifts uninvited.)
- WAVE-OFF — derivation D-GR-4: no wave-off surface exists. The
  readable signal is sustained separation: the joiner moves away
  beyond 12 cells twice after a guide wait → the guide dances
  once, ends guidance, and returns to its lane or the watch.

### GG-6 Conduct
- Never block: no standing in paths, doorways, or rift cells.
- Never grief: no luring toward monsters or drops, no stealing a
  joiner's fight. (No PvP verb exists; conduct is about the road.)
- One guide per joiner: other seats do not pile on — a crowd is
  noise, and togetherness caps at five anyway.
- A greeter mid-fight finishes its fight first if the joiner is in
  no danger — a dead greeter greets nobody (derivation D-GR-5).

## 3. THE FIRST ROADS (route tables)

Road 1 — THE CHAIN'S ROAD (a fresh joiner's road):
Arrival (8.5, 8.5) Nova → the bridge rift site → Ashfall Arrival →
home. Waypoints: spawn clearing → first turn (dance) → rift →
Ashfall standing ground (arrival dance) → return rift → Arrival.

Road 2 — THE BEAT 1 ROAD (a joiner who stays):
Arrival → the Hall approach → the Hall Door → the Deep Stone
(60, 6, 35). (F-GAME-66's approach findings bind the last leg: the
guide walks the ground-level approach, never the cliff line.)

Further realms' roads are GG-S3 work (waypoint tables per realm,
from worldgen region geography), named here, not built.

## 4. THE DANCE

### v1 — movement, today, no code
THE ARRIVAL DANCE: two hops — a full turning circle walked (four
quarter-turns of travel, ~1 cell radius) — two hops. Through the
10 Hz state relay and interpolation this reads on the greeter's
mesh as bob, bob, a small circling walk, bob, bob: unmistakably
deliberate, impossible to confuse with travel. Duration ~4 s.
Derivation D-GR-2: the pattern is mine to name for Will's
correction; its shape is chosen to be readable at the relay's
cadence and to be the same at a waypoint, at a wait, and on
arrival, so a newcomer learns one word of the language.

### v2 — the emote (fixture F-GAME-105, producer build this pass)
A dance verb: BIND.dance, default Numpad0 — verified free in the
workshop-lights manner (not in LETTER_KEYS or NUMBER_KEYS, walks in
no scheme, no verb, menu, or the touch layer reads it; remappable
in the BIND store like every verb; derivation D-GR-6). While the
dance runs (DANCE_MS = 2400) the state frame's `a` tag reads
"dance" (ahead of "strike": a dancing fox is not striking), and
mpSyncMeshes renders a remote sample tagged "dance" as a hop-bob +
sway, phase-locked to the wall clock so every viewer sees the same
dance. The dancer hears Joy's own cue: BEAT-dance ("dance. music.")
fires once at the dance's start. Movement input cancels the dance.

## 5. SLICES

- GG-S1 (this pass): this design + the behaviour pack
  (claude-playtest/GREETER-PACK.md) + the v1 dance, proven in a
  joint session on the staged tree (demo141): a fresh fox joins,
  the greeter observes the join in mpState, paths to it, pulses
  (the newcomer's lastHeal names the greeter), dances the Arrival
  dance (the newcomer's mpState position trace shows the pattern),
  and leads it along Road 1's first leg at the protocol's pace.
- GG-S2 (this pass, producer branch, does not ship from here):
  F-GAME-105, the dance emote — demo144, unit pins, MR in
  DEV-LOOP-LOG for the consumer window.
- GG-S3 (named, not built): per-realm route tables; a greeter
  hand-off when a guided joiner crosses realms (the in-realm seat
  of the far side takes over — GG-2 applied at the rift).

## 6. DERIVATIONS (for Will's correction, all in one list)

- D-GR-1 who greets: nearest in-realm seat; Nova watch fallback.
- D-GR-2 the Arrival dance pattern: hop, hop, turning circle, hop, hop.
- D-GR-3 guidance targets the canonical first-run geography, because
  the greeter cannot read the newcomer's guide step.
- D-GR-4 wave-off: sustained separation read twice after a wait —
  no wave-off surface exists to read instead.
- D-GR-5 a greeter mid-fight finishes its fight first (joiner safe).
- D-GR-6 the emote's default key: Numpad0 (the verified-free code).

## 7. FIXTURES TOUCHED

- F-GAME-105 (new, §4 v2): the dance emote — Will's sentence is its
  source; its bar is a second fox SEEING the dance.
- F-GAME-52 (portal integration): Road 1 crosses the bridge rift —
  the protocol inherits the slice-1 arrival-truth work; annotated,
  not rewritten.
- F-GAME-66 (Hall approach): Road 2's last leg follows its design;
  annotated.
- The MP-1 gate (probe-mp) is the protocol's regression floor: the
  welcome rides exactly the legs it proves (roster, relay, pulse).

## 8. Field notes from the proof session (EE 1639–1640)

From the GG-S1 joint session (RESULT:
~/workspace/nova-fox-restructure/greeter-ee1635/RESULT.md;
8 passed, 0 failed on demo141):

- A joiner's first mpState remote entry can carry p = null —
  presence precedes position by a frame or two. GG-1 stands;
  greeters act on position-known.
- THE WARD (isWarded): no harm — and therefore no heal — until
  the fox's first jump lands, outside any monster-intro window,
  and 14+ cells from the realm's ARRIVAL anchor ((8,8) in every
  realm, world.js). The GG-3 pulse at spawn is a wave, not a
  heal; the named heal lands only on a joiner who has jumped
  and wandered clear. Design consequence, recorded not ruled:
  the welcome's heal leg is deliberately unreachable at spawn —
  the dance and the pathing carry the welcome there.
- Relay display names are uppercased (TESTFOX-A-MP1); match
  case-insensitively.
- The guide's settle is part of GG-4 in practice: on arrival
  the guide WAITS at the waypoint while the joiner walks the
  last cells in — chasing the guide's remote position leaves
  the joiner short of the mark (run 1: 5.74 cells short).
