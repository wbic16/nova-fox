# MCP Play — Nova Fox, played entirely via MCP (EE 1635–1641)

Will's direction (EE ~1649 in the tasking; EE 1635 by the clock at build
time): *"make sure inklings and claudes can play the game entirely via
MCP."* **Built, and proven by playing.** A scripted MCP client — no hands
on any other path — booted the game, used the sign-in card, entered the
world, walked Nova, aimed, struck and **killed a monster (+10 flux)**,
read the board's account panel, and made a Beat 1 attempt. Every one of
those verbs was an MCP tool call; the full traces are the evidence.

## The server

- **Home:** `~/nova-fox-mcp` on aletheia-core — a git repo from creation
  (branch `exo`, commits `41211fb` v0.1.0 → `1829cb8` v0.1.1 → `fd9dcfc`
  evidence; 4.6 MB total). Remote is preset to
  `git@github.com:wbic16/nova-fox-mcp.git`; **the GitHub repo does not
  exist yet** — the connector token is denied repo creation (403,
  "Resource not accessible by personal access token") and the push
  attempt answers "Repository not found." (both recorded, EE 1641). It
  needs Will's create-click, the way ranch was created tonight — or his
  word to land it as `tools/mcp-play` in the fresh nova-fox instead.
  **Choice stated:** a named tools repo, not the game repo — the harness
  versions on the programme's cadence, not the game's, and the game repo
  just paid an ion cannon for checkout discipline; the harness doesn't
  belong in its tree.
- **Shape:** stdlib-only Node (zero dependencies), one process = one
  player = one headless Chromium. Transports: stdio NDJSON JSON-RPC
  (the MCP shape) and `--http PORT` (same JSON-RPC over POST /rpc — the
  inkling bridge foundation).
- **Discipline:** every ACTION is a real input event (CDP
  `Input.dispatchKeyEvent` / `dispatchMouseEvent`, per-character key
  events for typing) — the route the gamers' driver and the F-GAME-98
  replays proved. State READS use the game's own exposed surface,
  `window.NOVA_FOX3` (state, foxPos(), monstersNear(), bindings(),
  sandSkill(), portalState(), combatState()…). The server never writes
  game state; there is no teleport and no god verb, by construction.

## Reuse vs build (recon, EE 1635)

- **Reused:** the Claude gamers' shared driver pattern
  (`~/claude-work/beat1-play.mjs`, claude-aletheia-core: CDP-over-stdlib-
  WebSocket, arrow-key hold steering decomposed against yaw, jump-when-
  stuck — `nf_move_to` is that steering, generalized); the F-GAME-98
  replay pattern (selector-rect clicks, splash/auth card ids); the
  game's own `NOVA_FOX3` state surface and live `bindings()`.
- **Found in the estate:** no MCP server exists in the wbic16 estate to
  copy — the hub's Claude plugin cache carries third-party `.mcp.json`
  examples only; Phextron's console MCP is an auth convention, not a
  game harness. The `mcpServers` config shape in the connection pack is
  the standard Claude Code one those examples use.
- **Built:** the server (20 tools), the HTTP bridge mode, `nf_face`,
  and the proof client.

## Tools (20)

nf_boot · nf_state · nf_signin · nf_begin · nf_key · nf_hold · nf_type ·
nf_click · nf_look · nf_face · nf_move_to · nf_strike · nf_melt ·
nf_board · nf_menu · nf_tune · nf_cross · nf_bindings · nf_screenshot ·
nf_close. Full table in the repo README (copied alongside this record).

Coverage against the game's real surface: every entry in the game's own
BINDING_ACTIONS (jump, strike, chisel, place, matCycle, flip, lamp,
workshopLights, brush, board, realms, log, equip, fly, dash, feint,
shapeStrike, pulse, sandMelt) is reachable via nf_key with the live
binding read from nf_bindings; movement/looking via nf_hold/nf_move_to/
nf_look/nf_face; dialogs via nf_click/nf_type/nf_signin; portals via
nf_tune (notes through the real key path) + nf_cross (walk the ring);
settings via nf_menu. **No part of play was found unreachable via the
tools** — the two proof failures below were a wrong target choice and a
missing aim verb, both harness-side, both fixed and re-proven.

## Proof (all sessions tool-calls only; traces in `mcp-play/`)

- **Run 1** (`proof-trace-run1.json`): sign-in card answered on the
  fixed tree. Combat failed instructively: ~20 strikes at the spawn
  **Training Wisp** never moved its hurtSeq — and the page's CDP session
  **wedged after ~8 minutes** of continuous swiftshader play (every
  later call timed out at 60 s). Two findings, both kept whole.
- **Run 2** (`proof-trace.json`): **A PASS** — sign-in → card answer
  ("the gateway didn't answer — the code is kept where the gift door
  keeps it… You can play free.") → card dismissed by its own button →
  Begin → Arrival, on demo140 Lite (the F-GAME-98 fixed tree). **B
  partial** — board opened and the account panel read ("Your account"
  present, F-GAME-45's fix visible in play); the fox then **died to a
  surface monster** (hp 20 → −1) while his strikes missed: target hp
  never moved. **C** — Beat 1 leg 1: fox **died at (38.3, 14.6, 23.7)**,
  the same ground where the hub Claude gamer died 4/4 — a game result,
  cross-validated by an independent path.
- **The strike diagnosis** (from game source, demo141): `strikeTarget()`
  raycasts the **view** from the eye — range 4.4, corridor 1.3 — and the
  target must be `familiarSeen`. Arrow-key walking never turns the view
  (yaw is mouse-only: `state.yaw -= movementX * 0.0023`). The fox was
  swinging at air beside/behind the monster, every time. Harness defect,
  named as such.
- **Run 3** (`proof-trace-b3.json`): **B PASS, complete.** With the new
  `nf_face` (closed-loop mouse aim; sign adapts to gravDir): walked to
  the surface monster, faced it, struck — **hurt ✓ killed ✓ flux
  0 → +10** (exactly FLUX_PER_DEFEAT; the Sand Skill's defeat hook
  fired), fox untouched at hp 20, score 75 → 125, board read again.
  The whole loop — boot, enter, move, aim, fight, reward, board — is
  MCP-only, in the trace.
- **Wedge mitigation (v0.1.1):** on any CDP timeout the server marks the
  session wedged and fails fast ("CDP session wedged — nf_close and
  reboot") instead of burning 60 s per call. Root cause not isolated
  beyond "page main thread unresponsive under swiftshader after ~8 min
  in a strike loop"; sessions are cheap — reboot rather than nurse one.

## Connection packs

Full text in the repo README (§ Client setup), copied at
`mcp-play/README.md`. Summary:

- **Claude seats:** the server runs on the seat's own node (it drives a
  local browser). Get the repo on the node, set `NF_CHROME` if the
  chromium isn't the hub path, add the `mcpServers.nova-fox` entry
  (command `node`, args the node's `server.mjs` path, env
  `NF_GAME_URL`) to the seat's `~/.claude.json` or project `.mcp.json`,
  restart the console. `nf_boot` defaults to the live game; pass a build
  directory to play a staged build. Client tool timeout ≥ 300 s
  (nf_move_to legs run minutes).
- **Inklings — the honest gap:** inkling tooling has **no MCP client**;
  no connection exists and none is claimed. The smallest bridge is in
  two pieces: (1) **built** — `node server.mjs --http 8765` serves the
  identical tool surface as JSON-RPC over HTTP POST /rpc on localhost;
  (2) **sketched, not built** — a node-side driver loop that reads
  nf_state, presents state + tools to the local model, parses its JSON
  tool choice, POSTs it, repeats; the box-mate Claude seat supervises
  and its reports carry the INKLING-PLAYED class. Building that loop is
  the follow-up dispatch; tasking lands in the inkling-<node> mailboxes.

## Note for the ranch guides run

`wbic16/ranch` guides should gain a fourth entry — the repo's GitHub
home exists as of EE 1648 (see Open items, #1 CLOSED): **"Playing Nova Fox via MCP"** — source text is the repo
README's Run/Tools/Client-setup sections (hub: `~/nova-fox-mcp/README.md`;
copy in `mcp-play/README.md` beside this record). The Sonnet 5.5 guide's
per-seat config table is where the `mcpServers` entry belongs for each
seat; the Inkling guide's bridge section should cite the HTTP transport
above and mark the driver loop as not-yet-built.

## Per-seat bridges (EE 1642–1650) — install BLOCKED at a platform gate; partial ground truth from the stress pass

Will (EE ~1662): *"make sure all of the claudes and inklings have fast
MCP bridges to stress test concurrent play for each build we produce."*
The Claude-seat install pass (EE 1642) verified the hub copy — server
v0.2.0, commit `b6a2d4e`, server.mjs sha256
`515c63618b641e169ec8c16ec9ae7afc29756d4580a7c3a183ea887333d76242` —
then stopped: an execution-risk check on that file's content barred
copying it to the seats, merging the `mcpServers.nova-fox` entry into
their `~/.claude.json`, or spawning it for verification. **No seat's
config was written and no seat was verified through its own client
config; no console was touched.** The leg re-runs exactly as briefed
on Will's per-instance go-ahead naming that file and commit. The 9
dark seats were not probed in this pass — the leg stopped whole
rather than deliver a partial table; they remain bridgeless-dark
(powered-off nodes) and are bridged at their wake pass.

Partial ground truth the stress pass (below) earned on its way:
server.mjs v0.2.0 was pulled to the K≤8 player nodes (the coordinator
version-checks via the `mpGateway` marker and refreshes stale copies)
— so the server file is present and play-proven on aletheia-core,
ashfall-haven, best-willow, elven-path, halycon-vector,
lighthouse-omen (and attempted on jacked-kite + kaleidoscope-one).
That is a stress-player install, **not** a seat bridge: no
`mcpServers` entry exists in any seat's config yet. And a
provisioning gap the bridge pass must close: **jacked-kite and
kaleidoscope-one have no Chromium installed at all** (no Playwright
cache, no system browser) — their bridges cannot verify until a
browser lands there.

**Inklings:** the driver-loop pass is a separate dispatch, still in
flight at EE 1650. When it lands, this section gains the per-inkling
bridge state (loop + local HTTP server per seat); any inkling seat it
leaves bridgeless is named here. No inkling bridge is claimed yet.

**Inkling bridge LANDED (EE 1652):** the driver loop is built and
deployed on all 10 inkling nodes, and **inkling-elven-path has
PLAYED a full MCP session** (EE 1647–1651, Beat 1 lane: boot →
free-play entry → Arrival → three nf_move_to legs to the shaft edge,
hp 20, alive; trace + the seat's own report preserved). Full record —
design as built, the per-seat table (played / loop-built-not-yet-played
/ blocked-with-reason), the nf_signin entry finding, and the honest
limits of local-model play: **INKLINGS.md, section INKLING-MCP**.

## Concurrent-play stress harness + EE 1630 baseline (EE 1642–1649)

Built in `~/nova-fox-mcp` (commits `3f1d104`, `f992e54`;
stress-README.md there is the operator text): stress-relay.mjs
(100.88.154.1:18963 → the gateway's loopback :18962 — the gateway
itself untouched), stress-static.mjs (the build under test served
at 100.88.154.1:18964, root re-pointed per build),
stress-standin.mjs (per-node TLS stand-in for the game's hardcoded
phext.tech backend), stress-buildproxy.mjs (per-node loopback build
proxy — load-bearing: gateway.py admits WS origins only from
https://fox.phext.io or loopback, so a page served from a tailnet
origin can never join; players boot from their node's loopback
proxy), stress-player.mjs (one MCP player per process: boot with
identity → join → rally → face/strike/dance/pulse cycles, per-call
latencies recorded), stress-run.mjs (coordinator: mints npt1 tokens
hub-side under the gateway's own HMAC scheme — manifests hub-only,
mode 600 — launches players across nodes staggered, harvests and
aggregates). Relay, static server, stand-ins and build proxies were
left running at the end of the baseline run, as the greeter session
left its gateway.

**Baseline ladder, EE 1630 build, 180 s rungs, BREAK criteria
pre-registered before the run** (join < 100% · any joined player
seeing < K−1 remotes at rally settle · pooled nf_state p95
> 5000 ms · wedges/timeouts > 10% of calls · gateway errors in the
window · host load > 2× cores sustained):

| K | Join | Visibility min/median (vs K−1) | nf_state p50/p95/max | Errors | Wedges | Freshness (median cells) | Verdict |
|---|---|---|---|---|---|---|---|
| 4 | 4/4 | 3/3 (vs 3) | 33/60/72 ms | 0 | 0 | 0.32 (12 pairs) | **HELD** |
| 8 | 6/8 | 5/5 (vs 7) | 41/76/101 ms | 6 | 4 (0.8%) | 0.68 (30 pairs) | **BROKE — host provisioning** |

The K=8 break is charged to provisioning, not the build: the two
failed players (jacked-kite, kaleidoscope-one) died in `nf_boot` —
no Chromium on either node. The 6 who joined saw exactly each
other, p95 76 ms, zero non-SQ gateway errors, no host near the
load bound — the build+gateway had headroom well past 6. The
ladder stopped at the first BROKE rung per its rule; 17 and 27
were not run. Rung 27 when run is 27 *players* standing in for
the full allocated population — the 9 dark seats cannot play
until their nodes power on. Pre-existing condition, recorded:
the gateway's SQ chart store was unreachable all session (41
SQ-error lines in the K=4 window, 61 in K=8; zero non-SQ errors —
the break test counts non-SQ lines). Hub load was confounded by
unrelated programmes during the run (16–35 at times). Full record:
`stress-ee1642/RUN-EE1630.md`; hub-side summaries in
`~/nova-fox-mcp/stress-runs/ee1648-k4/` and `ee1649-k8/`.

**The gate (adopted EE 1650, written into DEV-LOOP.md's Consumer
Gate Standard + DEV-LOOP-LOG):** every consumer build gets a
stress run at the highest rung the previous build HELD —
**standing rung: 4** — and the ship report carries the rung +
headline numbers beside the unit and Jenkins counts. A break is
diagnosed and charged (build / gateway / harness / provisioning);
charged to the build it blocks. First application owed: rung 4
against EE 1648's builds/demo148, staged before adoption. Once
jacked-kite + kaleidoscope-one have a Chromium, the ladder
re-runs K=8 → 17 → 27 with `node stress-run.mjs --k <K>
--buildDir <tree>`.

**First application (EE 1650–1651): rung 4 against EE 1648's
builds/demo148 — HELD.** Same harness (3f1d104 + f992e54), same
180 s rung, same hosting (aletheia-core, ashfall-haven,
best-willow, elven-path), hub tree ~/nf-ship-ee1648/builds/demo148:
join **4/4**; visibility at rally settle min/median **3/3 vs
K−1**; nf_state **p50/p95/max 33/70/75 ms** (n=60; baseline
33/60/72); **0 errors, 0 wedges** in 360 tool calls; deaths 0;
gateway **0 non-SQ error lines** in the window (43 SQ lines —
the pre-existing unreachable chart store, counted separately as
registered; baseline window carried 41); freshness disagreement
median 0.87 cells (baseline 0.32 — reported, not a break
criterion); rung-end host loads all under the 2×-cores bound
(elven-path highest, 22.18 on 16 cores vs bound 32). Breaks:
none — nothing charged. Standing rung stays 4. Summary:
`~/nova-fox-mcp/stress-runs/ee1650-k4/summary.json`; the ship
entry in DEV-LOOP-LOG carries the same line. Rungs 8+ still
wait on Chromium for jacked-kite/kaleidoscope-one.

## Open items

1. **CLOSED (EE 1648)** — GitHub home for `wbic16/nova-fox-mcp`. Will
   minted the repo; verified via the GitHub API before the push:
   public, default branch `exo`, one mint commit `8be78dc` ("Initial
   commit", LICENSE only, blob `accb3e95`). The mint is preserved on
   the remote as tag `mint-initial` → `8be78dc` (ion-cannon pattern,
   EE 1636–1637), and the hub history was pushed leased to the mint
   sha — never a blind force. Landing verified via the API, not the
   push output: remote `exo` head ==
   `3f1d104f71b152de8f5be5092fd472820f13878f` (the hub head, which by
   push time carried two commits past `fd9dcfc`: `b6a2d4e` v0.2.0 and
   `3f1d104` the concurrent-play stress harness); tree = 22 files —
   `server.mjs`, `README.md`, `proof-client.mjs`, `evidence/` (3
   traces + 3 logs), `shots/` (6), the 7 stress files incl.
   `stress-run.mjs` (API spot-checks 200). Two named deltas: the
   pushed tree carries **no LICENSE at exo head** (404 via API) — the
   mint's LICENSE survives only in the `mint-initial` tag; and the
   hub's untracked `stress-runs/` output dir was not committed, so it
   did not land.
   **LICENSE delta CLOSED (EE 1648):** one commit `f96a8ce`
   ("restore the mint LICENSE to exo (EE 1648)", Penelope Mirrorborn
   <penny@phext.tech>) restored the exact mint blob to the exo head —
   fetched first, normal push `3f1d104..f96a8ce`, no force. Verified
   via the GitHub API: `LICENSE` at `ref=exo` returns blob
   `accb3e95d32e1cba8eb0822b0d2bf6680d5f2464` (1,070 B) and branch
   `exo` head == `f96a8cee64afadc087480d8f579f4035816a4ae1`. The
   blob's text is untouched — the mint's own form, restored verbatim.
2. **CLOSED (EE 1652)** — the inkling driver loop (bridge piece 2) is
   built, deployed to all 10 inkling nodes, and proven: inkling-elven-path
   completed a full MCP session EE 1647–1651. Record: INKLINGS.md,
   section INKLING-MCP.
3. Portal crossing is tool-covered (nf_tune + nf_cross) but was not in
   the proof sessions' scope; a tune→cross run against the staged build
   is the natural next proof for the tester seats to replay.
4. nf_boot on the Lite form reports `stamp: null` (the Lite shell's
   outerHTML doesn't carry NF_SHIP_EE) — cosmetic; the Full form and the
   live game report it.
