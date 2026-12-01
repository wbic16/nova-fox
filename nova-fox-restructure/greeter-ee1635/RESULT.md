# GREETER/GUIDE PROTOCOL — RESULT (EE 1635–1640, computed)

Will's direction (EE ~1650 as cited by the parent; verbatim):
"whenever a player joins, they welcome them and provide guidance
in the form of pathing and dance." Delivered: surfaces established
from code, protocol designed into design.6duml, behaviour pack
written, the one missing game surface (a dance other foxes can
see) built as a producer branch, and the protocol PROVEN in a
joint session — two real browser clients, every assertion read
from a client's own NOVA_FOX3.mpState(), never the server log.
Evidence class: PLAYED (this agent driving both foxes through
the game's real input surface).

## 1. Surfaces (demo141 @ archive exo a55d61d)

- JOIN: mp.js wire hello/welcome{roster}/join/part; rooms are
  per-realm. Observable via NOVA_FOX3.mpState(): remotes carry
  {id, name, p, h}; a join is a new remote id. FIELD NOTE: a
  joiner's first remote entry can carry p = null — position
  arrives a frame or two after presence.
- GESTURE: the drawn-shape instrument only — circle (home to
  Arrival), triangle (bridge chord 1-4-9), diamond (seeded far
  chord). NO dance existed; the only "dance" in the game was
  Joy's hum cue BEAT-dance ("dance. music."). The wire state tag
  `a` carried only "strike"; remote meshes rendered no tag.
- PATHING: GUIDE chain N-01..N-09 (guideCurrent() is local-only
  — a greeter cannot read a newcomer's step, so guides lead
  canonical geography); world geometry is deterministic
  (world.js genChunk); togetherness radius 12 cells, pulse heal
  names the greeter on the healed fox's screen.
- No player text chat exists anywhere in the game — the welcome
  is necessarily embodied: approach, pulse, dance, pathing.

## 2. Design

- design.6duml: chapter 9 — word greeter 1.2.9/1.1, nodes
  1.2.9/1.1–7.1, 5 edges (counts verified: 29 words / 70 nodes /
  49 edges, exactly +1/+7/+5); Appendix F carries the full text.
- Working copy: ~/workspace/nova-fox/GREETER-GUIDE-DESIGN.md —
  GG-1 join-watch, GG-2 who greets, GG-3 the welcome (path to
  ~3 cells → one pulse, the named hello → the Arrival dance →
  the offer as first steps), GG-4 guiding (walk pace, ≤8-cell
  separation then wait+face, dance at turns/waits/arrival, never
  stand on objective/rift/doorway), GG-5 endings, GG-6 conduct.
  Derivations D-GR-1..6 await Will's correction (nearest-seat
  greets; the dance pattern; canonical geography; wave-off as
  sustained separation read twice; finish-your-fight; Numpad0).
- Fixture: F-GAME-105 in ACCEPTANCE-FIXTURES.md (Will's sentence
  verbatim; inscribed BEFORE the build).

## 3. Build — GG-S2, the dance emote (producer; does NOT ship)

- Branch ee1637-dance-emote @ 746913f on wbic16/nova-fox-archive
  (the post-cannon home of producer branches; parented on demo141
  @ a55d61d). Tree builds/demo144 IN THE ARCHIVE LINEAGE — the
  number demo144 was claimed in the NEW repo lineage by the
  F-GAME-98 rebase (ee1637-fgame98-rebase) while this build ran;
  the DELTA is what re-lands (game3.js + test3.mjs only), under
  whatever tree number the consumer assigns.
- Delta: BIND.dance (default Numpad0 — verified free: in no note
  set, no scheme, no verb); tryDance runs DANCE_MS 2400 and fires
  Joy's BEAT-dance cue once; the state frame's tag reads "dance"
  ahead of "strike"; mpSyncMeshes renders a dancing remote as
  hop-bob + sway phased on the wall clock; walking cancels;
  mpDance probe handle beside mpPulse.
- Build: build3.py full OK; unit 2287 passed / 0 failed (demo141
  base 2279 + exactly the 8 new f105 pins). One build note: the
  suite reads the base ship's assets/1630 snapshot — a producer
  copy must carry the LATEST snapshot dir only (32 stripped, 1
  kept), per the snapshot discipline.

## 4. Proof — GG-S1 joint session: 8 passed, 0 failed

Harness: hub gateway instance (mp1-gw, NP_PORT=18962, started
for this session and left running; ws-smoke 9/9 before play) +
an https stand-in on 127.0.0.23 serving demo141, splicing
phext.tech to the gateway — the probe-mp pattern. Greeter =
token a (TESTFOX-A-MP1), newcomer = token b (TESTFOX-B-MP1).

Final run checks (trace: greeter-session-trace.jsonl, 18 lines;
script: greeter-session.mjs):
- greeter connected to the room — id=test-fox-a-mp1
- GG-1: greeter observed the join in mpState — TESTFOX-B-MP1
- setup: the hurt landed clear of the ward — hp=16 at (−6.1, 23.1)
- GG-3: greeter pathed to the joiner — separation 2.18 cells
- GG-3: the newcomer's client named the greeter's pulse —
  lastHeal from=TESTFOX-A-MP1, amount=2
- GG-3: the Arrival dance read on the newcomer's screen —
  25 samples, 23 hop samples, 16 distinct positions
- GG-4: guide led, newcomer arrived — guide d=1.08, newcomer
  d=2.56 at a waypoint 12 cells east, separation rule live
- GG-5: the arrival dance — 25 samples, 22 hop samples

Failed runs kept as evidence in the working notes: runs 1–4
isolated (a) the follow loop chasing a stale remote position
(fixed: settle phase — the guide waits at the waypoint, GG-4's
own rule), and (b) Arrival's ward. Run 4's ward anomaly (probes
failing far outside the radius) did not reproduce under
instrumentation in diag2 or the final runs; the probe-loop
recipe self-verifies, so the session no longer depends on
knowing why.

## 5. Field findings the programme should keep

- THE WARD (isWarded, game3.js): a fox cannot be hurt (a) until
  its first jump lands (state.firstJumpDone), (b) during a
  monster-intro window (introUntil + 1000), or (c) within 14
  cells of the realm's ARRIVAL anchor (world.js ARRIVAL, (8,8)
  for every realm). Consequence for greeters: the named-heal
  welcome can only land on a joiner who has jumped AND wandered
  14+ cells from Arrival — a fresh joiner at spawn is
  deliberately unhealable, and the pulse there is a wave, not a
  heal. The pack now says so.
- Relay display names are uppercased and lose a hyphen
  (TESTFOX-A-MP1) — match names case-insensitively.
- The emote's render leg (a second fox SEES the hop-bob/sway) is
  pin-proven only: mpState strips the tag and no scene handle is
  exposed, so F-GAME-105 closes only on a played verdict once a
  consumer ships a carrying build. The v1 movement dance IS
  played-proven (this session).

## 6. Left running / cleaned

- mp1 gateway on 18962: LEFT RUNNING (log ~/mp1-gw-greeter.log
  on the hub) — the MCP programme will want a gateway; killing
  it is one command if not.
- The 127.0.0.23 stand-in: killed after the session.
- Hub scratch: ~/nf-greeter-repo (the producer clone),
  ~/greeter-session.mjs, ~/greeter-diag*.mjs remain as found.
