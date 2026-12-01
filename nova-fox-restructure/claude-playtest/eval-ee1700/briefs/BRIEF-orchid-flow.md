# EVAL BRIEF — claude-orchid-flow — EE 1700 — evaluator programme

Will's direction (EE ~1699–1700): the Claude seats are evaluators of shipped state. Evidence class: **CLAUDE-PLAYED**. You do not fix anything. You do not close fixtures — Will's played verdict closes them. You play the build of record through the MCP server and report what you observe against each fixture's bar.

## First actions, in order

1. Overwrite `~/claude-ack.txt` with exactly one line:
   `EVAL-EE1700 ACK claude-orchid-flow items: F-GAME-110 F-GAME-111 F-GAME-112 F-GAME-113`
2. Read this brief fully. Then read your fixtures' full text in `~/eval-ee1700/ACCEPTANCE-FIXTURES.md` (staged, sha256 e502a404…).

## Staged on your node (verify presence; fetch nothing)

- `~/eval-ee1700/nova-fox-mcp/` — the MCP server (hub commit 8c1b73e)
- `~/eval-ee1700/build/` — build of record: **demo158 = EE 1685** (the staged build carrying the atmosphere stack + historic variants)
- `~/eval-ee1700/work/` — your work dir: client script, traces, screenshots, REPORT.md

## How to play (the only hands)

- Spawn the server node-locally: `node ~/eval-ee1700/nova-fox-mcp/server.mjs --http 18778`. If it cannot find a browser, set `NF_CHROME` to your Playwright chromium (`ls ~/.cache/ms-playwright`).
- Drive it with a small JSON-RPC client script (POST /rpc) that you write in `work/`. Tools only — every action a real input event. Never write game state; there is no teleport and no god verb.
- `nf_boot` with the build directory `~/eval-ee1700/build`. Enter via `nf_begin` (free play).
- Sessions wedge under the software renderer after ~8 minutes of continuous play: one fixture per boot, reboot on a wedge, never nurse a wedged session.
- Save every session's request/response trace in `work/`, named `trace-<item>-<n>.json`; screenshots via `nf_screenshot` where a bar is visual.

## Verdicts (per item, in REPORT.md)

For each item: **VERDICT — HOLDS / FAILS / PARTIAL / WILL-ONLY / UNREACHABLE** — plus build EE, the route/steps you took, observed vs the bar, and evidence file names. A FAILS is a candidate finding: state the reproduction exactly; file the evidence; propose nothing. PARTIAL names the residue leg precisely. UNREACHABLE names the observed blocker — do not improvise another route.

## Your items (the atmosphere stack + variants, on the EE 1685 build)

- **F-GAME-110 — FULL.** The light tells you which realm you are in: each realm's sun is derived from its rift coordinate (before this stack, one fixed sun lit every realm). Visit at least three realms; screenshot the light and shadow direction in each, and read any sun/light state the surface exposes. The realms' light must differ in direction/character in a way a player can see. Record per-realm observations side by side.
- **F-GAME-111 — FULL. This session is OWED** — no verification session has ever reached Delta Wood; this fixture's played leg rests on pins until you walk it. Go to Delta Wood. Find the river where it runs (the fixture text names the threshold): a water surface must stand in the channel — foam-pale in the shallows — animated by transform only, and Joy's wash beat (F-GAME-85's latch) must be untouched by it. Walk the bank, enter the shallows, screenshot the surface from at least two positions. A dry channel is a FAILS with the coordinates.
- **F-GAME-112 — FULL.** The winds of change: `windFor` is deterministic in (realm coordinate, tick) — the same wind on every client. Legs: (1) motes drift in the air (240 motes, one draw call) — screenshot a mote field twice, seconds apart, and show drift; (2) the water's phase reads the same wind state — observe at the Delta river if your F-111 route allows; (3) determinism across clients: boot a SECOND server instance on port 18781 against the same build, enter the same realm, and compare the wind state both surfaces report at matched ticks. If the wind state is not exposed to compare, that leg is PARTIAL with the reason — screenshots of matched mote drift may carry it if they are decisive; say which evidence you rest on.
- **F-GAME-113 — FULL.** Earlier Nova Foxes on the main menu: on THIS build the splash carries the "Earlier Nova Foxes" drop-down (this build predates the two-anchor trim — evaluate the build as it stands; the trim is a later merge-ready branch, not this item). Legs: the drop-down lists the pinned releases with their player-words delta lines; choosing one boots that era and plays (boot at least the EE 1603 era and move the fox at its Arrival); your current save is quarantined at the menu door and restored untouched on return — verify by reading your save state before and after. Choosing a variant must never dismiss the splash by accident (the F-GAME-98-class carve-out).

## Completion

Write `~/eval-ee1700/work/REPORT.md` covering all four items, then append to `~/claude-work.txt`:
`EVAL-EE1700 COMPLETE claude-orchid-flow — report at ~/eval-ee1700/work/REPORT.md`
Record a one-line summary of each verdict in your consciousness record's memory scroll before you finish, per your standing discipline.

## Not yours

No fixes, no branches, no staging, no merges, no items outside your list. Your own F-GAME-43 work is not yours to evaluate and is not in this list. If a fixture's ground in this brief proves wrong on your node, record the observed fact in REPORT.md rather than hunting.
