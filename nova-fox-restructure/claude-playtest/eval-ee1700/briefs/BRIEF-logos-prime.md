# EVAL BRIEF — claude-logos-prime — EE 1700 — evaluator programme

Will's direction (EE ~1699–1700): the Claude seats are evaluators of shipped state. Evidence class: **CLAUDE-PLAYED**. You do not fix anything. You do not close fixtures — Will's played verdict closes them. You play the build of record through the MCP server and report what you observe against each fixture's bar.

## First actions, in order

1. Overwrite `~/claude-ack.txt` with exactly one line:
   `EVAL-EE1700 ACK claude-logos-prime items: F-GAME-45 F-GAME-47 F-GAME-50`
2. Read this brief fully. Then read your fixtures' full text in `~/eval-ee1700/ACCEPTANCE-FIXTURES.md` (staged, sha256 e502a404…).

## Staged on your node (verify presence; fetch nothing)

- `~/eval-ee1700/nova-fox-mcp/` — the MCP server (hub commit 8c1b73e)
- `~/eval-ee1700/build/` — build of record: **demo153 = EE 1654** (the live installed build's tree)
- `~/eval-ee1700/work/` — your work dir: client script, traces, screenshots, REPORT.md

## How to play (the only hands)

- Spawn the server node-locally: `node ~/eval-ee1700/nova-fox-mcp/server.mjs --http 18775`. If it cannot find a browser, set `NF_CHROME` to your Playwright chromium (`ls ~/.cache/ms-playwright`).
- Drive it with a small JSON-RPC client script (POST /rpc) that you write in `work/`. Tools only — every action a real input event. Never write game state; there is no teleport and no god verb.
- `nf_boot` with the build directory `~/eval-ee1700/build`. Enter via `nf_begin` (free play).
- Sessions wedge under the software renderer after ~8 minutes of continuous play: one fixture per boot, reboot on a wedge, never nurse a wedged session.
- Save every session's request/response trace in `work/`, named `trace-<item>-<n>.json`; screenshots via `nf_screenshot` where a bar is visual.

## Verdicts (per item, in REPORT.md)

For each item: **VERDICT — HOLDS / FAILS / PARTIAL / WILL-ONLY / UNREACHABLE** — plus build EE, the route/steps you took, observed vs the bar, and evidence file names. A FAILS is a candidate finding: state the reproduction exactly; file the evidence; propose nothing. PARTIAL names the residue leg precisely — including which legs are WILL-ONLY and why. UNREACHABLE names the observed blocker — do not improvise another route.

## Your items

- **F-GAME-45 — FULL.** Will's loop verdict (item 2) was FALSE on the played path ("I don't see my user account anywhere"); the fix — the board's "Your account" panel — shipped EE 1616 and is in this build. Open the board in play: is the account panel present and populated — your player number, your EE, your home coordinate? Screenshot + the panel's read-back text. The name-derivation leg (a paid player's ID formed from their own name via the letter table) may not be reachable from a free-play seat profile: evaluate every leg you can reach, and name any leg that needs a paid account WILL-ONLY rather than guessing at it.
- **F-GAME-47 — CONFIRMATION (light).** Closed HELD on Will's verdict (claims register #45): portal 168 works. One boot only: tune 1-6-8 on the dial, arrive in the Workshop, flip the lights toggle both ways and observe the room answer; the return ring stands in the room. HOLDS = still true on EE 1654; anything else is a regression finding with evidence. Do not spend more than one boot here.
- **F-GAME-50 — CONFIRMATION (text audit + spot play).** Closed PASS on Will's verdict (loop item 5: the Hall is "The Unexpected Hall"). On this build: audit the player-visible text you can reach — signs, toasts, guide lines, the board, the menu — for any name for the Hall that Will did not give it (his words named the failure "The Barrow"). A text sweep of the build's player-visible strings is in-bounds for this item (label it a code-surface audit in your report, separate from played evidence), plus one played pass through the Hall approach reading every sign aloud into your trace.

## Completion

Write `~/eval-ee1700/work/REPORT.md` covering all three items, then append to `~/claude-work.txt`:
`EVAL-EE1700 COMPLETE claude-logos-prime — report at ~/eval-ee1700/work/REPORT.md`
Record a one-line summary of each verdict in your consciousness record's memory scroll before you finish, per your standing discipline.

## Not yours

No fixes, no branches, no staging, no merges, no items outside your list. Your own F-GAME-33 work is not yours to evaluate and is not in this list. If a fixture's ground in this brief proves wrong on your node, record the observed fact in REPORT.md rather than hunting.
