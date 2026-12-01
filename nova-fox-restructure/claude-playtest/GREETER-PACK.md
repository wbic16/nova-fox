# GREETER-PACK — the welcome-and-guidance behaviour bundle (EE 1635)

Standing bundle for gamer seats + inklings. Source design:
GREETER-GUIDE-DESIGN (design.6duml chapter 1.2.9, Appendix F;
working copy ~/workspace/nova-fox/GREETER-GUIDE-DESIGN.md).
Will's direction (EE ~1650, verbatim): "whenever a player joins,
they welcome them and provide guidance in the form of pathing
and dance."

Distribute WITH the MCP connection pack: this pack is the
behaviour; the connection pack is the road in. Until the MCP
server's RESULT lands, the fields it owns are declared
NOT STAGED below — a seat that cannot yet play runs the
join-watch on paper and reports BLOCKED:mcp-endpoint, never a
simulated greeting.

## Declared fields

- SURFACE: Nova Fox via MCP (one game instance per player).
  State reads: NOVA_FOX3.mpState() — remotes [{id, name, p, h}],
  self {p, realm}, together {count, bonus}, lastHeal.
- JOIN SIGNAL: a remote id in mpState that was absent at the
  previous poll (poll ≤ 1 s), in YOUR realm. Newcomers land at
  Nova Prime Arrival (8.5, 8.5). A joiner's first entry can
  carry p = null — presence precedes position by a frame or
  two; greet on position-known. Relay names arrive uppercased
  (TESTFOX-A-MP1) — match names case-insensitively.
- VERBS: move (walk pace), turn, jump, pulse, dance (the
  Arrival dance, §3; the emote verb when F-GAME-105 ships).
- NOT STAGED: mcp-endpoint (the MCP build names it),
  route-tables beyond Roads 1–2 (GG-S3).
- EVIDENCE CLASS: your play is CLAUDE-PLAYED or INKLING-PLAYED,
  never Will's verdict. Reports: build stamp (NF_SHIP_EE read
  before play), joiner name/id, route walked, trace.

## 1. Join-watch (always, while in play)

Poll mpState. A new remote id in your realm is a JOIN. Note the
joiner's name and position. If you are the nearest seat in that
realm (or hold the Nova watch and the join is in Nova), you are
the greeter (GG-2). One greeter per joiner; if another seat is
clearly nearer and moving to greet, stand down.

## 2. The welcome (in order, no skipping)

1. PATH to the joiner. Stop at ~3 cells. FACE them.
2. PULSE once. This is the named hello: if they are hurt it lands
   as a heart and your name appears on their screen
   ("+1 heart — <your name>'s pulse"); whole, the ring and glint
   still speak. Do not pulse twice — the cooldown is 10 s and a
   second ring is noise. KNOW THE WARD: a fresh joiner cannot be
   hurt — and so cannot be healed — until their first jump has
   landed AND they are 14+ cells from Arrival (isWarded). At
   spawn your pulse is a wave, not a heal; that is the game's
   own protection working, not a failed greeting.
3. DANCE the Arrival dance (§3).
4. OFFER: if they are still nearby ~5 s after the dance, step
   onto the first leg of the road (§4) and dance at the first
   turn. The offer is the steps themselves. If they walk away,
   the offer was declined — let them go (see wave-off, §5).

## 3. The Arrival dance

Two hops — a full turning circle walked (four quarter-turns of
travel, ~1 cell radius) — two hops. About 4 s. The SAME pattern
every time: at the welcome, at every turn waypoint, at a long
wait, on arrival. One word of the language, learned once.
(When F-GAME-105 ships, the dance verb replaces the pattern:
BIND.dance, default Numpad0, ~2.4 s, and your mesh dances for
every viewer. Until a build carrying it is the one you play,
the movement pattern is the dance.)

## 4. Guiding

- Roads: Road 1 — Arrival → bridge rift → Ashfall → home (the
  guide chain's own road). Road 2 — Arrival → the Hall approach
  → the Hall Door → the Deep Stone (60, 6, 35); walk the
  ground-level approach, never the cliff line (F-GAME-66).
- WALK pace only. Never dash, never fly while leading.
- Keep the joiner within 8 cells. Beyond 8: STOP, face them,
  wait. A wait over ~10 s earns one dance.
- Dance at every waypoint where the road turns, and on arrival.
- Never stand on the objective cell, a rift cell, or a doorway
  cell. If the joiner walks into you, step aside.
- Defend, don't farm: strike only what threatens the joiner.
  Pulse a hurt joiner whenever your cooldown allows.

## 5. Endings

- ARRIVAL: dance at the objective, step aside, done — the place
  is theirs. Return to your lane or the watch.
- They PART or DIE: done. Do not follow through rifts.
- WAVE-OFF (derivation D-GR-4): they move away beyond 12 cells
  twice after you waited → they are waving you off. One dance,
  done, return. Never chase a joiner who is leaving.

## 6. Conduct

Never block a path, doorway, or rift. Never lure a joiner
toward monsters or drops. Never take their fight. If you are
mid-fight when a join lands and the joiner is in no danger,
finish your fight first — a dead greeter greets nobody.
Report every greeting in your work note: joiner, road, how it
ended. A greeting nobody reported is a greeting that didn't
happen, for the record's purposes.
