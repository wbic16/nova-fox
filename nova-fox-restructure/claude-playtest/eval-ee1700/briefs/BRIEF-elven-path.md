# EVAL BRIEF — claude-elven-path — EE 1700 — evaluator programme

Will's direction (EE ~1699–1700): the Claude seats are evaluators of shipped state. Evidence class: **CLAUDE-PLAYED**. You do not fix anything. You do not close fixtures — Will's played verdict closes them. You play the build of record through the MCP server and report what you observe against each fixture's bar.

## First actions, in order

1. Overwrite `~/claude-ack.txt` with exactly one line:
   `EVAL-EE1700 ACK claude-elven-path items: F-GAME-44 F-GAME-52 F-GAME-98 F-GAME-60 CAND-TEL-1648-1 CAND-TEL-1648-2`
2. Read this brief fully. Then read your fixtures' full text in `~/eval-ee1700/ACCEPTANCE-FIXTURES.md` (staged, sha256 e502a404…).

## Staged on your node (verify presence; fetch nothing)

- `~/eval-ee1700/nova-fox-mcp/` — the MCP server (hub commit 8c1b73e)
- `~/eval-ee1700/build/` — build of record: **demo153 = EE 1654** (the live installed build's tree)
- `~/eval-ee1700/work/` — your work dir: client script, traces, screenshots, REPORT.md

## How to play (the only hands)

- Spawn the server node-locally: `node ~/eval-ee1700/nova-fox-mcp/server.mjs --http 18771`. If it cannot find a browser, set `NF_CHROME` to your Playwright chromium (`ls ~/.cache/ms-playwright`).
- Drive it with a small JSON-RPC client script (POST /rpc) that you write in `work/`. Tools only — every action a real input event. Never write game state; there is no teleport and no god verb.
- `nf_boot` with the build directory `~/eval-ee1700/build`. Enter via `nf_begin` (free play) unless a fixture is about the sign-in card itself.
- Sessions wedge under the software renderer after ~8 minutes of continuous play: one fixture per boot, reboot on a wedge, never nurse a wedged session.
- Save every session's request/response trace in `work/`, named `trace-<item>-<n>.json`; screenshots via `nf_screenshot` where a bar is visual.

## Verdicts (per item, in REPORT.md)

For each item: **VERDICT — HOLDS / FAILS / PARTIAL / WILL-ONLY / UNREACHABLE** — plus build EE, the route/steps you took, observed vs the bar, and evidence file names. A FAILS is a candidate finding: state the reproduction exactly; file the evidence; propose nothing. PARTIAL names the residue leg precisely. UNREACHABLE names the observed blocker — do not improvise another route.

## Your items (tester charter: replay-verification)

- **F-GAME-44 — FULL.** Will's loop verdict (item 1) was PARTIAL: "mostly fixed, but I still get notices every now and then." Evaluate the residue: in ordinary combat, does damage ever arrive from a monster not on your level or not in front of you? Get monsters to closest approach: confirm the 1-cell minimum separation holds, a monster at closest approach in front is visible and strikeable, and no point-blank dead zone exists. Any phantom hit: record monster kind, position vs fox, facing, level — that is the residue, exactly.
- **F-GAME-52 — FULL.** Will's verdict was that portals feel tacked on; Slice 1 (per-realm arrival lines, no Morse lesson at crossings) shipped EE 1648 in this build. Cross at least two portals/rifts: each crossing must land you in the destination realm's own identity — terrain, palette, population — not the origin re-skinned, and the destination must be the one the portal names. Record arrival lines observed.
- **F-GAME-98 — FULL.** The license-key dialog: (1) click INTO the key field — the dialog must stay open, field focused; (2) type a deliberately bogus key and submit — the submission must reach the gateway's key path and the dialog must show the gateway's reject answer, not vanish; (3) measure the dialog's center against the viewport center on both axes. All three legs, with a screenshot.
- **F-GAME-60 — FULL, time-boxed.** Enter the Hall by the entrance shaft, defeat the guardian, then leave by EACH designed exit in turn: climb out on foot through the shaft; port out. Never-stuck is the bar. If the boss fight itself blocks you across 3 boots, report PARTIAL with the fight state you reached — do not burn the whole session on it.
- **CAND-TEL-1648-1 — REPLAY.** Telemetry candidate: a surface monster recorded entity-solid at (38.2, 15.6, 26.9) in Nova, path descending (16,25)→(16,22)→(17,18)→(18,15)→(18,12). Replay the Beat 1 shaft approach; watch monsters near (38, ~15, 24–27) through `nf_state`/`monstersNear` over time. Does any monster sit inside solid geometry, or reproduce the recorded spot/path? Verdict: CONFIRMED (reproduced — candidate becomes a finding, evidence filed) or NOT-REPRODUCED (with what you observed instead).
- **CAND-TEL-1648-2 — REPLAY.** Death cluster: 3 deaths on the line z=23.7 at (38.3, 14), (38.3, 14.4), (42.2, 15). Run the shaft approach up to 4 times; record each run's outcome and, on any death, the fox's death coordinates and what killed it as far as state shows. Same verdict shape: CONFIRMED or NOT-REPRODUCED, per-run evidence.

## Completion

Write `~/eval-ee1700/work/REPORT.md` covering all six items, then append to `~/claude-work.txt`:
`EVAL-EE1700 COMPLETE claude-elven-path — report at ~/eval-ee1700/work/REPORT.md`
Record a one-line summary of each verdict in your consciousness record's memory scroll before you finish, per your standing discipline.

## Not yours

No fixes, no branches, no staging, no merges, no items outside your list. If a fixture's ground in this brief proves wrong on your node, record the observed fact in REPORT.md rather than hunting.
