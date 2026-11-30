# Telemetry + Auto-Detection — Design (EE 1652)

Canonical home: design.6duml (graph chapter 1.2.12, this text as
Appendix I). This .md is the working copy generated from Appendix I;
the 6DUML is canonical.

Will (EE ~1654, verbatim): "add telemetry while players explore the
world so you can auto-detect problems". Pointed by his EE ~1653
report minutes earlier — the guardian glitched into the wall on the
EE 1648 build (F-GAME-114): exactly the class of problem telemetry
should have caught before a human did.

Fixtures first (inscribed EE 1652, before any build):
F-GAME-115 the stream exists and is budgeted · F-GAME-116 a
reproduced anomaly raises a candidate flag · F-GAME-117 a clean
session raises no flags and telemetry never taxes play ·
F-GAME-118 the record is phext-native and operational only.

## 1. The emitter (client, telemetry.js)

A new pure-ish module concatenated AFTER game3.js in build3.py's
assembly, so it shares the game's flat scope and reads the game's own
state surfaces (`state`, `sub`, `NOVA_FOX3`) — it never writes game
state. It polls on a 500 ms tick and diffs; event handlers ride
window error events. Everything it sends is derived from state the
game already publishes to its own probes.

Event line format (the record format — one event per line,
space-separated key=value, no free text):

  v=1 sid=<12 hex> t=<ms in session> k=<kind> <fields>

Kinds and fields:
- session: ee=<NF_SHIP_EE> loader=full|lite class=<evidence class>
  num=<public player number, or -> — first event of every session.
- realm: from=<realm> to=<realm>
- pos: realm= x= y= z= (one decimal) — sparse: every 5 s, only if
  the fox moved ≥ 2 cells since the last sample.
- death: realm= x= y= z= cause=<monster kind | fall | unknown>
- collect: realm= score=<total after> — on score change.
- tune: realm= code=<portal code> — a tune was entered.
- cross: from= to= ok=1 — a crossing completed (realm change with a
  portal state present); a tune with no cross is the rollup's signal,
  so the client never has to judge it.
- error: msg=<sanitized ≤120 chars> — window.onerror +
  unhandledrejection; sanitized to [A-Za-z0-9 ._:+-], so no player
  text can ride it.
- perf: realm= frames= p10= p50= p95= long= — fps percentiles over
  the window just ended (realm visit or 60 s), long = frames > 50 ms.
- anomaly: etype=<entity-solid|entity-nan|entity-bounds|
  player-below-floor|state-nan> kind= id= realm= x= y= z=
  path=<up to 6 recent cells, x,y,z joined by ;>
- summary: events= dropped= batches= emit_us= dur_s= — last event of
  a session (on pagehide + on the final flush), carrying the
  emitter's own measured mean emit cost.

Anomaly detection (client-side, 2 Hz, alive monsters in the fox's
realm within 96 cells + the fox):
- entity-solid: the block at the entity's body cell (and the cell
  above) is solid geometry — geoBlockAt's answer, the same surface
  the probes use. A monster standing in a wall is exactly this.
- entity-nan / state-nan: non-finite position or hp, entity or fox.
- entity-bounds: |x| or |z| beyond the realm's generated extent, or
  y outside [-32, 512].
- player-below-floor: the fox's y falls more than 24 below the
  highest solid cell under him in his column (he is under the world).
Each entity anomaly is reported once per entity per 30 s, with a
6-cell recent-path ring kept per entity id.

Budgets (hard, in code, pinned):
- TELEMETRY_EVENT_CAP = 600 events per session; past it, drop
  silently and count the drops for the summary.
- Flush at 25 events or 15 s, one batch in flight, POST via fetch
  keepalive (sendBeacon on pagehide for the final batch).
- Anomaly scan 2 Hz over near entities only; position sampler 5 s.
- Cost: emit() times itself with performance.now() into a running
  mean; the summary reports it. Design budget: mean emit < 50 µs,
  scan pass < 0.5 ms. F-GAME-117 measures fps with the emitter on
  vs off (localStorage nova-phox-telemetry = "off" is the kill
  switch; default on).

Evidence class: localStorage nova-phox-telemetry-class when a
harness sets it (the MCP bridge seeds CLAUDE-PLAYED; the inkling
driver seeds INKLING-PLAYED); else num == 1 reads WILL-PLAYED (the
root node's number is Will's, by his own ruling); else PLAYER.
Public number only — from the identity the board itself shows; when
the game doesn't know it, num=- and nothing else identifies anyone.

## 2. Transport + store (gateway)

POST /api/v2/telemetry on the phext.tech gateway — PUBLIC, like the
giveaway POST, and for the same reason: the lane must cover players
who have no login token yet (a derivation, named: login-gated
telemetry would blind us to exactly the first-run problems that
matter most; abuse is bounded by the hold + schema + size caps
below, the giveaway lane's proven posture).

- Body: JSON envelope {v:1, sid, ee, events:[<line>, ...]} — JSON is
  the transport only; the record of truth is the scroll text.
- Validation: body ≤ 16384 B; ≤ 40 events; every event line must
  match the kind whitelist and its field whitelist (strict shapes,
  length caps). Any violation refuses the WHOLE batch (422) — no
  partial scroll ever exists.
- Rate discipline (the estate's rule, reusing the gateway's
  source_ip machinery): per-IP allowance 300 batches/hour, then a
  600 s hold — refused 429 BEFORE recording. Global ceiling 3000
  batches/hour. A real session produces ≤ ~30 batches.
- Store: phext nova-phox-telemetry, one scroll per accepted batch at
  1.<buildEE>.1/1.1.1/<seq>.1.1 (seq allocated per build EE from an
  operational counter file beside the gateway — state, not record).
  Scroll text: a header line (batch ee= sid= n= recv=<unix>) then the
  event lines verbatim. The phext's header scroll 1.1.1/1.1.1/1.1.1
  carries this schema's description. No JSON file is the record.

## 3. Auto-detection (hub rollup, zero inference)

telemetry_rollup.py (hub-side, beside the dev-loop records): pulls
the telemetry phext from awsbox over the hub route, parses scrolls
by build EE, and runs five detectors over each build's events:

- ENTITY-ANOMALY: ≥1 anomaly event → flag: etype/kind counts, first
  coordinates, sessions involved.
- DEATH-CLUSTER: deaths grouped by (realm, 12-cell grid): ≥3 deaths
  in one cell across ≥2 sessions → flag: realm, centre, radius 6,
  count, sessions. (The shaft signature.)
- ERROR-SPIKE: error rate per session-hour > 2× the previous build
  EE's rate AND ≥5 errors → flag. No previous build → no flag, noted.
- PORTAL-NO-ARRIVE: ≥3 tunes in a build with no cross from the same
  session within 120 s → flag: realm, codes, count.
- FPS-COLLAPSE: a realm with ≥3 perf windows and median p50 < 30 →
  flag: realm, median p50, windows.

Output: telemetry-digest.md in the dev-loop records — per run, per
build EE, each flag written as a CANDIDATE fixture block
(CAND-TEL-<buildEE>-<n>) with its evidence (counts, coordinates,
sessions) and the standing sentence: a flag is a candidate, never a
finding, until replay-verified by a non-producer. The consumer runs
the rollup at each ship and appends the digest section to the ship
entry; flags from real play accumulate between ships and are digested
at the next run.

## 4. Seats emit too

Seat sessions are play: the same emitter runs in MCP/gamer/fuzz
sessions unchanged. The MCP bridge (nova-fox-mcp) seeds
nova-phox-telemetry-class=CLAUDE-PLAYED at boot beside the mp
identity it already seeds; the inkling driver seeds INKLING-PLAYED.
Stress runs therefore feed the detectors — a stress rung that starts
killing foxes in one cell will flag itself.

## 5. Derivations flagged for Will's correction

- D-TEL-1: the telemetry lane is public (no login), bounded by hold
  + schema + size. Alternative (login-only) blinds first-run play.
- D-TEL-2: budgets — 600 events/session, 300 batches/hour/IP.
  Tuned to a real session's shape (~30 batches), not to a policy.
- D-TEL-3: cluster geometry — 12-cell grid, ≥3 deaths, ≥2 sessions.
  (Filed at 6 cells; corrected at EE 1657 on proof evidence: the
  Beat 1 lethal ground is a line at z=23.7 spanning x 38–49 — five
  driven deaths, one hazard — and a 6-cell grid split it across two
  cells so the cluster could never fire. A detector that cannot
  fire on the known hazard is wrong; 12 cells is one room.)
- D-TEL-4: num==1 → WILL-PLAYED tagging (his root-node ruling).
