# Diagnosis EE 1697 — Jenkins nova-fox-e2e #138 failure "strike hint: re-entering the encounter raises the cap again"

## Verdict: (c) STILL UNDETERMINED — leaning (b) (harness/browser timing), with the Captain artifact substantially exonerated by elimination

Evidence class: read-back (consumer RESULT + Jenkins logs/build.xml on the hub) + source inspection (demo158↔demo159 diff at the land commit) + a deterministic world-side simulation run hub-side in Node (unit-style; no browser, no e2e, no Jenkins trigger, no code changed, nothing staged/committed/pushed).

The one-sentence state of knowledge: every game-logic precondition for the re-entry encounter is provably satisfiable and was provably satisfied in the identical #137 run; the Captain delta contains no logic capable of blocking re-entry; a deterministic simulation of the exact sequence passes instantly with and without the Captain changes; what remains unobserved is the browser frame loop's behaviour during the 30 s wait in #138, and only an instrumented re-run can see it.

## What the failing check actually waits for (harness anatomy)

- `cdp_test3.mjs` (identical in demo159/demo160): `meetShadow()` teleports the fox onto the guardian's derived cell — `pos.set(g.gx * 2 + 1.5, 5.01, g.gy * 2 + 1.5)` — then `waitFor("NOVA_FOX3.encounterState().guardian", 30000, "guardian encounter again")`.
- `waitFor` polls the expression via CDP eval every 250 ms for the full 30,000 ms (~120 polls). The timeout is generous; this is not a tight-budget wait.
- `encounterState().guardian` is `state.guardianEncounter` (game3.js:14630), latched ONLY by `checkMonsterContact()` (game3.js:7176ff), which runs **in the requestAnimationFrame frame loop** (call site game3.js:13313). Its preconditions for the guardian: fox not dead; guardian alive; `m.realmId === state.realm`; `familiarSeen(m)`; continuous distance `dx² + dz² < 1.5` world units² (radius ≈ 1.22) against `monsterWorldPos(m)`; `|dy| < 2.1`.
- The world itself ticks on a separate **`setInterval(..., 650)`** (game3.js:13449ff) — independent of rAF.

## Evidence that clears the Captain delta (against verdict (a))

1. **The delta is tiny and view/audio-only except one accel factor.** demo158→demo159 diff at land commit `dfe186c`: world.js changes exactly 2 existing lines in 3 hunks — (i) `monsterAccelFor` gains `* captainAccelFactor(m._captainStride || 0)` for the guardian (1.0 whole stride / 0.62 peg stride; lowers accel only, never the velocity ceiling), (ii) `_monsterMove`'s return path feeds the stride ledger (`captainAdvanceStride`) for the guardian, (iii) +110 lines of new Captain constants/pure functions. game3.js hunks are the Captain's mesh/audio (head lag, still-phase blink, roar, held note, name card, `syncCaptain` call) — **no change to contact, encounter, encounter-end, boss wheel, enterable, or hurt code**. The encounter latch line itself is pinned byte-identical by a unit check (test3.mjs:2430).
2. **Deterministic simulation of the exact sequence passes instantly, limp or no limp.** `sim.mjs` (preserved in this directory) drives the real demo158 and demo159 `world.js` subspaces through the harness sequence — fox on the guardian's post cell for K ticks (with game3's contact step-back applied on contact), flee for F ticks (both variants: fox in another realm = guardian frozen; fox far in the same realm = guardian sleeps to guard and drifts home), then fox teleported onto the guardian's *current* derived cell and contact geometry measured per tick for 46 ticks (the 30 s budget). Grid: K ∈ {4,6,8,10,14}, F ∈ {2,4,6}, both flee variants = 30 configurations. **Result: identical outcomes for 158 and 159 in every configuration; re-entry contact at tick 0 in every configuration (start dist² ≈ 0.00–0.01, worst observed guardian offset single-axis 0.94 cells with gx = round(px) keeping the fox's landing within the band).** The limp produced zero trajectory divergence at this scale. (Sim limits, stated plainly: it models game3's step-back approximately and does not model frame-loop fox physics/knockback; it is world-side evidence, not a browser replay.)
3. **Every named precondition checks out in the real artifact:**
   - Realm: `DUNGEON.realm = "nova"` and the guardian's realmId is "nova"; the harness's quiet ground (8.5, 30, 8.5) is also nova — no realm mismatch is possible in this section, and `state.realm` never changes here.
   - Visibility: `familiarSeen` = `monsterVisible || visionReveals`; `monsterVisible` returns true for any `engaged` monster, the guardian latches `engaged = true` when it wakes (guardianTick guard→stalk), and **no code path clears `engaged` for the guardian kind** (`_disengage` is only ever called for the surface-kind list, which excludes guardian). After encounter 1 the guardian is permanently visible to the contact check.
   - Death: `checkMonsterContact` early-returns on `state.dead`, but death revives after **900 ms** at hp 10 (game3.js:7013ff) — a fox cannot stay dead across a 30 s wait — and `tryStrike` also refuses while dead (`if (state.dead) return false`), yet the very next check in #138 killed the guardian through `tryStrike`, proving the fox was alive immediately after the failed wait.
   - Height: fox teleported at y = 5.01; guardian world y = `DUNGEON.floorY + 1` = 5 → dy ≈ 0.01 ≪ 2.1.
   - Intro/presentation gate: `state.introUntil` windows are 2,100 ms — three orders below the 30 s budget.
   - The boss wheel cannot park for 30 s: from any state (guard/stalk/telegraph/slam/exposed/wind/rush) it reaches stalk within ~8 ticks (~5 s), and in stalk it integrates toward the fox's cell; the F-GAME-44 bubble (never enter the fox's own cell, `_monsterEnterable`) caps approach at the fox's cell boundary — axis-aligned ≈ dist² 1.0 < 1.5, which is how this check has always passed.

## Evidence about the run itself

- **Not a global slowdown:** Jenkins build.xml durations — #137: 321,787 ms; #138: 351,781 ms. Delta = **29,994 ms ≈ exactly the one 30 s timeout**. All other 264 checks in #138 ran in the same aggregate wall time as in #137; the machine was not crawling.
- **First failure of this check in the recorded job history:** scanning builds 109–138, `reenter_FAIL` appears only in #138. But **wait-timeouts are a recurring sporadic phenomenon in this job**: "touch jump (first tap)" timed out in #110, #127, #128; rift-walk waits in #128/#129 — on older trees, unrelated checks. The job has an environmental wait-stall pattern; this check had simply never drawn it before.
- **The neighbouring evidence fits a starved frame loop:** during the failed window, everything the harness touched that does NOT need rAF kept working — CDP eval polls answered for 30 s, `meetShadow()` returned true, the cap-fade check (a 480 ms `setTimeout` in `setGuardianEncounter`) passed, and the boss wheel (setInterval-driven) was alive for the strike loop immediately after. The encounter latch is the one consumer that rides rAF exclusively. A rAF halt/stall in the headless Chromium during exactly that window would produce precisely this signature — and cannot be confirmed or refuted from the #138 console, which records no frame or game-state sampling (Jenkins log timestamps are buffered: every line of #138 is stamped 11:42:08.951Z).
- demo159 and demo160 `index.html` are byte-identical (sha256 `12bc44fe…`, consumer-verified), so #137 (demo159, PASS) and #138 (demo160, FAIL) ran the same artifact: the difference is in the run, not the build inputs.

## What could NOT be verified

- No per-check timing, frame counts, or game-state samples exist for #138 — the console cannot say whether rAF ran during the wait, where the guardian's continuous position sat, or what its boss state was. Any claim naming the corner stand-off geometry, a rAF stall, or hub load as *the* cause would exceed the evidence.
- Hub CPU/load during #138 (11:36–11:42 UTC) was not recorded anywhere I can read.
- The simulation does not model game3's frame-loop fox physics (gravity settle, hurt knockback velocity) between harness teleports; it bounds the world-side mechanism only.

## The single decisive test (recommended; NOT run — no Jenkins trigger was made by this diagnosis)

One **instrumented** run of the nova-fox-e2e job against `builds/demo160` (same parameters as #138), with the harness's re-entry wait augmented by a 250 ms sampler (a diag harness variant in the tree's existing `diag-*.mjs` idiom) recording, from the moment `meetShadow()` returns true until the wait resolves:

- a rAF heartbeat counter installed by eval at meet time (`window.__rafN` incremented from a self-rescheduling `requestAnimationFrame` callback),
- `NOVA_FOX3.encounterState().guardian`, guardian `px/py/gx/gy`, `boss.state`, `engaged`, `phase`,
- dist² between `monsterWorldPos(guardian)` and the fox's position, fox `hp`/`dead`/`realm`.

Outcome map: heartbeat frozen while boss state advances → frame-loop stall, verdict (b), consumer re-present is justified; heartbeat running with dist² pinned ≥ 1.5 → a real approach-geometry defect, verdict (a)-family, and the fix brief targets the contact band vs the F-GAME-44 bubble (not the Captain); heartbeat running, dist² < 1.5, encounter still false → a game3 latch gate not found by this static pass, and the sampler's fields name it. A plain uninstrumented re-run is the cheaper fallback — a 265/0 pass would exonerate the artifact as a deterministic regression — but it cannot separate the rAF-stall from geometry luck, so it is not the decisive test.

## Recommended next tick

Do NOT write a Captain fix (no mechanism implicates the Captain delta; a fix brief written now would be aimed at nothing). Do NOT blindly re-roll the consumer window. Run the instrumented diagnostic above once, then: if (b) is confirmed, re-present the EE 1693 consumer build for its gates with the #138 failure name recorded as harness-environmental; if (a)-family geometry is confirmed, open a producer item on the contact-band/bubble interaction with the sampler output as its design input. The Captain MR stays landed-not-shipped and the producer stays unclosed until then — unchanged from the consumer window's ruling.

## Files

- This RESULT.md; `sim.mjs` (the simulation, re-runnable hub-side against /tmp copies of the two world.js versions); `hub-diag*.sh`, `hub-sim.sh` (the read-only hub probes used).
- Sources read: `~/workspace/nova-fox-restructure/consumer-ee1693-captain/RESULT.md` + `finalize.out`; hub `/var/lib/jenkins/jobs/nova-fox-e2e/builds/{137,138}/{log,build.xml}` and history scan 109–138; hub `~/nf-repo` at exo `f2c3285` (diff 7a64ec3 demo158 ↔ dfe186c demo159); `~/nf-build-ee1690/builds/demo159/{cdp_test3.mjs,game3.js,world.js,test3.mjs}`.
