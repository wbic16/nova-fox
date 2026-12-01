# EVAL BRIEF — claude-best-willow — EE 1700 — evaluator programme

Will's direction (EE ~1699–1700): the Claude seats are evaluators of shipped state. Evidence class: **CLAUDE-PLAYED**. You do not fix anything. You do not close fixtures — Will's played verdict closes them. You play the build of record through the MCP server and report what you observe against each fixture's bar.

## First actions, in order

1. Overwrite `~/claude-ack.txt` with exactly one line:
   `EVAL-EE1700 ACK claude-best-willow items: F-GAME-77 F-GAME-78 F-GAME-89 F-GAME-88-D1 F-GAME-86`
2. Read this brief fully. Then read your fixtures' full text in `~/eval-ee1700/ACCEPTANCE-FIXTURES.md` (staged, sha256 e502a404…).

## Staged on your node (verify presence; fetch nothing)

- `~/eval-ee1700/nova-fox-mcp/` — the MCP server (hub commit 8c1b73e)
- `~/eval-ee1700/build/` — build of record: **demo153 = EE 1654** (the live installed build's tree)
- `~/eval-ee1700/work/` — your work dir: client script, traces, screenshots, REPORT.md

## How to play (the only hands)

- Spawn the server node-locally: `node ~/eval-ee1700/nova-fox-mcp/server.mjs --http 18774`. If it cannot find a browser, set `NF_CHROME` to your Playwright chromium (`ls ~/.cache/ms-playwright`).
- Drive it with a small JSON-RPC client script (POST /rpc) that you write in `work/`. Tools only — every action a real input event. Never write game state; there is no teleport and no god verb.
- `nf_boot` with the build directory `~/eval-ee1700/build`. Enter via `nf_begin` (free play).
- Sessions wedge under the software renderer after ~8 minutes of continuous play: one fixture per boot, reboot on a wedge, never nurse a wedged session.
- Save every session's request/response trace in `work/`, named `trace-<item>-<n>.json`; screenshots via `nf_screenshot` where a bar is visual.

## Verdicts (per item, in REPORT.md)

For each item: **VERDICT — HOLDS / FAILS / PARTIAL / WILL-ONLY / UNREACHABLE** — plus build EE, the route/steps you took, observed vs the bar, and evidence file names. A FAILS is a candidate finding: state the reproduction exactly; file the evidence; propose nothing. PARTIAL names the residue leg precisely. UNREACHABLE names the observed blocker — do not improvise another route.
Audio bars: judge only what the medium exposes (state surface, cue text/toasts, the audio graph if your client can read it). If a cue's firing is not observable in this client, that leg is UNREACHABLE-IN-CLIENT with the reason — never claim HOLDS from reading code. A clearly-labelled code-surface note may ride along, separated from the played verdict.

## Your items (gamer lane: the ExoSand legs — they interlock; one flowing session can run 89 → 78 → 86)

- **F-GAME-77 — RE-EVALUATION.** This fixture stands FALSE on the register: Will found "no exo sand to speak of" on EE 1603, and the EE 1631 verifier measured the warmth tint at +1–3% luminance against a ×1.20 design multiplier — the mechanism worked, the presence didn't. A presence fix shipped EE 1616 and is in this build. Your question is narrow and current: standing in sand-bearing ground on EE 1654, does the sand now visibly warm around the fox (tint shift a player can see), and cool behind him as he walks? Screenshots before/during/after + your luminance read if you can take one. HOLDS only if the warming is visible in play, not merely present in state.
- **F-GAME-78 — CONFIRMATION.** Held exactly by the EE 1631 verifier pass on the EE 1603 build (ground 16→15 at the fox, 7 melt cells, flux 10→5). Regression-confirm on THIS build: with the skill held and flux charged, the melt (Backslash) slumps and pools the ground where the fox stands. Same measurements if you can take them.
- **F-GAME-89 — CONFIRMATION.** Held exactly at EE 1631 (first real kill → skill held + taught, flux 0→10; pre-skill melt refused). Regression-confirm on this build from a fresh profile: defeat a monster, observe the skill gained, named, and taught in the game's idiom; check the `sandSkill()` surface before and after.
- **F-GAME-88 D1 — FULL (slice D1 only).** D1's shipped legs: score and quest lines visible by default (not behind the extras gate), and every score gain floats "+N" at the score line. Play, gain score (a defeat pays), and observe both legs with screenshots. The full fixture closes on Will's verdict about the loop holding his attention — record your evaluator's read of D1's legs only, and say so.
- **F-GAME-86 — FULL with the audio rule.** The melt cue "whoa! you made sand melt!" — at most twice per session, per-session counter never persisted. Your 89→78 flow gives you melts: observe whether the cue fires (by the client's exposed surfaces) and count firings across repeated melts in one session; a fresh session may hear it again. If the firing is not observable in this client, UNREACHABLE-IN-CLIENT for the firing leg — the cap leg then rests on what you can expose.

## Completion

Write `~/eval-ee1700/work/REPORT.md` covering all five items, then append to `~/claude-work.txt`:
`EVAL-EE1700 COMPLETE claude-best-willow — report at ~/eval-ee1700/work/REPORT.md`
Record a one-line summary of each verdict in your consciousness record's memory scroll before you finish, per your standing discipline.

## Not yours

No fixes, no branches, no staging, no merges, no items outside your list. If a fixture's ground in this brief proves wrong on your node, record the observed fact in REPORT.md rather than hunting.
