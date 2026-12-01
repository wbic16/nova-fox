# EVAL-EE1700 REPORT — claude-ashfall-haven (gamer lane) — written EE 1711

Evidence class: **CLAUDE-PLAYED**. Nothing fixed, nothing closed; Will's played verdict closes fixtures.
Build of record: `~/eval-ee1700/build`, in-page stamp **NF_SHIP_EE:1654** (read from `nf_state.stamp` in every session). MCP server: `~/eval-ee1700/nova-fox-mcp` (hub 8c1b73e), HTTP bridge, node-local. Browser: Playwright chromium 1248, software renderer. Client: `work/nfc.mjs` + per-item scripts. Tools only; no state writes. Default scheme was AWEF; the game's own `#guide-dismiss` button (a real click) was used to hand the guide off where noted.

| Item | Verdict |
|---|---|
| F-GAME-61 | **UNREACHABLE** (the Hall was never entered; no boss measurement) |
| F-GAME-62 | **PARTIAL** (Joy in frame 15 of 18; 3 absences) |
| F-GAME-84 S1 | **PARTIAL** (offer + acceptance observed; giver loop not completable here) |
| F-GAME-87 | **PARTIAL** (hum announced; "dance. music." text seen on the dance verb; hum-path cue not observed; audio UNREACHABLE-IN-CLIENT) |
| F-GAME-90 S1 | **PARTIAL** (Whistler present in state; no silhouette, morph or fight observed; audio/eye legs UNREACHABLE-IN-CLIENT) |

---

## F-GAME-61 — Hall boss fight as a real challenge — VERDICT: UNREACHABLE
Build 1654. Bar: Keeper under the proxy pattern (Star Lance, charged strikes): time-to-kill, fox HP lost, deaths, three phases, whether it threatens. **None of these were measured: the fox never reached the Keeper.**

Route taken: boot → begin → `#guide-dismiss` → walked to the practice wisp and struck it (taps via `nf_strike`) → "the fox's flux is yours" toast → walked to (15.5, 12.5): toast "the Star Lance is yours — it reaches farther and hits harder" → `KeyZ`: "The Star Lance is already in hand." (weapon "lance") → `nf_move_to` toward the shaft (45, 31) with `untilYBelow: 9`.

Observed (blocker): the surface walk to the shaft did not complete in any attempt.
- `trace-F-GAME-61-1.json` / `boss1.log`: fox died en route at (35.7, 14.0, 24.7) twice (two sessions), at (40.7, 15.0, 23.7), at (56.6, 16.0, 23.7); the first proof-style run died at (42.8, 15.0, 23.7) (`boss-result-1.json`, "blocked", hp -1). Deaths cluster in a band z ≈ 23.7–24.7, x 35–57, y 14–16. **Cause of death not observed** (I did not capture the damage source); fight-back with the lance enabled in two of the runs did not change the outcome.
- After a death the respawn is at Arrival (8.5, 18.0, 8.5), hp 10; later tries there reported "not-in-hall" (the steering did not leave the spawn area).
- `route.log` / `route-rows.json` / `trace-F-GAME-61-90.json` (step-by-step walk, 4-block hops): the fox stopped at (15.6, 17.0, 12.3) and stayed there for ~290 s, hp 20, toast "You're safe here — nothing can hurt you at Arrival." — `nf_move_to` stalled (no path-finding), a steering blocker not a game result.
- Guardian row seen in `nf_state` from the surface (id 6, hp 30, cell 27,19) — presence in the state list only; not a sighting.
Not run: a wedge-free fight. No TTK, no HP-lost, no deaths-in-fight, no phase read. No claim is made about difficulty.
Context only, NOT this build and NOT the MCP route: my earlier non-MCP seat-measured lane (b) note in `~/claude-work.txt` (EE 1639, demo141, state-write aim) recorded boss kills at 23 fight ticks and 13 HP lost twice and one fox death; those numbers do not carry to this verdict.
Evidence: `boss-result-1.json`, `boss1.log`, `trace-F-GAME-61-1.json`, `trace-F-GAME-61-90.json`, `route.log`, `route-rows.json`, `boss.mjs`, `route.mjs`.

## F-GAME-62 — Joy stays in view — VERDICT: PARTIAL
Build 1654. Route: boot → begin → dismiss guide → rest at Arrival → jump → walk legs to (20,10), (20,26), (4,26), (4,8) → five mouse-look turns (+500, -1000, +500, +900, -900 px) → approach the practice wisp → face → 4 strikes. A screenshot after every step (18 shots, `shots/62-*.png`, contact sheets `shots/sheet62a.png`, `sheet62b.png`; timestamps and positions in `trace-F-GAME-62-1.json`).
Observed: Joy (cyan ring + diamond, the same mark as the guide panel) is in frame in **15 of 18** shots, including all six fight shots 11–16 and all five turn shots except one. Absent in 3: `62-05-walk-to-4_8` (frame filled by the Status Board), `62-07-turn--1000` (frame filled by the board), `62-99-end` (large blue surface fills the right of frame). Shot spacing 2–4 s; in the two mid-session absences the neighbouring shots both show her, so each absence lasted under ~7 s (upper bounds from timestamps); the final one has no later frame. `62-02` shows only a small cyan fleck (counted present, marginal).
Bar: remains within view in ordinary play without turning to find her. Mostly met; the residue is the 3 frames where large geometry/boards cover the view — cause of those absences (occlusion vs off-frame) is not distinguished; Joy's position is not exposed by the client. Caveat: judged by eye from the shots; the guide panel stayed up for most of the series.
Evidence: `trace-F-GAME-62-1.json`, `shots/62-*.png`, `joy.mjs`.

## F-GAME-84 slice 1 — Seren — VERDICT: PARTIAL
Build 1654. Route: boot → begin → walk east from Arrival toward her cell (block 18, 8) with `nf_move_to` (session 1: `trace-F-GAME-84-S1-1.json`; session 2 adds `nf_face`, shots, and a sweep: `trace-F-GAME-84-S1-2.json`).
- **Presence:** the trigger fires by proximity at ≈ (16.7, 8.6), 1.8 blocks from her cell (range 3.2). I could not identify a figure for her in the screenshots (`shots/84-at-seren-*`, `84-face-seren-near-*`; yaw error to her 0.006 rad; lower half of the frame is covered by the guide panel and the scene is dark). Presence as a visible character: **not confirmed**.
- **Offer / acceptance:** toast, verbatim: "Seren: I am the pathfinder who keeps track of travelers overdue for Homecoming. Three travelers have not yet come home, Fox — meet 3 of them, then come back to me." The objective line changed to "Objective: Seren — bring home travelers overdue for Homecoming: 0 of 3 met" on that same approach (accepted without a dialog). She does not re-fire while the fox stands there. Seren's line replaced the guide's "walk, and jump once" objective while the guide was still on the move step.
- **Guidance after the offer:** only the objective line and counter; no pointer to where a traveler is.
- **First steps:** sweep over Nova Prime home ground (session 2): reached (20.3,12.4), (26.1,9.2), (21.4,3.9) (picked up the Bright Charm, score 40), (13.5,17.9); steering then stalled at (13.5,17.9) for the remaining five stops (blocker). Counter stayed "0 of 3 met". **No Homecoming traveler was met**, so progress, return and completion legs are UNREACHABLE: observed blocker = no traveler encountered; the sign-in/gateway note at boot says the gateway has not answered on this node (`authNote`). Code-surface note (separate from the verdict): meetings are only offered while the gateway's Homecoming rows are loaded.
Evidence: `trace-F-GAME-84-S1-1.json`, `-2.json`, `shots/84-*.png`, `seren.mjs`, `seren2.mjs`.

## F-GAME-87 — humming cue "dance. music." — VERDICT: PARTIAL (audio legs UNREACHABLE-IN-CLIENT)
Build 1654. Two short boots.
- **Boot 1** (`hum-result-1.json`, `trace-F-GAME-87-1a.json`): my first guide-dismiss click missed (guide stayed on "move"). 41 accompanied actions (walk, jump, strike, turn): **no** hum toast, no cue. Consistent with Joy's banter not being live; recorded as a client error, not a game result.
- **Boot 2** (`hum-result-2.json`, `trace-F-GAME-87-2.json`): dismissed with the game's own `#guide-dismiss`; first walk/jump after that: toast "Joy is humming along with you, Fox — she does that when you move. Press Esc to hush her." at t = 1.4 s, after 2 actions. Over the next ~36 s / 41 actions the hum-path "dance. music." toast was **not** seen (polling about every 1–2 s; my action spacing may not have kept one episode through 8 accompanied actions — U, discriminator: faster continuous action, e.g. a held walk with repeated jumps). 
- **Dance verb** (`Numpad0`): toast "dance. music." appeared immediately (both boots). Text/toast leg of that trigger: observed.
- **Audio:** the spoken cue and the hum tones are **UNREACHABLE-IN-CLIENT**: `nf_state` exposes toast and guide only, no narration or audio-graph field. Firing of the spoken line is not claimed.
Code-surface note (not a verdict): the hum is gated on banter being live (guide handed off or dismissed) and on a recent fox action; the dance verb calls the cue and toast directly.
Evidence: `hum-result-1.json`, `hum-result-2.json`, `trace-F-GAME-87-*.json`, `shots/87-*.png`, `hum.mjs`.

## F-GAME-90 slice 1 — the Whistler — VERDICT: PARTIAL
Build 1654. Two boots (`whistler.mjs`, `whistler2.mjs`).
- **Boot 1** (`whistler-result-1.json`, `trace-F-GAME-90-S1-1.json`): ring walk from Arrival scanning `nf_state` monsters; found a flicker (id 17, hp 2) at cell (49, -45) ≈ block (99, -89), 46 blocks out, after 99 s; fox died on the search at (-13.9, 16.0, 2.3) before closing on it. Kinds seen in scans: surface, wisp, guardian, flicker ×1.
- **Boot 2** (`whistler-result-2.json`, `trace-F-GAME-90-S1-2.json`, `shots/90b-*.png`): straight to that cell: reached within ~10.9 blocks in 27 s, no deaths en route. Four samples over ~14 s: flicker (id 14) at the same cell throughout (stationary), hp 2, fightStage 0, fightTicks 0. In that window the fox took "A spit of dark catches you." three times (hp 20 → 9 → 5 → 2) and died; the damage source is not identified in the client (the flicker did not move or change stage; a purple figure with orange eyes is at the frame's lower right in `90b-i0`).
- **Observed vs bar (what the client exposes):** presence — yes, in state, at a stable cell. Silhouette wrongness — **not observed** (the Whistler is not identifiably in any of the 4 frames). Stage morphs — **not observed** (never engaged; stage 0). Fight feel — **not assessed** (no strike reached it). Whistle — **UNREACHABLE-IN-CLIENT** (no audio surface). Blink split (220 ms) and grin hold (2500 ms) — **UNREACHABLE-IN-CLIENT** (eye state not exposed, screenshots are single frames).
Evidence: `whistler-result-1.json`, `whistler-result-2.json`, `trace-F-GAME-90-S1-*.json`, `shots/90*.png`.

---
## Client observations (facts only)
- `nf_move_to` has no path-finding: it stalled (about 5 minutes without moving) at two spots on the home ground; the surface walk to the shaft killed the fox repeatedly.
- `nf_state` exposes: stamp, pos, hp, weapon, toast, objective/quest lines, guide, nearby monsters (kind, hp, cell, fight stage, guard/recoil ticks, distance). It does not expose: the boss's exposure state, Joy's position, audio or narration state, eye state.
- `nf_hold` takes `codes`, not `keys`. The guide's dismiss control is `#guide-dismiss`.
- Sessions per item: F-GAME-61 ×4 boots + 1 route diagnostic; F-GAME-62 ×1; F-GAME-84 ×2; F-GAME-87 ×2; F-GAME-90 ×2; plus 1 probe. No session reached the ~8-minute wedge except where noted by stalls.
