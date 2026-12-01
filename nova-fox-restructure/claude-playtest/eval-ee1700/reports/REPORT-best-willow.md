# EVAL-EE1700 REPORT — claude-best-willow (gamer lane, ExoSand legs)

Evidence class: **CLAUDE-PLAYED** (seat-measured). Not Will's verdict. I fixed nothing and closed nothing.
Persona pass: none run. Every statement below is an observation or a labelled limit.

- Build of record: **demo153, NF_SHIP_EE:1654** (read from the HUD badge "EE 1654" and `nf_state.stamp` at every boot).
- Route: `node ~/eval-ee1700/nova-fox-mcp/server.mjs --http 18774` with `NF_CHROME=~/.cache/ms-playwright/chromium-1208/chrome-linux64/chrome`
  (the server's built-in default is chromium-1255, which is not installed on this node). Client: `work/rpc.mjs` and small scripts; tools only
  (`nf_boot` target `~/eval-ee1700/build`, `nf_begin`, `nf_state`, `nf_move_to`, `nf_strike`, `nf_melt`, `nf_key`, `nf_click`, `nf_screenshot`, `nf_close`). No state written, no teleport.
- Reported at EE 1706 (box clock 2026-11-30 ~12:57Z). Four boots; every boot fresh profile.
  Session 1 (trace-F-GAME-89-1) 89 → 78 → 86 flow. Session 2 (trace-F-GAME-77-1) F-77. Sessions 3–4 (trace-F-GAME-88D1-1, -2) D1 and a fresh-session melt attempt.

## Client limits that shaped every item (observed, not assumed)

1. **The view cannot be turned on this node.** `nf_look` and `nf_face` leave `yaw` at 2.356194 and `pitch` at −0.05 (`nf_face` returned
   `faced:false, err −2.55` after 30 loops; trace-F-GAME-89-1, 12:36:45). The game's mouse-look only applies while pointer lock is held (game3.js:12094);
   I have no client surface that reports the lock. Arrow keys strafe, they do not turn (game3.js:12386). So the camera is fixed facing (−x, +z).
   I aimed strikes by **walking the fox onto the view ray** with real key input (`work/play89.mjs`). Consequence for F-77: cells under and behind the fox are never in frame.
2. No client surface lists which on-screen cells are sand-bearing. I inferred sand-bearing ground only from (a) the warm-sand toast and (b) melts that flowed.
3. No session wedged (session 1 ran ~11 min of continuous play, 12:35:59 to 12:47:00 trace time). I booted fresh for each later fixture anyway.

---

## F-GAME-89 — sand skill gained, named, taught — **VERDICT: HOLDS**   (build EE 1654)

Steps (session 1, fresh profile): `nf_boot` → `nf_begin` → read `sandSkill()` via `nf_state.sand` → press the bound melt key (`nf_melt`, Backslash) → walk and strike until a defeat → read again.

| moment | `sand` surface | on screen |
|---|---|---|
| after begin, before any fight | `{held:false, taught:false, flux:0}` | HUD skills line: `dash J · hold F to charge · feint / · shaping ]` (F89-pre-skill) |
| pre-skill melt press | unchanged; melt `{cells:0, events:0}` | popup "**no sand power yet — the fight will teach it**" (F89-preskill-refusal-popup, session 2 fresh profile, frame taken ~100 ms after the press) |
| first defeat (surface#2; score 0→50, tokens 0→10) | `{held:true, taught:true, flux:10}` | toast "**The fight's flux is yours now, Fox — that is your Sand Power. Melt the sand where you stand: it will flow, and pool, and hold you. [\]**"; HUD skills line gains "**· sand power \ · 10 flux**" (F89-post-kill) |

Second fresh-profile confirmation (session 4): first defeat there took score 75→125, flux 0→10, and the HUD line again reads "sand power \ · 10 flux" (K-272).
Bar legs: gained through play ✔ · named (Sand Power) ✔ · taught just-in-time on the defeat ✔ · visible as something he HAS in the HUD skills line ✔ · no melt before the skill ✔ (refusal named on screen).
**Not played:** the field guide's "yours — a skill, not a thing" / "not yet yours" wording (I never opened the guide), so that wording is unread.
Evidence: trace-F-GAME-89-1.json, trace-F-GAME-88D1-2.json; shots F89-pre-skill, F89-preskill-refusal-popup, F89-post-kill, K-271/K-272.
Note: the defeat that paid was surface#2 drifting into strike range, not the Arrival wisp (wisp#11 stayed hp 2 through ~30 strikes; my aim is by walking, so I do not claim anything about the wisp).

## F-GAME-78 — melt slumps and pools the ground where the fox stands — **VERDICT: HOLDS**   (build EE 1654)

Steps (session 1): skill held, flux 11 (one passive +1 had landed; see incidentals) → walk to (18.0, 6.5) → `nf_melt`.

| measure | EE 1631 verifier (EE 1603 build) | this build |
|---|---|---|
| ground at the fox | 16 → 15 | fox y 17.0001 → 16.0001 (ground 16 → 15) |
| melt cells | 7 | **5** (second melt at same spot: 8 cumulative; later melts elsewhere: 10, 12) |
| flux | 10 → 5 | 11 → 6 (cost 5) |
| on screen | — | HUD skills line "· wading in your melt"; toast "whoa! you made sand melt!" (F78-melt1-after, F86-melt2-after) |

- Same spot, second press: flux 6 → 1, events 2, y stays 16.0001.
- Press at the Arrival spot (≈9.2, 6.7, and later 1.6,−2.9): refused, `cells 0, events 0`, **flux not spent** (matches the code's "meltability before spend" and the Arrival exclusion; I did not capture the refusal text).
- The cell count differs from EE 1631 (5 vs 7). The location differs, so I do not call that a regression; it is recorded as measured.
- Not measured: the flow-downhill/pool geometry beyond "fox sank one block and cells changed"; I could not look down (limit 1).
Evidence: trace-F-GAME-89-1.json; F78-pre-melt, F78-post-melt-here (the refused Arrival press), F78-melt1-after, F86-melt2-after.

## F-GAME-86 — "whoa! you made sand melt!" at most twice per session — **VERDICT: PARTIAL**   (build EE 1654)

Observed (session 1, one session, melts at flux-permitting spots; each press confirmed by `meltState` events 1→4):

| melt # | where | cue toast on screen? | evidence |
|---|---|---|---|
| 1 | (18.1, 6.5) | **yes** — `state.toast` = "whoa! you made sand melt!" at press | trace, F78-melt1-after |
| 2 | (18.1, 6.5), after a 6 s wait | **yes** — frame before the press shows none, frame after shows the line | F86-quiet-before-melt2 vs F86-melt2-after |
| 3 | (6.7, −1.4) | **no** — toast on screen is the Arrival "You're safe here…" line (it could have masked a cue, so see #4) | F86-melt3-after |
| 4 | (6.7, −1.4) | **no** — no toast on screen at all | F86-melt4-after |

So the toast leg reads 2 then none, consistent with cap 2. **Residue legs, named:**
- the **spoken line itself** (BEAT-sandmelt audio): **UNREACHABLE-IN-CLIENT** — the client exposes no audio graph or play-counter; I observed only the companion toast text. Nothing here says the voice played.
- "a fresh session may hear it again": **not tested.** In session 4 (fresh profile, flux 10) the fox was pinned at (5.7, −2.9), all melts were refused (flux unchanged), and I stopped rather than nurse it.
Code-surface note (not a played verdict): `sandMeltCue()` increments a module-level counter, cap `SAND_MELT_CUE_CAP`; I read it, I did not rely on it.

## F-GAME-88 slice D1 — score and quest lines by default; "+N" floats on a score gain — **VERDICT: HOLDS for D1's legs only**   (build EE 1654)

My read of **D1's two legs only**. The fixture closes on Will's verdict about the loop holding his attention; nothing below speaks to that.

- Leg 1, readout by default: every boot, no extras toggle (`extras: off` on screen), top-right panel shows "score 0 · best 0", the quest line "The Deep Stone waits in the Unexpected Hall, east of Arrival.", "carrying: N flux · 0 credits", and the objective line (F89-pre-skill, D1-walk-10). ✔
- Leg 2, "+N" floats at the score line on a gain: I caught it **twice**, on a defeat and on a non-defeat gain.
  - Defeat, session 4: frame K-271 score 75; the next frame K-272 (≈385 ms later) score 125 with "**+50**" floating directly under the score panel and "struck out" at the crosshair; HUD flux 0→10 (K-271, K-272).
  - Non-defeat, session 4: score 0→75 appeared just after an eastward walk to (27, −3), with no fight and no flux change (in sessions 2, 3 and 4 the same walk produced the same +75; in sessions 3 and 4 Seren's greeting toast was on screen). I did not establish the trigger. Frame D1b-walk-21 shows "**+75**" under the panel (D1b-walk-20 shows the score already 75 and no float; D1b-walk-22 shows it gone).
- The float is **brief**: with frames ≈340 ms apart it appears in exactly one frame. Frames taken 2–3 s after a gain (e.g. D1-gain-float-A, session 1's +50) show the score but no float. A player could miss it; I record that as a duration observation, not a defect.
- Not shown: every gain. I saw 6 score gains happen across the four boots (session 1: +50, +75; session 2: +75; session 3: +75; session 4: +75, +50) and photographed 2 of them in time. Both photographed gains floated; the other 4 were photographed too late or not at all, so I say nothing about them.

## F-GAME-77 — warm sand around the fox, cool behind — **VERDICT: PARTIAL, with the visible-tint leg NOT demonstrated**   (build EE 1654)

The register says this fixture stands FALSE ("no exo sand to speak of", EE 1603; EE 1631 measured +1–3 % luminance vs ×1.20). The question here is whether warming is **visible in play**.

What I observed:
- **Recognition leg fired.** Session 1, walking to (10.9, 5.3): toast "**The sand is warming under your paws, Fox — this ground notices you.**" (12:37:32, trace-F-GAME-89-1; F89-warmtoast was taken after it had faded). That is state-level proof that the field warmed at least one cell. It did not fire in my session-2 state reads at the same spot, but I only read state on tool returns there, so I cannot say it failed to fire.
- **No frame I took shows a tint shift I could call visible.** All measurements on 1280×657 PNG frames, same fixed yaw/pitch:
  - (11.1, 5.3), ground rows y≥440, mean luminance Y: arrive 17.4 → 8 s 16.8 → 20 s 16.5; R/B 0.196 → 0.180 → 0.170. Slightly **darker and bluer** over 20 s, not warmer (F77-B/C/D). The visible ground there is the teal tile, and the fox stands against a wall.
  - (18.0, 6.5) — a spot where melts flowed, so sand-bearing — tan-pixel mean R/B at arrival 2.72, 10 s 2.26, 25 s 2.25, then walked 12 blocks away and back: far 2.16, return 2.27 (identical at t0 and t4). The patch is static between 10 s and 25 s (identical within rounding) and moves ≤ ~5 % between cold and "warm". The design at full warmth is R×1.35, B×0.77, i.e. R/B ×1.75 (world.js `thermalWarmMultiplier`). I cannot show the tan patch is sand-bearing (it looks like planks), so this is **not** evidence of FAIL either.
  - On the east flat at (27, −3), which is plainly sand: R/B of sand pixels by row band, near to far, 2.65 / 2.59 / 2.33 / 2.20 / 2.08 and luminance 72 / 72 / 71 / 67 / 65. It is a smooth gradient with no step at the 3-cell warm radius, which fits plain distance haze; I cannot separate haze from warmth in a single frame, and I have no frame of the same cells cold.
- **Cool-behind leg: not tested.** With no demonstrated warm tint there was nothing to watch cool, and the camera cannot turn to look back (limit 1).

Why PARTIAL and not FAILS or HOLDS: the recognition beat works; HOLDS needs a tint a player can see, and I did not see one; FAILS would need me to have shown the warmed cells in frame, and I could not. **Candidate for Will's own eyes** (WILL-ONLY for the "is it visible" judgement). A clean test needs a view that can look down at the sand under and around the fox, or a client surface that reports warmth per cell.
Evidence: trace-F-GAME-77-1.json, trace-F-GAME-88D1-1.json; shots F77-A…J, D1-walk-10, D1b-walk-19…23; stat scripts `pngstat.mjs`, `tan.mjs`, `bands.mjs`.

---

## Incidental observations (outside my five items; recorded as facts, nothing proposed)

- The fox stopped making progress and `nf_move_to` returned `arrived:false` at two spots: (10.3, 5.3) in session 1 (frame shows a block face filling the view; a walk to (18, 6.5) freed it) and (5.7, −2.9) in session 4 (three retries, never freed).
- Flux rose by +1 with no defeat on several occasions (10→11, 1→2, 2→3 in session 1; 10→11 in session 4). Cause not found.
- HUD "Controls:" read WASD in session 2 and AWEF in sessions 1, 3, 4 (state `scheme` AWEF in the first reads).
- Monster bodies near the camera render as large flat saturated polygons (magenta, blue, orange) in F77-G, F77-H, K-271, K-272. I do not know whether that is intended art or a software-renderer effect.
- The brief's "chromium default" path (1255) is absent on this node; 1208 worked.
- Evidence pruned for size: of ~350 frames the 282 poller frames K-000…K-281 were reduced to K-269…K-276 and the D1/D1b series to the frames bracketing each gain. The traces are complete.

## Files (all under ~/eval-ee1700/work)
traces: trace-F-GAME-89-1.json (89/78/86), trace-F-GAME-77-1.json, trace-F-GAME-88D1-1.json, trace-F-GAME-88D1-2.json · shots/ · scripts: rpc.mjs, play89.mjs, probe78.mjs, d1.mjs, d1b.mjs, killfloat.mjs, pngstat.mjs, tan.mjs, bands.mjs, scanfloat.mjs, floatprobe.mjs, sum.mjs · server.log
