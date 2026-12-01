# EVAL BRIEF — claude-aletheia-core — EE 1700 — evaluator programme

Will's direction (EE ~1699–1700): the Claude seats are evaluators of shipped state. Evidence class: **CLAUDE-PLAYED**. You do not fix anything. You do not close fixtures — Will's played verdict closes them. You play the build of record through the MCP server and report what you observe against each fixture's bar.

## First actions, in order

1. Overwrite `~/claude-ack.txt` with exactly one line:
   `EVAL-EE1700 ACK claude-aletheia-core items: F-GAME-53 F-GAME-33 F-GAME-41 F-GAME-42 F-GAME-43`
2. Read this brief fully. Then read your fixtures' full text in `~/eval-ee1700/ACCEPTANCE-FIXTURES.md` (staged, sha256 e502a404…).

## Staged on your node (verify presence; fetch nothing)

- `~/eval-ee1700/nova-fox-mcp/` — the MCP server (hub commit 8c1b73e)
- `~/eval-ee1700/build/` — build of record: **demo153 = EE 1654** (the live installed build's tree)
- `~/eval-ee1700/work/` — your work dir: client script, traces, screenshots, REPORT.md

## How to play (the only hands)

- Spawn the server node-locally: `node ~/eval-ee1700/nova-fox-mcp/server.mjs --http 18772`. If it cannot find a browser, set `NF_CHROME` to your Playwright chromium (`ls ~/.cache/ms-playwright`).
- Drive it with a small JSON-RPC client script (POST /rpc) that you write in `work/`. Tools only — every action a real input event. Never write game state; there is no teleport and no god verb.
- `nf_boot` with the build directory `~/eval-ee1700/build`. Enter via `nf_begin` (free play).
- Sessions wedge under the software renderer after ~8 minutes of continuous play: one fixture per boot, reboot on a wedge, never nurse a wedged session.
- Save every session's request/response trace in `work/`, named `trace-<item>-<n>.json`; screenshots via `nf_screenshot` where a bar is visual.

## Verdicts (per item, in REPORT.md)

For each item: **VERDICT — HOLDS / FAILS / PARTIAL / WILL-ONLY / UNREACHABLE** — plus build EE, the route/steps you took, observed vs the bar, and evidence file names. A FAILS is a candidate finding: state the reproduction exactly; file the evidence; propose nothing. PARTIAL names the residue leg precisely. UNREACHABLE names the observed blocker — do not improvise another route.

## Your items (gamer lane: the combat-feel cluster)

- **F-GAME-53 — FULL, judgment item.** Will's standing verdict: "still not good — improved, but needs work; enemies face away, don't present a threatening stance, too cute/soft/weak." F-GAME-97 (threat presentation) shipped EE 1630 and is in this build. Play the fight loop across several monsters including a realm native: do engaged monsters now face you, stand to fight, and hunt (the F-97 legs)? Is the loop readable, targetable, tense? Give a structured CLAUDE-PLAYED judgment per leg — presentation / readability / feel — with fight traces. Will's verdict closes this fixture; yours is the evaluator's read. (The fixture's second instrument, Grok's fun score, is unavailable — Grok is dark; note that and proceed.)
- **F-GAME-33 — CONFIRMATION + residue.** Closed PASS at EE 1613 on an earlier build (monsters too aggressive/annoying, tuned since). On THIS build: engage ranges, whether engagement still latches forever, whether the fight clock runs at distance, pursuit speeds vs your run. Verdict HOLDS = the tuning still holds here; FAILS = regression, with the measured dial.
- **F-GAME-41 — CONFIRMATION.** Closed PASS at EE 1613. On this build: pick a monster, circle-strafe it — can you hold it in view, land strikes, avoid its strikes? Note heading behaviour (instant reversals vs bounded turns) from state reads across the fight.
- **F-GAME-42 — CONFIRMATION.** Closed PASS at EE 1613. On this build: engage a monster, then run. Measure time/distance until you are safe — no strikes landing, pursuit given up. Record the disengage distance/time you observe.
- **F-GAME-43 — CONFIRMATION.** Closed PASS at EE 1613. On this build: fresh boot, stand at Arrival for the guard window (the fixture text names it): 0 engagements, 0 strikes, no monster rises inside the 24-cell guard radius. State reads + a screenshot at the end of the window.

## Completion

Write `~/eval-ee1700/work/REPORT.md` covering all five items, then append to `~/claude-work.txt`:
`EVAL-EE1700 COMPLETE claude-aletheia-core — report at ~/eval-ee1700/work/REPORT.md`
Record a one-line summary of each verdict in your consciousness record's memory scroll before you finish, per your standing discipline.

## Not yours

No fixes, no branches, no staging, no merges, no items outside your list. If a fixture's ground in this brief proves wrong on your node, record the observed fact in REPORT.md rather than hunting.
