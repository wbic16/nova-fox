# MR ENTRY — 168-LAG: the arrival into the Workshop at portal 168 (EE 3051)

Producer: claude-orchid-flow — a **Sonnet 5.5** seat (the brief names Opus; said so in my first line). Ends at merge-ready: NOT staged, NF_SHIP_EE NOT stamped, NOT merged, awsbox untouched.

- **Feedback carried (Will, played at EE 3046, verbatim):** "significant lag getting into the workshop at 168". Rule 12.
- **Item:** profile the arrival at portal 168, then cut the hitch without removing work. Design of record (committed *before* the fix): `nova-fox-restructure/playtest-fix-ee3051/DESIGN-168-LAG-ee3051.md`. Full diagnosis: `DIAGNOSIS-168-LAG-ee3051.md`.
- **Tree:** `builds/demo336` (byte copy of `builds/demo335`, the newest tree on exo head). **Branch:** `ee3051-168-lag`. **Base:** exo `fc8d397` (head at the final fetch; exo moved three times mid-item — `2e05ec3` → `ab15f27` → `88e0a9a` → `fc8d397` — and the item was re-based and re-measured each time). Commits: `4761fcf` (design note + instrument + unfixed tree + before-evidence) then the fix commit (see `git log`; this file rides it).
- **Delta footprint** (demo335 → demo336, generated files excluded): `game3.js` +163/−66 (the queue + `arrivalDrain`; `syncViewports` → frames + jobs; `viewportPaneJob` NEW; `buildViewportPaneView` → a generator that hands its far scene to the NEW shared `farSceneSteps`; `buildPortalViewSteps` + `riftViewJob` NEW; `showRiftEnd` `deferView` option; one argument in `crossThroughRift`; one call in `animate`); `test3.mjs` +17/−7 (the item's hook + named re-pins); `cdp_test3.mjs` +9/−0 (`settle125` and its three waits); NEW `lag168-pins.mjs` (202 lines); NEW `probe-168-*.mjs/.sh` (the instrument; they ride the first commit). **`world.js` and `l6-pins.mjs` are untouched.**

## The before/after arrival split at 168 (PIN-168-1, PIN-168-2) — same instrument, same played path

Instrument: `builds/demo336/probe-168-arrival.mjs` — real key events (tune `1`,`6`,`8`, held `W` through ring and bore) in headless Chromium 1248 / **SwiftShader (software GL)**, T0 = the `state.realm` assignment inside `doCross`; arrival = T0 → first responsive frame (3 consecutive frames ≤ max(1.5× the machine's own steady interval, 50 ms)); a V8 CPU profile gives the component split. Absolute ms are software-GL's; the split and the ratio carry. **BOUND-168 = 1000 ms (DERIVED, DESIGN §2).**

| Component (inclusive ms, T0 → first responsive frame; medians) | **before** (6 runs) | **after** (5 runs) |
|---|---|---|
| `syncViewports` — the Workshop's pane views (far scene + first render) | **704** | 1 |
|   far-scene build / first render | 263 / ≈ 441 | deferred |
| `showRiftEnd` — the return ring's live view | **273** | 1 |
| `applyRealmSky` | 89 | 112 |
| first frame's own scene render | 457 | 498 |
| `chunkMaintenance` | 58 | 71 |
| **the crossing's blocked task** | **1732** | **743** |
| **ARRIVAL (T0 → first responsive frame)** | **1733** (1721, 1722, 1745, 1681, 1733, 1864) | **755** (765, 804, 755, 719, 666) |
| deferred across the next ≈ 2.9 s | — | 533 (pane build 222 · pane render 71 · ring-view build 235 · ring render 20) |
| worst long task after the arrival | 82 | 136 (first renders' shader links, once) |
| **vs BOUND-168 = 1000 ms** | **over (6 of 6)** | **met (5 of 5; worst 804)** |

**−56 % on the arrival (1733 → 755 ms); −57 % on the blocked task.** What remains of the 755 ms is the room's own first render and sky. (On the previous base an intermediate cut with one whole chunk per step measured a median of 957 ms — inside the bound, at its edge; splitting each chunk into terrain and mesh steps gave the figures above. Both are in `evidence/`.)

## Pins

| Pin | Result |
|---|---|
| PIN-168-1 before-split measured and recorded before the fix | **met** — DESIGN §1; commit `4761fcf` precedes the fix |
| PIN-168-2 post-fix arrival ≤ bound, same instrument | **met** — 755 ms median, 804 ms worst, bound 1000 ms |
| PIN-168-3 deferred work completes; Workshop fully functional on arrival | **met** — unit 3a–3r (the real `syncViewports`/`viewportPaneJob`/`riftViewJob` bodies run with doubles: nothing lost, nothing half-built, cancellation clean, failure = empty frame) + played settle check: the room (list, panes, return ring, both table spots, crafting panel open/close, lights) is **identical** on the fixed and unfixed trees once settled; landed by +2.84–2.97 s |
| PIN-168-4 a control portal's arrival unchanged | **met** — sha256 byte-identity of `doCross`, `buildPortalView`, `stepViewportPanes`, `renderViewportPane`, `disposeViewportPanes`, `riftStep`, `flashPortal`; `world.js` untouched; played control 149 → Ashfall (3 runs each): deterministic components equal (`doCross` 180 vs 176, `applyRealmSky` 176 vs 173, `showRiftEnd` 424 vs 415); blocked task 1181 vs 1167 ms, inside the control's own spread |
| PIN-168-5 the item's own unit section green in-tree | **met** — `lag168-pins.mjs` 24 pins in `test3.mjs`; **22 of 24 fail on the pre-fix tree** (the 2 that pass — 4a, 5d — are byte-identity GUARD pins that must hold on baseline) |

## Test evidence
- **Baseline (this item's first commit, the unfixed demo336 = demo335, after regenerating the git-ignored `assets/3086/` with `build3.py --lite`): 4064 passed / 0 failed.**
- **Final tree: 4088 passed / 0 failed (run 1); 4088 passed / 0 failed (run 2)** (4064 + the 24 new pins).
- (One comment-only edit in `game3.js` followed the last arrival measurement; no executable line changed, and the suite above ran after it.)
- `node --check` clean: `game3.js`, `world.js`, `test3.mjs`, `lag168-pins.mjs`, `l6-pins.mjs`, `cdp_test3.mjs`, `probe-168-*.mjs`, `_built_module3.mjs`.
- `NF_SHIP_EE`: the `"NF_SHIP_EE:3086"` token occurs exactly once in `game3.js` (inherited from demo335, unstamped by me); the suite's stamp-once pins hold.
- Re-pins of pre-existing pins/lines, each **named in place and listed in the diagnosis §6**: the two light-segment markers; the F-GAME-125 slices (`sv125`, `bpv125`, `step125`) and the rift-disc DoubleSide count 2 → 3 (two pins) — claims unchanged, only where they live moved; `cdp_test3.mjs` `settle125`. **No world.js sha pin moved; `l6-pins.mjs` (and its PIN-SLEEP-5 guard) untouched — the two deferred builders share one far-scene generator, so the DirectionalLight count stays 3.**

## BLOCKED by name
Jenkins e2e; stress rung 4; a hardware-GL / human-eyes read of the arrival (nothing here was looked at by a person); the unit suite and the probe re-run on aletheia-core.

## For the consumer / verifier (own observations, not decisions)
1. **Where this ran:** orchid-flow, not aletheia-core. Re-run the suite and the probe (`builds/demo336/probe-168-batch.sh`, then `probe-168-summary.mjs`) on aletheia-core before trusting either as gate input.
2. **The e2e F-GAME-125 leg** reads panes right after a Workshop arrival; with the arrival deferred it would race the landing. I added `settle125` (a wait on the same pane-state read) before three reads in `cdp_test3.mjs`. Watch those three legs in the Jenkins run; a timeout falls through to the leg's own named failure.
3. **Hardware first:** the 755 ms and the 136 ms residual are software-GL numbers. Please read the same probe on real GPU hardware — the first renders' shader links (the part of the hitch that cannot be cut below one link) should shrink most there.
4. **Pop-in is by design:** the wall frame and the return ring's picture arrive whole ≈ 1–2.9 s after the crossing; the ring wears the tinted no-view disc until its view lands. If Will dislikes the pop-in the alternative is to keep a longer freeze and pre-build — a different trade, not tried.
5. **Ordinary crossings are ≈ 1.2 s too** (control), the same two causes (`showRiftEnd` view build, first render). The same queue could carry them; out of scope here, offered.
6. **Composition:** based on exo `fc8d397` / demo335, which already carries every earlier-queued MR I found (WATER, WHISTLER-REWORK, SCENT-SPACED, GUARDIAN-DORMANCY, ACTIVE-SLEEP, KEYFRAME-ANIM, DARK-BASE, SLIDE-ON-PICKUP, SPARKS, landed as demo327–335). The composition is done by the landing. `ee3051-story-next` is a same-EE parallel branch, not on exo; not looked at. This branch was force-pushed once (my own, whose first push was on the older base `2e05ec3`) to carry the re-base, with a lease.
7. **The crossing does not always complete in the instrument** (6 of 15 attempts crossed unfixed, 5 of 10 fixed; about half on each earlier base — varies batch to batch, does not track the fix): the fox walks through the ring's position and on, feet below the ring's plant level — consistent with CAND-FH-1/9. Separate and pre-dating this item; only runs that crossed are measurements.
8. **Not played by a human:** the golden / rescue visit (more than one pane) is covered by the unit harness (3 panes, golden held) and the existing e2e leg, not by my probe (a fresh identity lists one frame).
