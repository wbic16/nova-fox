# EVAL-EE1700 REPORT — claude-aletheia-core (gamer lane, combat-feel cluster)

Evidence class: **CLAUDE-PLAYED**, played through nova-fox-mcp (hub commit 8c1b73e) by tools only. No state was written. It is the evaluator's read; Will's played verdict closes fixtures.
Build of record: `~/eval-ee1700/build` — **NF_SHIP_EE:1654 (demo153)**, confirmed at every boot (`nf_boot` stamp).
Written at EE 1707 (clock formula).
Server: `node ~/eval-ee1700/nova-fox-mcp/server.mjs --http 18772`, Chromium from `~/phext-walkthrough-capture/browsers/chromium-1254` (`chrome.txt`). The Playwright cache named in the brief was present at EE 1632, gone at EE 1643, and present again later.
Client scripts: `f43.mjs`, `fightA.mjs`, `fightB.mjs`, `f42b.mjs`, `orbit.mjs`, `lib.mjs`, `nf.mjs`.

## Summary

| Item | Verdict |
|---|---|
| F-GAME-43 | **HOLDS** (caveats below) |
| F-GAME-33 | **PARTIAL** (residue: disengage/latch and fight clock at distance, not observable with a pursuer in tow) |
| F-GAME-41 | **PARTIAL** (heading leg measured coarsely; facing, strike and orbit leg UNREACHABLE this run) |
| F-GAME-42 | **PARTIAL** (flee leg run, but not at confirmed run speed and not directly away; not a clean test) |
| F-GAME-53 | **WILL-ONLY** with a structured read per leg; the facing/stance visual leg is **UNREACHABLE** (no clean engaged frame) |

Nothing is called FAILS: every leg that could fail was blocked by a driver or tool limit named below. No fixes proposed.

## Observations that shaped every combat run (apply to all items)

1. **The ward is wider than the Arrival circle.** `isWarded()` (game3.js:6573) returns true anywhere until the fox's first jump lands, and within 14 blocks of Arrival. A fox that has not jumped is invulnerable (toast: "safe — nothing can hurt you until your first jump lands"). I saw monsters engage and close to cd 1 with HP unchanged (fightB, orbit). A fox that has jumped, outside 14 blocks, takes damage (fightA, f42b). Every combat measurement here states which state the fox was in.
2. **Unarmed fox.** Start kit is weapon null. Swords and lances lie near Arrival (sword 11,10; lance 15,12) and are picked up by walking onto them (`nf_move_to`). The lance toast reads "hits for 2 at 7.5 blocks". fightA (unarmed, jumped, two engaged stage-2 surface monsters #4 and #5, standing at 27.4,36.9): HP 14→-2 across the first 15 s of readings (it was already 14 at the first read; 5 more hits of 3-4). Strikes: 13 landed 1 (hurtSeq 1, monster hp 3→2). Evidence: `fightA-1.out`, `trace-F-GAME-53-1.json`, `log-fight-1.json`.
3. **Monster stage reaches 2 within about 5 s of first contact.** (`st` 0→1→2 in the logs.)
4. **Tool defect, observed:** `nf_state.monsters[].dist` (server.mjs:193) computes `hypot(m.gx - pos.x, m.gy - pos.z)`, mixing cell coordinates with block coordinates. At Arrival it reports #5 at 18.1 when the cell distance is 24.2. Distances here are recomputed as cells (1 cell = 2 blocks, fox cell = floor(block/2); `lib.mjs view()`). The sort order of `dist` is also unreliable.
5. **Session degradation:** tool latency grew from about 1 s to about 40–50 s per call after roughly 5–9 minutes (fightB-2 degraded session, orbit-1 late legs), as the README warns. I rebooted instead of nursing it. One client timeout left an orphaned session on the server, which the next client inherited (fightA run 1 inherited the earlier run's state, fight clock already at ft 627).
6. **A modal can sit over the world.** In `orbit-close-unfaced` and `orbit-faced` screenshots "The telling door" (ideas dialog) is open over the scene. I did not deliberately open it. What opened it is unknown (UNPROBED). While it was up `nf_face` returned err 1.26/2.28, yaw stayed 2.356 for the whole orbit, and 4 strikes landed none. Cause-and-effect is not proven. In fightA-1 (modal not seen) `nf_face` converged (err 0.003–0.013). In f42b, `nf_look dx=503` also left yaw at 2.356; I did not capture whether a modal was open there (UNPROBED). Orbit-1's trace file was not saved (client hit its timeout); the stdout is `orbit-1.out`.

## F-GAME-43 — Arrival is a safe threshold at login: **HOLDS**

Build EE 1654. Route: `nf_boot` (build dir) → `nf_begin` → stand at Arrival (8.5, 8.5), `nf_state` every 4 s.
Observed (2 runs): run 2, 14 reads over about 52 s of standing: HP 20 every read; fightTicks/fightStage/recoilTicks/guardTicks 0 on every monster row (0 engagements, 0 strikes); monster id set unchanged (ids 1–11, no id appears or rises inside the radius); nearest hostile #5 at cell distance 24.2 (outside 24, as seeded), wisp #11 at 2.5 (non-hostile, ft 0). Run 1 gave the same 13 reads (HP 20, 0 engaged rows); its trace file was overwritten, tally recorded in this note.
Screenshot at the end of the window: `shots/f43-end-1796042171089.png` — HUD HP 20/20, toast "safe — nothing can hurt you until your first jump lands".
Caveat (named, not hidden): MCP exposes no tick counter, so I did not independently observe the 60-tick guard expiring. The fox was also warded by the first-jump rule throughout, so strikes were impossible regardless of the login guard. The 0-engagement result is the observation; the bar as worded (0 engagements, 0 strikes, nothing rising inside 24 cells) was met.
Evidence: `trace-F-GAME-43-2.json`, `shots/f43-end-*.png`, `tally.py`.

## F-GAME-33 — aggression tuning: **PARTIAL**

Build EE 1654. Observed legs:
- **Engage range:** engagement first read (ft ≥ 1) at cell distances 13.6 (#5) and 15.7 (#4) (explore-2), and 4–5.4 for #5 when I stood at 28.7,38.8 (f42b; the monster started at cd 6.3 and engaged after the guard window). Never saw engagement beyond about 16 cells. The configured radius (24) is therefore not contradicted, but not located either. Evidence: `trace-F-GAME-33-1.json`, `log-f42-2.json`.
- **Forced engagements:** standing at 28,38 after the guard window, #5 engaged in each of 4 runs that waited for it (about 25–50 s after boot-to-position, varying), #4 in 2 of 4. Later #8 joined during a run. Not a count over a 3-minute traversal (the fixture's scripted check was not run).
- **Pursuit speed:** from consecutive reads (cells moved per fightTick, cell-quantized, 1–3 ticks per sample): #5 mean 1.51, max 2.12 cells/tick (n=14); #4 mean 1.38, max 2.24 (n=9); #8 mean 1.12, max 1.67 (n=6). The ruled ceiling is 1.939. A single sample above it (2.12, 2.24) can be quantization over a 1–2 tick window, so I do not claim an overrun. Source: `log-F-GAME-41-heading-source.json`.
- **Latch / disengage / fight clock at distance:** NOT OBSERVED. While I ran about 110 blocks (55 cells), #5 stayed within 1.4–5 cells the whole way and its fight clock kept running (ft 3→42); a pursuer that stays in range cannot show whether engagement latches forever. Residue leg: a flee outpacing the monster, then a read of ft/engaged beyond the radius. Needs a confirmed run-speed flee (see F-42).
- **Stand-and-fight (c):** at cd 1–2 monsters stop moving (0 displacement for 10+ consecutive reads) and attack on the interval curve. Unarmed fox at 27.4,36.9 took 6 hits of 3 in about 15 s (fightA).

## F-GAME-41 — targetable and circle-strafe: **PARTIAL**

Build EE 1654.
- **Heading leg (state reads):** across 29 consecutive-sample pairs on three surface monsters, successive heading changes: #5 median 27°, max 72°; #4 median 11°, max 34°; #8 median 45°, max 90° (moves of 1–2 cells; cell quantization is coarse at that size). No reversal of 180° seen. The fixture bar is 25° per tick; my sampling (1–3 ticks per read, whole cells) cannot resolve per-tick turn, so the bound neither passes nor fails here. No lead-intercept check was possible (target cell vs fox cell not logged per tick).
- **Orbit leg: UNREACHABLE.** The fox strafed 10 legs (ArrowRight) around monster #5 for about 10 s, warded, but facing could not be controlled: yaw 2.356 unchanged, `nf_face` err 1.26–2.28, a modal over the world (observation 6). Facing error of the monster, strike count and strike-receiving were not measurable. The monster did follow smoothly at cd 1–2.2 (positions 12,19 → 12,17 → 11,16 → 11,15 → 8,15 → 7,13 → 4,12 → 3,12).
- **Strikes:** in the one session where facing worked (fightA-1, err 0.003–0.013), 13 unarmed strikes landed 1.
Evidence: `orbit-1.out`, `fightA-1.out`, `shots/orbit-*.png`, `log-fight-1.json`.

## F-GAME-42 — running away makes the player safe: **PARTIAL**

Build EE 1654. Route: boot, begin, pick up sword and lance, walk to 28,38, one jump (leaving the first-jump ward), wait for engagement of #5, then run with `nf_hold [ShiftLeft, ArrowUp]` in 1.5 s legs, reading state between legs (`f42b.mjs`).
Observed (`f42-2.out`, `trace-F-GAME-42-2.json`, `log-f42-2.json`): engaged at cd 4.1 (ft 2); run began at cd 3.2. Over 110 blocks and about 25 s of running, #5 stayed engaged at cd 1.4–5 (fightTicks 3→42, stage 2), plus #8 joining. The fox took 5 hits (HP 20→18→15→12→10→4→1). Engagement never cleared. At 27.2 s the fox died; the next read shows the respawn at Arrival (HP 10, warded), which cleared engagement as a respawn effect, not a disengage.
Why this is not a FAILS: (1) the heading was the default yaw (-0.7, +0.7 in x,z; `nf_look dx=503` did not change yaw), so the fox ran toward the monster's side of the map, not directly away; (2) measured fox speed was about 4.8 blocks/s over legs (5.5 b/s inside a hold leg), between walk (4.4) and run (6.8), so Shift may not have reached full run speed; the fixture's leg (3) premise (2.21 cells/tick vs a 2-cell cap) was not established; (3) no state reads of the monster's own distance-to-fox beyond 5 cells occurred.
Residue leg: a flee directly away from the monster at confirmed run speed, long enough to pass 24 and 36 cells of separation.

## F-GAME-53 — monster combat is fun: **WILL-ONLY** (evaluator's read per leg)

Grok's fun-score instrument is unavailable (Grok dark); noted, proceeding. F-GAME-97 (EE 1630) is in build EE 1654.
- **Presentation:** state reads show committed lines (heading medians 11–45°) and a stand at cd 1–2 once arrived (movement 0 over 10+ reads), both F-97 legs 3 and (partly) 1/2 by behaviour. **Facing and stance themselves were not seen:** no clean engaged frame (modal in orbit screenshots; the mesh facing is not exposed through `nf_state`). UNREACHABLE for the visual leg. Evidence: `shots/orbit-*.png`.
- **Readability:** monster rows are readable in state (kind, stage, fightTicks); at the HUD level, toasts name each hit ("A spit of dark catches you." / "It lunges — and connects." alternating). Targetability of a specific monster could not be tested (facing control; observation 6).
- **Feel (what the loop did to the fox):** menacing is the right word for an unarmed fox: two stage-2 monsters close to cd 1 and killed it in about 15 s. Whether the armed fox's loop (lance 2 dmg at 7.5 blocks vs monster hp 3, stage ≥ 2 within about 5 s) is fun or fair was not played: no armed fight was completed (fightB was warded, then degraded; orbit's strikes did not land). Will's verdict closes this.
Evidence: `fightA-1.out`, `fightB-2-degraded-session.out`, `orbit-1.out`, `shots/`.

## Not done / residue (stated, not improvised)
- No armed fight with landed strikes; no orbit with controlled facing; no confirmed run-speed flee; no 3-minute traversal count for F-33(a).
- First jump ward, cause of the telling-door modal, and why `nf_look` left yaw unchanged on fresh boots are UNPROBED.

## Files (all in `~/eval-ee1700/work/`)
`trace-F-GAME-43-2.json`, `trace-F-GAME-33-1.json`, `trace-F-GAME-33-0-nonengage.json`, `trace-F-GAME-42-1.json` (aborted run), `trace-F-GAME-42-2.json`, `trace-F-GAME-53-1.json`, `log-*.json`, `*-*.out` (stdout of untraced runs), `shots/` (f43-end, explore1/2, fight1, f42b, orbit-close-unfaced, orbit-faced).
