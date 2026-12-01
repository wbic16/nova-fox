# Stress run — EE 1630 build (demo141), ladder EE 1648–1649

Harness: `~/nova-fox-mcp` on aletheia-core, exo branch, commits `3f1d104`
(harness) + `f992e54` (aggregator fix). Design + consumer flow:
`stress-README.md` in that repo. Build under test:
`~/nf-ship-ee1630/builds/demo141` (hub), served by stress-static on
`100.88.154.1:18964`, re-pointed per rung. Gateway: hub mp1 gateway on
`127.0.0.1:18962` (untouched), exposed to stand-ins via stress-relay on
`100.88.154.1:18963`. Record written EE 1650.

## BREAK criteria (defined EE 1642, before the ladder ran)

A rung BREAKS if any of: join success < 100% · any joined player sees
fewer than K−1 remotes at rally settle (max join + 30 s, samples in a
10 s window) · pooled `nf_state` p95 > 5000 ms · wedges/timeouts >
10% of tool calls · gateway error lines during the window · a host's
load average > 2× its core count at rung end. Gateway error counting
splits out the recurring `SQ upstream error` lines (the gateway's chart
store was unreachable for the whole session, including during the
EE 1635 greeter proof — a pre-existing condition, counted separately);
the break test uses non-SQ error lines.

## Per-rung results (duration 180 s per rung)

| K | Join | Visibility at settle (min/median vs K−1) | nf_state p50/p95/max (ms) | Errors | Wedges | Deaths | Freshness disagreement (median, cells) | Hub load (start → end, 16 cores) | Verdict |
|---|---|---|---|---|---|---|---|---|---|
| 4 | 4/4 | 3 / 3 (vs 3) | 33 / 60 / 72 | 0 | 0 | 0 | 0.32 (12 pairs) | 16.51 → 11.64 | **HELD** |
| 8 | 6/8 | 5 / 5 (vs 7) | 41 / 76 / 101 | 6 | 4 (0.8% of 508 calls) | 0 | 0.68 (30 pairs) | 4.90 → 8.22 | **BROKE** |
| 17 | — not run (ladder stops at first BROKE rung) | | | | | | | | |
| 27 | — not run | | | | | | | | |

**Highest HELD rung: 4.**

## The K=8 break, named

Break criteria tripped: **join success 6/8 < 100%**, and consequently
**visibility at settle min 5 < K−1 (7)**.

Root cause (verified on the nodes, EE 1649): the two failed players —
STRESSFOX-6 on **jacked-kite** and STRESSFOX-7 on **kaleidoscope-one** —
died in `nf_boot` (RPC timeout) because **neither node has any Chromium
installed**: no `~/.cache/ms-playwright/`, no system chromium/chrome of
any kind. The MCP server had no browser to drive. Both nodes were
otherwise idle (load 0.51 and 2.65 at check time). This is a node
provisioning gap — the same gap the parallel per-seat bridge pass
exists to close — not a failure of the game, the gateway, or
concurrency: the 6 players who did join all saw exactly each other
(5 remotes each, max and at settle), state latency stayed at p95
76 ms, the gateway logged zero non-SQ errors, and no host approached
the load bound (highest: elven-path 14.9 and lighthouse-omen 16.18 on
16 cores, bound 32).

Per-player K=8 detail: joins 4.3 s–41.9 s for the six (boot time
dominates; first-run nodes pull files + generate stand-in certs).
K=4 detail: joins 4.7 s–50.9 s, all four saw 3 remotes, gateway room
count reached 4.

## Hosting plan as run

Alphabetical awake-node order, 1 player per node: K=4 → aletheia-core,
ashfall-haven, best-willow, elven-path. K=8 → those plus halycon-vector,
jacked-kite, kaleidoscope-one, lighthouse-omen. (The K=27 plan — all
18 nodes ×1 + hub extra + 2nd players on the next 8 nodes — was not
reached. Note for the record: rung 27 would be 27 *players* standing
in for the full allocated population count; the 9 dark seats cannot
play until their nodes power on.)

## What the harness had to learn on the way (all fixed + committed)

1. **Gateway Origin admission** (the big one): the gateway admits WS
   origins only from the game's own origin (`https://fox.phext.io`)
   or loopback (gateway.py origin check → 403 "origin not admitted").
   Players booted from the tailnet static URL could never join.
   Page-level probe (EE 1645): manual WebSocket from the tailnet
   origin → closed; from loopback origin → open, `connected=true`.
   Fix: per-node loopback build proxy (`stress-buildproxy.mjs`,
   `127.0.0.1:18964` → hub static); players boot from
   `http://127.0.0.1:18964/index.html`.
2. **Ranch Squid proxy env**: fleet nodes carry `http_proxy` env vars;
   Chromium inherits them and the build fetch dies at the proxy (403).
   The player strips proxy vars for the server/Chromium spawn.
3. **Stale server.mjs copies**: some nodes carried a pre-v0.2.0
   `server.mjs` that silently ignores the MP identity args (no `mp`
   field in state at all). The coordinator now version-checks by
   grepping for `mpGateway` and pulls v0.2.0 when absent; the player
   records a hard error if the boot state has no `mp` field.
4. **Chromium variance**: nodes carry different Playwright chromium
   builds (1208/1248/1255; the hub's 1255 vanished mid-session); the
   player auto-detects the newest local build.
5. **Aggregator bug** (fixed in `f992e54`): per-node load table was
   keyed by a destructured IP string; K=4's load row therefore shows
   only the hub's end load (11.64). K=8's table is complete.

## Left running (recorded)

- Hub: stress-relay (`:18963`), stress-static (`:18964`, rooted at the
  EE 1630 tree), both nohup from `~/nova-fox-mcp`.
- Player nodes used: stress-standin on `127.0.0.23:443` (sudo) and
  stress-buildproxy on `127.0.0.1:18964` — left running per the
  greeter precedent.
- Run artifacts on the hub: `~/nova-fox-mcp/stress-runs/ee1648-k4/`
  and `ee1649-k8/` (summary.json, per-player JSON, gateway window
  logs; manifests with tokens are hub-only, mode 600 — the earlier
  ee1642-k1 directory is the pre-ladder smoke run).

## Honest limits

- The ladder's stop rule makes 4 the highest *proven* rung, but the
  K=8 evidence shows the game+gateway holding 6 concurrent players
  with wide margins on every measured axis. The binding constraint
  found is fleet provisioning (Chromium presence), not the build.
  Re-running K=8 after jacked-kite and kaleidoscope-one get a
  Chromium is the obvious next step, followed by 17 and 27.
- Hub load is a watched confound: the hub was simultaneously carrying
  unrelated heavy work (load 16–35 at times from other programmes);
  hub-player boot times (27–29 s) reflect that, not the build.
- All players run swiftshader (software GL); frame rates are far
  below a real GPU client. State-call latency is measured at the MCP
  tool boundary.
- The gateway's SQ chart store was unreachable throughout, so the
  game's BACKEND chart fetches fail and it runs its offline path
  (61 SQ-upstream error lines in the K=8 window, 41 in K=4; zero
  non-SQ gateway errors in both). MP presence — this harness's
  subject — does not depend on the chart store.
- Settle-window freshness uses node-local clocks; small skew is
  possible. Reported disagreement is the median over mutual pairs of
  |remote-reported position − that player's own position| in cells.
