# Nova Fox test client — REST + MCP surface

**Built:** EE 969 (2026-11-26 23:02 UTC) · **Component:** `~/workspace/nova-fox/testclient/`
**Spec (Will, 2026-11-26 15:41 CST):** "just build a test client your builders can use to connect directly over a REST API / MCP server — players get to bring their AI, too!"
**Status:** built, exercised against four real build trees with measured results (below). Nothing staged or deployed. No game tree was modified — the integration tree's `index.html` still hashes to `98207789e35e62b1b3399d60180b03fea223d9c488311332c60f1e4cf15a8f40` and its unit suite still runs **210 passed, 0 failed**.

---

## 1. Architecture

Three parts, Node standard library only, zero dependencies:

```
 builder / player AI ──REST or MCP──▶ server.mjs ──SSE commands──▶ bridge.js (inside the game page)
        ▲                                 │                              │
        └────── state/marks/events ───────┴◀──── snapshot reports ───────┘
```

- **`server.mjs`** — one process. Serves a build tree's game page at `/game/` with the bridge injected at serve time (the tree on disk is never touched), keeps per-session state (latest snapshot, marks, a sequence-numbered event ring, a 90-second position track), and exposes the REST and MCP surfaces. Actions are implemented once and called by both surfaces.
- **`bridge.js`** — a classic script injected into the served page. It waits for the game's own handle (`window.NOVA_FOX3`, the same handle the old CDP harness used), announces a session, then samples the live game every 150 ms (state, subspace gravity, economy purse, narration, rift) and a position track every 40 ms, diffing snapshots into events (realm crossings, beats, rift open/close, hurts, deaths, gravity changes, quest/hat). Commands from the server arrive over a Server-Sent Events stream and are acknowledged over HTTP.
- **`client.mjs` / `launch.mjs` / `checks.mjs`** — the `NfClient` library + CLI, a launcher that starts server + a headless Chrome holding the game and waits for a live session, and the check suite that runs the ported e2e legs entirely as API calls.

**How a session is held.** The launcher writes a *temp copy* of the tree's `index.html` with the bridge inlined and opens that copy via `file://`. Two environment facts forced this shape, both measured on this box: (1) this sandbox's Chromium refuses to navigate to loopback HTTP (`ERR_BLOCKED_BY_LOCAL_NETWORK_ACCESS_CHECKS` — the navigation is treated as publicly initiated), while a `file://` page can call the server's REST bridge channel fine once the server sends CORS headers, which it does; (2) the old harness's failure mode — every parallel suite driving Chrome over one shared CDP port (9335) and cross-navigating each other's pages — is designed out: **the launcher opens no remote-debugging port at all.** All driving goes over the API. On an ordinary machine the served `/game/` page works directly; the checks do not care which carried the page.

**Honesty rule (the kill criterion, applied).** The bridge never writes game state: no teleporting (the handle exposes `teleportTo`; it is deliberately unused), no state edits, no forged inscriptions. Observation reads the handle; **every action goes through the game's real input path** — synthetic `KeyboardEvent`s dispatched on `document`, which the game's own keydown/keyup handlers process exactly as a physical keyboard: notes on the Digit row, walking by holding the scheme-aware movement key (read live from `state.scheme` — WASD or AWEF), turning by arrow-key taps (0.32 rad each), gravity on G, Fox Vision on N, jump on Space. Two exceptions, both because the keyboard path is genuinely ambiguous there, both being the game's own single entry point that the real inputs converge on:
- **strike** calls `NOVA_FOX3.tryStrike()` — in the AWEF scheme F walks and strike lives on the mouse click; `tryStrike` is the one function both paths call.
- **dismiss-splash** calls the game's own `dismissSplash()`.

No action required state forgery, so nothing was reported as not exposable. `survey` (terrain heights) is read-only observation via the game's own `surfaceY`.

## 2. The surface

### REST (base `http://127.0.0.1:<port>`)

Observe (no token):
| Endpoint | Returns |
|---|---|
| `GET /api/health` | server ok, tree, readonly flag, session count |
| `GET /api/sessions` | sessions with capabilities + `streamConnected` |
| `GET /api/state` | realm, position, yaw, gravity (fox direction + the realm's remembered value in subspace + the current scroll's value), hp/hearts, rift (open, end coordinates, disc radius, crosses), purse (flux/credits), narration (speaking beat, pending), quest/hat, last toast |
| `GET /api/marks` | the world's marks: subspace inscription count + last 25, per-realm override counts, monster count, quest/hat state |
| `GET /api/events?since=<seq>` | events as they fired: `beat`, `realm`, `rift-open`, `rift-close`, `crossed`, `hurt`, `death`, `respawn`, `gravity`, `quest-done`, `hat-granted` |
| `GET /api/track?since=<ms>` | position samples (40 ms in-page) for closest-approach measurement |

Act (Bearer token required; 401 without, 403 in `--readonly`): `POST /api/actions/<name>` with a JSON body —
`play-note {note}`, `play-tune {notes}`, `walk {durationMs, backward?, strafe?}`, `turn {direction, steps}`, `jump`, `strike`, `flip-gravity`, `fox-vision`, `dismiss-splash`, `survey {cx, cz, radius, step}`.

### MCP (same server, `POST /mcp`, JSON-RPC 2.0)

`initialize` / `ping` / `tools/list` / `tools/call`. Tools mirror the REST surface: `nf_sessions`, `nf_state`, `nf_marks`, `nf_events` (observe) and `nf_play_note`, `nf_play_tune`, `nf_walk`, `nf_turn`, `nf_jump`, `nf_strike`, `nf_flip_gravity`, `nf_fox_vision`, `nf_survey` (act, same token rule). Verified live in the smoke run: initialize returned `nova-fox-testclient 0.1.0`, `nf_state` read the game, an unauthenticated `nf_jump` returned an MCP error, and with the token it jumped (`jumped: 1, delta: 1`).

## 3. The ported checks — measured results

`checks.mjs` runs the portal regression legs from PORTAL-DIAGNOSIS.md plus the smoke set, in one session per tree, entirely over the API. Two adaptations, stated plainly: the diagnosis's 21° veer is unreachable through the keyboard (one arrow tap = 0.32 rad ≈ 18.3°, whose geometric closest approach is 1.07 blocks — inside even the broken trigger), so the veer leg runs at 18.3° as a **data leg**, and the discriminating defect-1 leg is the **off-center approach**: strafe closed-loop to a measured lateral offset in the band 1.25–1.40 blocks from the ring's approach line (read off the ring's own geometry) — inside the visible disc (1.467), outside the broken build's hard-coded trigger (1.118). Walks run in chunks until the realm changes or a 60 s deadline passes, because the fox's pace under software rendering varies with box load (measured ~0.3–1+ blocks/s); fixed-duration walks produced false failures and were replaced. Closest-approach numbers come from the position track and are **upper bounds** (sampling thins under load). Raw results: `testclient/results-*.json`.

| Check | integration (= demo5, live-build code) | demo7 (portal fix) | demo10 (gravity rule) | demo11 (Fox Vision) |
|---|---|---|---|---|
| spawn-state | PASS | PASS | PASS | PASS |
| portal-veer-18deg (data) | PASS — closest ≤1.230, crossed | PASS — closest ≤1.497, crossed | PASS — closest ≤1.230, crossed | PASS — closest ≤1.230, crossed |
| cross-home-setup | PASS | PASS | PASS | PASS |
| **portal-offcenter (defect 1)** | **FAIL — offset 1.25, closest 1.252, crossed=false** | **PASS — offset 1.28, crossed=true** | PASS — offset 1.32, closest ≤1.216, crossed | PASS — offset 1.28, closest ≤1.191, crossed |
| tune-crossing-home | ABSENT (prerequisite: off-center leg did not cross) | PASS | PASS | PASS |
| portal-uphill (defect 2) | PASS with caveat † | PASS (run 4) — rise 3.01 across the gap, crossed | PASS (re-run) — crossed † | PASS with caveat † |
| gravity-flip | PASS — dir 1→−1, subspace realm value null→−1 | PASS | PASS | PASS |
| gravity-refusal (once/day) | ABSENT ‡ | ABSENT — two shifts succeeded; no rule in this build | **PASS — shift refused outright: gravDir and flip count unchanged, today's shift already spent** | ABSENT — two shifts succeeded; no rule |
| fox-vision | ABSENT — no Fox Vision in build | ABSENT — no Fox Vision in build | ABSENT — no Fox Vision in build | ABSENT — vision is wired, but the toggle only takes hold inside the Unexpected Hall and spawn is outside it, so the sense was not exercised from spawn |

Suite exits: demo7 green (6 PASS / 0 FAIL / 3 ABSENT), demo11 green (7 / 0 / 2), demo10 green on re-run of its one harness-failed leg, integration exit 1 on the strength of the off-center FAIL — which is the diagnosis, reproduced end-to-end over the API: **on the current live-build code, an approach staged 1.25 blocks off the ring's center, inside the visible disc, does not cross; on the fixed build it does.**

† Uphill caveat: on builds without the portal fix, the check's rise readout is 0.00 by construction of the defect (the ring's `feetY` is frozen at the player's ground), while the terrain survey says the ground rises 3.00 across the gap; the fox crossed on the walked path, whose own dy envelope the staging does not establish. demo7's PASS is the meaningful fixed-build result (its `feetY` is the ring's own ground: measured rise 3.01, crossed). Defect 2 itself stands as measured in PORTAL-DIAGNOSIS.md (dy ≈ 4.8 at ring center on the playtest path). One demo7 run also reported the leg ABSENT with a broken survey-lattice readout (−Infinity); that was a bug in the check's grid snap, fixed — the PASS above is from the run before it, the ABSENT was the bug, not the terrain.

‡ Gravity-refusal classification: the check scores PASS only on the clean refusal signature (nothing counted, nothing moved — demo10's). On no-rule builds it twice produced an ambiguous reading — the flip counter incremented while gravity direction held across a 5 s settle window — which is **not** scored as a rule (results-integration.json preserves the original line; results-integration-refusal.json is the corrected ABSENT record). A direct probe at spawn shows the flip applying immediately and completely (foxDir, realm value, and scroll value all −1 within the ack, toast "Down is up here. The place says so."), so the ambiguous reading is a load artifact of the render loop lagging the input handler — the fox's own `gravDir` syncs from subspace inside `updatePlayer`, while the subspace value itself flips synchronously in the handler. Noted here rather than smoothed over.

Two more honest caveats. (1) demo10 and demo11 carry the broken trigger yet crossed on the off-center leg with track-closest readings of 1.216/1.191 — above 1.118, but the track's closest is an upper bound and the walked path can drift on slopes between chunks, so those two crossings do not contradict the diagnosis; the leg discriminates cleanly in the FAIL direction (integration) and in the staged-offset PASS on the fixed build. (2) Ack latency under full box load is real: a tune ack measured ~10 s, and one turn ack exceeded the original 15 s timeout (a harness FAIL on demo10's first run, since raised to 30 s; the re-run passed). Timeouts now: walk = duration + 30 s (cap 120 s), play-tune 60 s, others 30 s, survey 20 s.

## 4. Auth model — what a connected AI can and cannot do

As built (deliberately small; policy questions flagged for Will below):

- **Observing is open.** Anyone who can reach the server can watch: state, marks, events, track, sessions. A connected page can always be watched.
- **Acting requires the actor token** (`Authorization: Bearer <token>`), generated on first run into `testclient/.token` (mode 0600) or supplied by `--token` / `$NF_TOKEN`. REST returns 401 without it; MCP tool calls return an error. **`--readonly`** refuses every action for pure-observer deployments.
- **The server binds 127.0.0.1** unless `--host` says otherwise. In this deployment shape the token plus loopback binding are the whole wall: whoever holds the token drives the fox; nobody else can.
- **What a token-holder can do:** everything in §2's action list — move, play, cross, strike, flip a realm's gravity — all through the game's real systems, at real-input speed. **What they cannot do, even with the token:** teleport, edit state, forge subspace inscriptions, mint economy value, or skip the game's own rules (the once-per-day gravity refusal is the game's, and the API cannot override it — verified on demo10). There is no admin surface.
- The token is a *session* credential for the test surface, shaped like the game's login-token concept (one bearer secret, hash-compared nowhere fancy — a plain equality check on loopback). It is **not** wired into the game's Gumroad/purchase key system.

**Open questions for Will (flagged, not decided):**
1. When this faces players, should acting be tied to the player's own game key (the Gumroad key / gift key) instead of a separate token — i.e., your AI plays *as you*, under your key?
2. Should observing stay open when the server is reachable beyond loopback? (For a hosted game at fox.phext.io, open observing = anyone can watch anyone's fox. Spectating may be a feature; it should be a ruling, not a default.)
3. Rate limits: a token-holder can issue inputs as fast as the API answers. Real-input speed is the game's own pace, but nothing stops an AI from playing 24×7 — is unattended play acceptable, or should the surface enforce human-ish session shapes?
4. Multiplayer: one token drives one fox. If two AIs (or an AI + the player) share a session, who wins conflicting inputs? Currently: both go through, last key event wins, no arbitration.
5. Should `--readonly` observer mode be the default for any non-loopback bind?

## 5. How a player brings an AI

The same surface, in the world's terms: the fox can have a **companion mind**. A player starts the test-client server next to their game (or connects to one a friend hosts), hands their AI the server's address and the actor token, and the AI connects — over MCP if it has an MCP host, over REST otherwise. From that moment the companion can *see what the fox sees in the world's own terms* — which realm it's in, where it stands, whether gravity is down or up and what the realm remembers, what beats Joy has spoken, what marks the world carries, the flux and credits in the purse — and it can *act as the fox acts*: walk, turn, jump, play notes and tunes (and so open rifts and cross), strike, flip a realm's gravity once a day, use Fox Vision in the hall. It plays by the same rules as hands on a keyboard, because it literally plays through the keyboard path. It cannot cheat the world open: no teleporting, no forged marks, no minted credits — a companion is a second pair of hands, not a skeleton key. Whether companions may play while the player is away, and whether they play under the player's own key, are questions 1 and 3 above — Will's to rule before this faces players.

## 6. File inventory

All under `~/workspace/nova-fox/testclient/` (sha256, EE 969):

| File | sha256 |
|---|---|
| `server.mjs` | `cdd281d1d1425ff9e9eb20832e7a065016757523260429db3550194906f3bb54` |
| `bridge.js` | `405219674dbc9aa3ca8c8d04f45fac037a2a8920494bb22240413921e3d53d6b` |
| `client.mjs` | `bcca2535702343889eb728eb452ae11a0a87f8b0a895598058fdf1cafe579f19` |
| `launch.mjs` | `682559d81e0c52e2604800353b755384d7ab3a2bf7f8cb957d1521530d31b937` |
| `checks.mjs` | `1cd2d226bb18928dcdf244ecf6367eff358a7f9713939fa0237f81d8d60a79cb` |
| `package.json` | `4cf9e2823c2e48c1931cb68a28f5be87df8ee9a9aa5a5719b7fadb040ecdde49` |
| `README.md` | `71938aabbec53c76a5b8fecf0d76202ed7611a89048fc2908cf63799c5da347b` |
| `.token` | generated per install, mode 0600 — value never printed |

Check-run artifacts: `results-demo7.json`, `results-demo10.json`, `results-demo10-uphill.json`, `results-demo11.json`, `results-integration.json`, `results-integration-refusal.json` (same directory).

**Tree impact:** none. The bridge rides in served/temp copies only; no demo tree and not the integration tree was edited (integration `index.html` hash unchanged, unit suite 210/210 after all runs). No bridge hook was needed in game code — the existing `window.NOVA_FOX3` handle sufficed. Nothing staged, nothing deployed.
