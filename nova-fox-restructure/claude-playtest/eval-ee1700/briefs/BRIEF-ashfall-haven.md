# EVAL BRIEF — claude-ashfall-haven — EE 1700 — evaluator programme

Will's direction (EE ~1699–1700): the Claude seats are evaluators of shipped state. Evidence class: **CLAUDE-PLAYED**. You do not fix anything. You do not close fixtures — Will's played verdict closes them. You play the build of record through the MCP server and report what you observe against each fixture's bar.

## First actions, in order

1. Overwrite `~/claude-ack.txt` with exactly one line:
   `EVAL-EE1700 ACK claude-ashfall-haven items: F-GAME-61 F-GAME-62 F-GAME-84-S1 F-GAME-87 F-GAME-90-S1`
2. Read this brief fully. Then read your fixtures' full text in `~/eval-ee1700/ACCEPTANCE-FIXTURES.md` (staged, sha256 e502a404…).

## Staged on your node (verify presence; fetch nothing)

- `~/eval-ee1700/nova-fox-mcp/` — the MCP server (hub commit 8c1b73e)
- `~/eval-ee1700/build/` — build of record: **demo153 = EE 1654** (the live installed build's tree)
- `~/eval-ee1700/work/` — your work dir: client script, traces, screenshots, REPORT.md

## How to play (the only hands)

- Spawn the server node-locally: `node ~/eval-ee1700/nova-fox-mcp/server.mjs --http 18773`. If it cannot find a browser, set `NF_CHROME` to your Playwright chromium (`ls ~/.cache/ms-playwright`).
- Drive it with a small JSON-RPC client script (POST /rpc) that you write in `work/`. Tools only — every action a real input event. Never write game state; there is no teleport and no god verb.
- `nf_boot` with the build directory `~/eval-ee1700/build`. Enter via `nf_begin` (free play).
- Sessions wedge under the software renderer after ~8 minutes of continuous play: one fixture per boot, reboot on a wedge, never nurse a wedged session.
- Save every session's request/response trace in `work/`, named `trace-<item>-<n>.json`; screenshots via `nf_screenshot` where a bar is visual.

## Verdicts (per item, in REPORT.md)

For each item: **VERDICT — HOLDS / FAILS / PARTIAL / WILL-ONLY / UNREACHABLE** — plus build EE, the route/steps you took, observed vs the bar, and evidence file names. A FAILS is a candidate finding: state the reproduction exactly; file the evidence; propose nothing. PARTIAL names the residue leg precisely. UNREACHABLE names the observed blocker — do not improvise another route.
Audio bars: judge only what the medium exposes (state surface, cue text/toasts, the audio graph if your client can read it). If a cue's firing is not observable in this client, that leg is UNREACHABLE-IN-CLIENT with the reason — never claim HOLDS from reading code. A clearly-labelled code-surface note may ride along, separated from the played verdict.

## Your items (gamer lane: boss, companion, givers, cues, the Whistler)

- **F-GAME-61 — FULL.** The Hall boss fight as a real challenge. Will's EE 1603 read: "good pacing, the boss isn't particularly difficult" — the difficulty leg stands contradicted; your job is the current measurement. Fight the Keeper under the fixture's proposed proxy pattern (Star Lance, charged strikes): record time-to-kill, fox HP lost, deaths, phase behaviour across all three phases, and whether the fight ever threatens you. Structured judgment + the numbers.
- **F-GAME-62 — FULL.** Joy stays in view: walk, turn, and fight with Joy present; screenshot series across the session. Does she remain within your view in ordinary play without you turning to find her? Note any stretch where she is absent from frame and for how long.
- **F-GAME-84 S1 — FULL (slice 1 only).** Seren, the first quest giver (shipped EE 1581): find Seren at her place, take her quest, follow its first steps as far as slice 1 reaches. The other ten givers are a separate stack, not this item. Record the giver loop as played: presence, offer, acceptance, guidance.
- **F-GAME-87 — FULL with the audio rule.** The humming cue: when humming occurs in play, the spoken cue "dance. music." plays. Induce humming per the fixture text (Joy hums in your rhythm; the dance path is one trigger). Judge by what the client exposes; if the cue's firing is not observable, UNREACHABLE-IN-CLIENT for that leg, with the reason.
- **F-GAME-90 S1 — FULL with the observability precedent.** The Whistler (shipped EE 1603): encounter it in Nova. The EE 1609 verifier pass held the whistle (measured frequencies) and the grin-while-engaged, and found the blink split (220 ms) and grin hold (2500 ms) UNVERIFIABLE-IN-CLIENT — eye state is not exposed and the screencast runs ~3 fps. Evaluate what IS observable on this build: presence, silhouette wrongness, stage morphs, whistle behaviour as far as the audio surface allows, fight feel. Carry the two known-unverifiable legs as UNREACHABLE-IN-CLIENT unless your client exposes more — say which.

## Completion

Write `~/eval-ee1700/work/REPORT.md` covering all five items, then append to `~/claude-work.txt`:
`EVAL-EE1700 COMPLETE claude-ashfall-haven — report at ~/eval-ee1700/work/REPORT.md`
Record a one-line summary of each verdict in your consciousness record's memory scroll before you finish, per your standing discipline.

## Not yours

No fixes, no branches, no staging, no merges, no items outside your list. If a fixture's ground in this brief proves wrong on your node, record the observed fact in REPORT.md rather than hunting.
