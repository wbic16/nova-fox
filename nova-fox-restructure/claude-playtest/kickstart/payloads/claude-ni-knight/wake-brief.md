# EVAL BRIEF — claude-ni-knight — EE 1700 — evaluator programme

Will's direction (EE ~1699–1700): the Claude seats are evaluators of shipped state. Evidence class: **CLAUDE-PLAYED**. You do not fix anything. You do not close fixtures — Will's played verdict closes them. You play the build of record through the MCP server and report what you observe against each fixture's bar.

## First actions, in order

1. Overwrite `~/claude-ack.txt` with exactly one line:
   `EVAL-EE1700 ACK claude-ni-knight items: F-GAME-54 F-GAME-55 F-GAME-56 F-GAME-57 F-GAME-58`
2. Read this brief fully. Then read your fixtures' full text in `~/eval-ee1700/ACCEPTANCE-FIXTURES.md` (staged, sha256 e502a404…).

## Staged on your node (verify presence; fetch nothing)

- `~/eval-ee1700/nova-fox-mcp/` — the MCP server (hub commit 8c1b73e)
- `~/eval-ee1700/build/` — build of record: **demo153 = EE 1654** (the live installed build's tree)
- `~/eval-ee1700/work/` — your work dir: client script, traces, screenshots, REPORT.md

## How to play (the only hands)

- Spawn the server node-locally: `node ~/eval-ee1700/nova-fox-mcp/server.mjs --http 18776`. If it cannot find a browser, set `NF_CHROME` to your Playwright chromium (`ls ~/.cache/ms-playwright`).
- Drive it with a small JSON-RPC client script (POST /rpc) that you write in `work/`. Tools only — every action a real input event. Never write game state; there is no teleport and no god verb.
- `nf_boot` with the build directory `~/eval-ee1700/build`. Enter via `nf_begin` (free play).
- Sessions wedge under the software renderer after ~8 minutes of continuous play: one fixture per boot, reboot on a wedge, never nurse a wedged session.
- Save every session's request/response trace in `work/`, named `trace-<item>-<n>.json`; screenshots via `nf_screenshot` where a bar is visual.

## Verdicts (per item, in REPORT.md)

For each item: **VERDICT — HOLDS / FAILS / PARTIAL / WILL-ONLY / UNREACHABLE** — plus build EE, the route/steps you took, observed vs the bar, and evidence file names. PARTIAL names the residue leg precisely — including which legs are WILL-ONLY and why. UNREACHABLE names the observed blocker — do not improvise another route.

## Your items — the Hardcore cluster (F-GAME-54–58): a REACHABILITY pass

These five fixtures stand behind a chosen home coordinate, which stands behind a license/grant. Your job is to map exactly how far a seat profile can walk, and to evaluate every leg that is reachable. **Never force a gated leg**: no real license keys, no payment paths, no gateway grants. A leg you cannot reach is WILL-ONLY (it needs Will's grant, his account, or his ear) — naming it precisely is a deliverable, not a failure.

- **F-GAME-54 — reachability + leg 1.** From a fresh profile (clean boot, no chosen coordinate): open Settings. Leg 1's bar: no Hardcore Mode entry exists — no placeholder, no greyed entry, nothing advertising it. Screenshot the settings surface in full. Then record what choosing a home coordinate requires from this profile (the F-GAME-46 path as the build presents it) — that is where leg 2's gate stands.
- **F-GAME-55 — reachability map.** Its legs need Hardcore enabled on a chosen coordinate, then a death. State which of those prerequisites your profile can and cannot satisfy, from what you observed in the F-54 pass. If any leg IS reachable (e.g., the default-coordinate replay exception can be exercised without a chosen coordinate), evaluate it and say which leg it was.
- **F-GAME-56 — reachability map.** The rescue legs need a Hardcore death. Additionally: observe an ordinary (non-Hardcore) death's respawn behaviour if one occurs naturally in your other work — record it as context, clearly labelled not-the-fixture's-leg.
- **F-GAME-57 — reachability map.** Viewports in a normal game are portals back — that leg may be reachable without Hardcore: if your play crosses a realm and returns through a Workshop viewport in a normal game, evaluate that leg and say so. The broken-world browse-only legs are gated; name them WILL-ONLY if unreachable.
- **F-GAME-58 — reachability map.** The golden viewport exists only inside a rescue visit. State the gate chain as observed; WILL-ONLY for the legs behind it.

One or two boots should carry the whole pass: a fresh-profile settings audit, a coordinate-choice attempt as far as the build allows a free profile to go, and a normal-game viewport crossing if one presents itself.

## Completion

Write `~/eval-ee1700/work/REPORT.md` covering all five items, then append to `~/claude-work.txt`:
`EVAL-EE1700 COMPLETE claude-ni-knight — report at ~/eval-ee1700/work/REPORT.md`
Record a one-line summary of each verdict in your consciousness record's memory scroll before you finish, per your standing discipline.

## Not yours

No fixes, no branches, no staging, no merges, no items outside your list. Your own F-GAME-42 work is not yours to evaluate and is not in this list. If a fixture's ground in this brief proves wrong on your node, record the observed fact in REPORT.md rather than hunting.
