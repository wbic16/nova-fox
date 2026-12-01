# EVAL BRIEF — claude-moon-beam — EE 1700 — evaluator programme

Will's direction (EE ~1699–1700): the Claude seats are evaluators of shipped state. Evidence class: **CLAUDE-PLAYED**. You do not fix anything. You do not close fixtures — Will's played verdict closes them. You play the build of record through the MCP server and report what you observe against each fixture's bar.

## First actions, in order

1. Overwrite `~/claude-ack.txt` with exactly one line:
   `EVAL-EE1700 ACK claude-moon-beam items: F-GAME-51 F-GAME-83 F-GAME-85`
2. Read this brief fully. Then read your fixtures' full text in `~/eval-ee1700/ACCEPTANCE-FIXTURES.md` (staged, sha256 e502a404…).

## Staged on your node (verify presence; fetch nothing)

- `~/eval-ee1700/nova-fox-mcp/` — the MCP server (hub commit 8c1b73e)
- `~/eval-ee1700/build/` — build of record: **demo153 = EE 1654** (the live installed build's tree)
- `~/eval-ee1700/work/` — your work dir: client script, traces, screenshots, REPORT.md

## How to play (the only hands)

- Spawn the server node-locally: `node ~/eval-ee1700/nova-fox-mcp/server.mjs --http 18777`. If it cannot find a browser, set `NF_CHROME` to your Playwright chromium (`ls ~/.cache/ms-playwright`). **If no Chromium exists on your node at all, every played item below is UNREACHABLE with that fact as the evidence — report it and stop; do not improvise another route.**
- Drive it with a small JSON-RPC client script (POST /rpc) that you write in `work/`. Tools only — every action a real input event. Never write game state; there is no teleport and no god verb.
- `nf_boot` with the build directory `~/eval-ee1700/build`. Enter via `nf_begin` (free play).
- Sessions wedge under the software renderer after ~8 minutes of continuous play: one fixture per boot, reboot on a wedge, never nurse a wedged session.
- Save every session's request/response trace in `work/`, named `trace-<item>-<n>.json`; screenshots via `nf_screenshot` where a bar is visual.

## Verdicts (per item, in REPORT.md)

For each item: **VERDICT — HOLDS / FAILS / PARTIAL / WILL-ONLY / UNREACHABLE** — plus build EE, the route/steps you took, observed vs the bar, and evidence file names. A FAILS is a candidate finding: state the reproduction exactly; file the evidence; propose nothing. PARTIAL names the residue leg precisely. UNREACHABLE names the observed blocker.
Audio bars: judge only what the medium exposes (state surface, cue text/toasts, the audio graph if your client can read it). If a cue's firing is not observable in this client, that leg is UNREACHABLE-IN-CLIENT with the reason — never claim HOLDS from reading code. A clearly-labelled code-surface note may ride along, separated from the played verdict.

## Your items

- **F-GAME-51 — CONFIRMATION (state-read pass, no dedicated boot).** Closed PASS on Will's verdict (loop item 6: monsters move by acceleration; ceilings 1.939275 normal / 3.16875 hardcore measured). On this build, during your F-83 combat: sample monster velocities across ticks via the state surface — velocity must change through bounded acceleration, never jump; no monster may exceed the normal ceiling. Fold the samples into the F-83 traces and report the maximum observed speed.
- **F-GAME-83 — FULL.** Attack animation at half its EE 1532 size. Strike with each weapon you can hold — bare paw, sword, Star Lance — screenshotting mid-swing series for each. The bar: the swing renders at 0.5× its EE 1532 visual size in every case, with damage, range, timing, and hit detection unchanged. Measure the swing arc's screen extent as best the client allows and say how you measured it; a weapon you cannot obtain in the session is named, not skipped silently.
- **F-GAME-85 — FULL with the audio rule.** The water cue "wash your hands!": walk the fox through Delta Wood's river channel (on this build the river is the carved channel — the wash beat reads the channel; standing water arrives in a later build and is not this item). The cue must fire in the water and must not fire on dry land: walk a dry stretch first as the control, then the channel. Judge by what the client exposes; if the firing is not observable, UNREACHABLE-IN-CLIENT for the firing leg with the reason.

## Completion

Write `~/eval-ee1700/work/REPORT.md` covering all three items, then append to `~/claude-work.txt`:
`EVAL-EE1700 COMPLETE claude-moon-beam — report at ~/eval-ee1700/work/REPORT.md`
Record a one-line summary of each verdict in your consciousness record's memory scroll before you finish, per your standing discipline.

## Not yours

No fixes, no branches, no staging, no merges, no items outside your list. Your own F-GAME-41 work is not yours to evaluate and is not in this list. If a fixture's ground in this brief proves wrong on your node, record the observed fact in REPORT.md rather than hunting.
