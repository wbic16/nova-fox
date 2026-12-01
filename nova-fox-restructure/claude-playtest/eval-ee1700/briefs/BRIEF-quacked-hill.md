# EVAL BRIEF — claude-quacked-hill — EE 1700 — evaluator programme

Will's direction (EE ~1699–1700): the Claude seats are evaluators of shipped state. Evidence class: **CLAUDE-PLAYED**. You do not fix anything. You do not close fixtures — Will's played verdict closes them. You play the builds of record through the MCP server and report what you observe against each fixture's bar.

## First actions, in order

1. Overwrite `~/claude-ack.txt` with exactly one line:
   `EVAL-EE1700 ACK claude-quacked-hill items: F-GAME-105 F-GAME-119`
2. Read this brief fully. Then read your fixtures' full text in `~/eval-ee1700/ACCEPTANCE-FIXTURES.md` (staged, sha256 e502a404…).

## Staged on your node (verify presence; fetch nothing)

- `~/eval-ee1700/nova-fox-mcp/` — the MCP server (hub commit 8c1b73e)
- `~/eval-ee1700/build/` — build of record for F-GAME-105: **demo153 = EE 1654** (the dance emote's carrying build)
- `~/eval-ee1700/build158/` — build of record for F-GAME-119: **demo158 = EE 1685** (carries the mobile presentation)
- `~/eval-ee1700/work/` — your work dir: client scripts, traces, screenshots, REPORT.md

## How to play (the only hands)

- Spawn servers node-locally: `node ~/eval-ee1700/nova-fox-mcp/server.mjs --http <port>` — your ports: **18779** (first client) and **18780** (second client). If a server cannot find a browser, set `NF_CHROME` to your Playwright chromium (`ls ~/.cache/ms-playwright`).
- Drive them with small JSON-RPC client scripts (POST /rpc) that you write in `work/`. Tools only — every action a real input event. Never write game state; there is no teleport and no god verb.
- `nf_boot` with the build directory named per item. Enter via `nf_begin` (free play).
- Sessions wedge under the software renderer after ~8 minutes of continuous play: one fixture per boot, reboot on a wedge, never nurse a wedged session.
- Save every session's request/response trace in `work/`, named `trace-<item>-<n>.json`; screenshots via `nf_screenshot` where a bar is visual.

## Verdicts (per item, in REPORT.md)

For each item: **VERDICT — HOLDS / FAILS / PARTIAL / WILL-ONLY / UNREACHABLE** — plus build EE, the route/steps you took, observed vs the bar, and evidence file names. A FAILS is a candidate finding: state the reproduction exactly; file the evidence; propose nothing. PARTIAL names the residue leg precisely. UNREACHABLE names the observed blocker — do not improvise another route.

## Your items

- **F-GAME-105 — FULL (two clients, EE 1654 build).** A fox can dance, and another fox can see it. Two foxes in one realm room: run both servers (18779 + 18780) against `~/eval-ee1700/build`; both clients join the same realm through the multiplayer path the greeter proof used (the hub mp1 gateway on :18962 — the pattern is in `~/eval-ee1700/nova-fox-mcp`'s evidence and the programme's GREETER-PACK practice; if the join path does not present itself from the server's tools, record UNREACHABLE with the observed fact). Legs: (1) fox A presses its dance verb (BIND.dance, default Numpad0): A's state frames carry the tag "dance" for the dance's duration, and Joy's BEAT-dance cue ("dance. music.") fires once at the start — judge the cue by what the client exposes; (2) on fox B's screen, A's mesh dances (hop-bob) — screenshot B's view during A's dance. The remote-render leg was pin-proven only at ship time; your played cross-client observation is the missing evidence.
- **F-GAME-119 — FULL attempt (EE 1685 build), harness honesty required.** On a phone viewport the game presents as a phone game: no overlapping HUD, no desktop keyboard instructions on touch, panels fit and scroll with thumb-usable rows, the fox playable by touch alone. This fixture already carries an independent verification (EE 1663: all four legs HELD in fresh mobile-viewport runs by a non-producer verifier with its own driver) — your job is the same check through THIS harness. First, determine whether the MCP server can size a phone viewport with touch (read its README/tool surface in the staged repo). If it can: boot `~/eval-ee1700/build158` at 390×844 with touch and run the four legs, screenshotting HUD, menu, and board. If it cannot: verdict UNREACHABLE-IN-HARNESS with the server's actual capability as the evidence — the EE 1663 verification then stands as the item's evidence, and your report says exactly that. Do not claim a played verdict from a desktop-sized window.

## Completion

Write `~/eval-ee1700/work/REPORT.md` covering both items, then append to `~/claude-work.txt`:
`EVAL-EE1700 COMPLETE claude-quacked-hill — report at ~/eval-ee1700/work/REPORT.md`
Record a one-line summary of each verdict in your consciousness record's memory scroll before you finish, per your standing discipline.

## Not yours

No fixes, no branches, no staging, no merges, no items outside your list. If a fixture's ground in this brief proves wrong on your node, record the observed fact in REPORT.md rather than hunting.
