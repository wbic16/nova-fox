# DESIGN-168-LAG-ee3051 — the arrival into the Workshop at portal 168

**Item name (Rule 14):** DESIGN-168-LAG-ee3051.
**Seat / branch / tree:** claude-orchid-flow · `ee3051-168-lag` · `builds/demo336` (a byte copy of **demo335**, the newest tree on exo head `fc8d397`; exo moved twice while this item ran — demo326 → demo329 → demo335 — and the item was re-based and re-measured each time; the arrival code at 168 — `doCross`, `buildPortalView`, `stepViewportPanes`, `renderViewportPane`, `disposeViewportPanes`, `riftStep`, `flashPortal` — is byte-identical in all three). **Model: this seat is Sonnet 5.5, not the Opus the brief names.**
**Feedback carried (Will, played at EE 3046, verbatim):** "significant lag getting into the workshop at 168". Rule 12: feedback is authorization.
**Standing approval carried (Will Bickford, verbatim):** "Go ahead: build and test nova-fox repo content on aletheia-core." (This node is `orchid-flow`; see the diagnosis — the suite and the instrument ran here, and are to be re-run on aletheia-core.)
**Status of this note:** written and committed **before the fix** (git history: this note, the instrument and the raw before-data are the first commit; the fix is the second). Part 1 is the measurement of record. Part 6 (after) is appended by the fix commit.

---

## 1. The before-split at 168 (PIN-168-1 — measured, unfixed code)

### 1.1 The instrument (one instrument, before and after)

`builds/demo336/probe-168-arrival.mjs` — the played path, no change to the game source:
fresh Chrome → load the served tree over http → bypass the splash → stage at the Arrival meadow
(8,8) facing north → **real key events** `1`,`6`,`8` (the tune) → real `W` held to walk through the standing
ring and bore (the transit ends in `crossThroughRift` → `doCross`) → settle 4.5 s.

It records, from outside the game:

* **T0** — the instant `state.realm` is assigned the destination inside `doCross` (a setter hook installed on the state object; it is `doCross`'s first statement after `flashPortal`).
* **the frame series** — `requestAnimationFrame` timestamps from before the keying until the end of the settle window.
* **long tasks** — `PerformanceObserver("longtask")`.
* **a V8 CPU profile** (sampling, 100 µs) across the crossing, aligned to `performance.now()` by a calibration spin; the split below is *inclusive time per named function* on the stack in the window.

**Arrival time (the quantity PIN-168-2 bounds)** is **T0 → the first responsive frame**: the first frame at or after T0 that starts a run of 3 consecutive frames each ≤ `max(1.5 × the machine's own steady frame interval, 50 ms)`, where the steady interval is the larger of the pre-crossing median and the destination's own settled median. It is relative to the machine it ran on, so a software renderer cannot make a bound unreachable. With a hitch at T0 it is the length of the frozen screen.

**Environment (stated, not hidden):** headless Chromium 1248 with SwiftShader (software GL), 1280×800 — the same renderer the repo's own e2e uses on this fleet. Software GL makes the *shader link* inside the first render of any new material slow (it is synchronous and runs on the CPU); a GPU driver links the same programs in a fraction of that. Absolute milliseconds below are therefore **this instrument's**; the *split* (what is synchronous, what is not) and the before/after ratio are what carry. The consumer's hardware run is the place a GPU number appears.

**Flake, recorded (not fixed here):** the crossing itself does not always complete in this instrument — 6 of 15 attempts at 168 crossed on the unfixed tree (5 of 10 on the fixed one; on the two earlier bases about half each — the rate varies batch to batch and does not track the fix). In a failing attempt the fox walks through the ring's position and on, ending ≈ 23 blocks north of it, not in transit, the ring still standing and armed, feet below the ring's plant level — consistent with CAND-FH-1 / CAND-FH-9 from Harvest 1 and 2 (the fox's feet one block off the ring's plant level, so the walk-through is not taken as an entry). Giving every attempt its own browser ports and a gap did not remove it, so it is not a relaunch artifact. A run that does not cross is not a measurement and is retried; every number below is from a run that crossed. The walk steers at the ring while approaching it (the e2e's `aimAtRing` idiom), never once in transit; steering ends before the bore and is outside the measured window.

### 1.2 The before-split, at 168 (six crossed runs, one fresh browser each, unfixed tree)

| Component (inclusive ms, between T0 and the first responsive frame) | six runs | **median** |
|---|---|---|
| **`syncViewports`** — the Workshop's pane views, built and rendered synchronously inside `doCross` (via `identityEnterRealm`) | 704, 710, 759, 695, 643, 622 | **704** |
|   of which far-scene build (`buildViewportPaneView`: nine chunk meshes + critters + items, per pane) | 285, 263, 274, 253, 248, 262 | 263 |
|   of which each pane's first render (the remainder: `renderViewportPane` — a first render pays the shader link) | (= `syncViewports` − build) | ≈ 441 |
| `applyRealmSky` (the realm's star field + sky; in `doCross`) | 80, 82, 91, 89, 131, 86 | 89 |
| `doCross` everything else (sound, toasts, log, banter, state) | — | ≈ 4 |
| **`showRiftEnd`** — the return ring and its **live view** (`buildPortalView`: nine chunk meshes; + a first render of ≈ 4 ms), in `crossThroughRift` | 273, 251, 239, 275, 320, 250 | **273** |
| first frame's own scene render (`renderFrame` → `WebGLRenderer.render`; the new realm's materials) | 462, 462, 444, 438, 439, 457 | 457 |
| `chunkMaintenance` (the frame) | 55, 58, 55, 58, 60, 169 | 58 |
| everything else in the blocked task (garbage collection, small frame work) | — | ≈ 142 |
| **the crossing's own blocked task** (the long task that starts at T0) | 1732, 1711, 1763, 1697, 1806, 1637 | **1732** |
| **arrival time, T0 → first responsive frame** | 1721, 1722, 1745, 1681, 1733, 1864 | **1733** |
| worst long task *after* the arrival (the frames that follow) | 84, 71, 77, 75, 86, 82 | 82 |

Six crossed runs, each in its own fresh browser, on the unfixed tree (demo336 before the fix = demo335).

(The raw per-run files and CPU profiles are committed under `evidence/before-168/` and `evidence/before-control/` (profiles gzipped; `gunzip -k` them, then `node builds/demo336/probe-168-summary.mjs <dir> before-168` reproduces this table.)

**Reading.** At 168 the arrival freezes the screen for **≈ 1.6 s**. Of the ≈ 1.6 s: `syncViewports` ≈ 680 ms and `showRiftEnd`'s return-ring view ≈ 255 ms are **Workshop-specific synchronous work that is not needed to *stand* in the room** — the panes are pictures *on the walls* of the room, and the return ring's view is a picture *in a disc*. The first frame's own render (≈ 400 ms) and `applyRealmSky` (≈ 85 ms) are the room itself.

### 1.3 The control portal (what an ordinary crossing costs on the same instrument)

Portal 149 → Ashfall, the repo's own control crossing (the bridge tune; three crossed runs): the crossing's blocked task **1181 / 1355 / 1150 ms (median 1181)**; first frame after T0 at 1192 / 1345 / 1160 ms (**median 1192**); arrival (first responsive frame — Ashfall's own frames settle slower than the Workshop's) 1445 / 1233 / 1922 ms. Its components: `doCross` ≈ 187 ms (`applyRealmSky` ≈ 182), `showRiftEnd` ≈ 428 ms (the return ring's view build ≈ 250), the first scene render ≈ 410 ms. **An ordinary crossing already freezes the screen ≈ 1.2 s on software GL; 168 freezes it ≈ 350 ms longer than that because the Workshop adds the pane builds and renders.** (Ordinary crossings are out of this item's scope — PIN-168-4 holds them unchanged.)

## 2. The named arrival-time bound (DERIVED)

**BOUND-168 = 1000 ms**, measured by the instrument above, on the played path, as T0 → first responsive frame.

Derived, not invented: (a) **≤ the control portal's own freeze on the same instrument** (first frame after T0 at 1192 ms median, blocked task 1181 ms, §1.3) — 168 must carry no lag that an ordinary crossing does not; (b) **1 s is the standard limit for keeping a user's flow of thought uninterrupted across a transition** (response-time guidance, Miller 1968 / Nielsen 1993), and Will's report is of exactly this class — "significant lag". The bound is a number on *this* instrument; the consumer's hardware run reads the same quantity with the same probe and is expected to sit well under it.

## 3. Which components leave the arrival frame, and where they go

Nothing is removed. Everything built synchronously is still built; it lands in the frames after the crossing.

| Component | Before | After |
|---|---|---|
| **The Workshop's pane views** (far scene ×9 chunks, critters, items, render target, first render, the picture, registration) | all, synchronously, in `syncViewports` (inside `doCross`) | `syncViewports` builds only the **frames** (four bars each, hidden) and queues one **job per listed viewport**. A job builds its far scene in small steps (two per chunk), then — in one step — renders it, adds the picture, registers the pane (so it becomes aimable / steppable) and shows the frame. |
| **The return ring's live view** (nine chunk meshes, critters, items, render target, first render) | synchronously in `showRiftEnd` | at a **Workshop arrival only**, the ring stands at once with the tinted disc a failed view has always worn; its view is built **in the same small steps** by a queued job and installed in one step (portal view, render target, the disc's picture, `viewOk`, first render). Every other crossing builds it at once, as before. |
| `applyRealmSky`, the room's own first render, sound, log, banter, state, toast | on the arrival frame | **unchanged — on the arrival frame** (these are the room) |

**Where they go.** One queue of generators, `arrivalQueue`, drained by one call, `stepArrivalWork()`, placed in `animate()` ahead of `renderFrame`. Each frame drains as many steps as fit **`ARRIVAL_BUDGET_MS = 12`** (at least one per frame, so nothing starves). An empty queue is a single length test per frame. **No timer, no `setInterval`, no polling loop, no new `requestAnimationFrame` — the work rides the frame that already exists (CPU discipline: nothing burns CPU at rest).**

## 4. What guarantees nothing arrives half-built for the player

1. **A frame is invisible until its picture exists.** The frame group is created hidden; the job's last step renders the pane, adds the picture mesh, registers the pane and *then* sets it visible — all in one synchronous step. No frame frame ever shows without its picture; the player sees each frame appear whole.
2. **A frame is not aimable, steppable or listed as a live pane before then.** `viewportMeshes` and `viewportPanes` (everything `viewportAimed`, `viewportStep`, `viewportState().panes` read) are pushed only in that last step.
3. **A build that cannot finish hangs an empty frame** (the EE 2367 D3 precedent — a failed pane view): the frame shows, nothing is registered, the other panes still build.
4. **The return ring wears the no-view disc until its view lands whole** (`viewOk` is false until the portal view, the render target and the disc's picture are all installed together). The transit's own disc reads `viewOk` the same way it always has.
5. **Cancellation is clean.** Every `syncViewports` bumps a sync generation and empties the queue *before* it disposes anything; a job from an older sync ends itself at its next step, and releases its half-built far scene (`try/finally`). Leaving the Workshop mid-build leaves nothing registered, nothing visible and nothing leaked. The ring's job installs only if the rift it was built for still stands and no viewport look holds the singleton.
6. **The room's content is untouched.** `toggleCrafting`, `craftingTableAimed`, `renderCrafting` and `craftingTableSpotsFor` are byte-identical (pinned by sha256); the tables, the lights, the identity record and every state field are exactly as before. The probe's settle check reads the room after the deferred work lands and compares it with the unfixed tree (§6).
7. **A control crossing is byte-unchanged.** `doCross`, `buildPortalView`, `stepViewportPanes`, `renderViewportPane`, `disposeViewportPanes`, `riftStep`, `flashPortal` are byte-identical to the pre-fix tree (sha256); `crossThroughRift` differs by one argument, which is `false` for every realm but the Workshop. `world.js` is untouched.

## 5. The pins restated

| Pin | Where it lives | Status |
|---|---|---|
| **PIN-168-1** the before-split at 168 is measured and recorded (component names + ms) before the fix is written | this note §1; raw data `evidence/` | **met (this commit precedes the fix commit)** |
| **PIN-168-2** post-fix arrival ≤ BOUND-168 (1000 ms), same instrument, same path | `probe-168-arrival.mjs`; §6 and the MR entry | measured after the fix |
| **PIN-168-3** deferred work completes — the Workshop is fully functional once it settles | `lag168-pins.mjs` 3a–3r in the unit suite (the real `syncViewports` / `viewportPaneJob` / `riftViewJob` bodies run with scope doubles); the probe's settle check on the real room | unit-green; played settle check §6 |
| **PIN-168-4** a control portal's arrival is unchanged | `lag168-pins.mjs` 4a (sha256 byte identity) and 4b; control probe §6 | unit-green; played control §6 |
| **PIN-168-5** the item's own unit section is green in-tree | `lag168-pins.mjs` in `test3.mjs`; 24 pins, 22 fail on the pre-fix tree (the 2 that pass are byte-identity guards) | green before merge-ready |

## 6. After the fix (PIN-168-2, PIN-168-3, PIN-168-4 — measured; same probe, same path, the final tree)

Five crossed runs at 168 (`evidence/after-168/`; gunzip the profiles, then `node builds/demo336/probe-168-summary.mjs <dir> after-168`).

| | before (6 runs, median) | **after (5 runs, median)** |
|---|---|---|
| **arrival, T0 → first responsive frame** | 1733 ms (1721, 1722, 1745, 1681, 1733, 1864) | **755 ms (765, 804, 755, 719, 666)** |
| the crossing's own blocked task | 1732 ms | **743 ms** (755, 812, 743, 735, 675) |
| `syncViewports` on the arrival frame | 704 | **1** (the frames + the queue only) |
| `showRiftEnd` on the arrival frame | 256 | **1** (the ring only; its view is a queued job) |
| `applyRealmSky` | 89 | 112 (unchanged code; spread) |
| first frame's own scene render | 457 | 405 (unchanged; spread) |
| deferred, spread over the next ≈ 2.9 s (`stepArrivalWork`) | 0 | 533: pane far-scene build 222 · pane first render 71 · return-ring view build 235 · its first render 20 |
| worst long task *after* the arrival | 82 | 136 (the first renders' shader links, once — see the diagnosis) |
| **BOUND-168 (1000 ms)** | **FAIL** (all 6 over; 1681–1864) | **met** (all 5 under; worst 804) |

**PIN-168-2 met: post-fix arrival at 168 is 755 ms median, 804 ms worst — ≤ 1000 ms — and 56 % under the unfixed 1733 ms**, measured by the same instrument on the same played path.

*An intermediate cut is recorded, not hidden.* On the previous base (demo329) the first version queued one **chunk** per step; it measured 967 / 995 / 957 / 659 / 627 ms (median 957; `evidence/after-168-first-cut-on-demo329/`) — inside the bound but at the edge of it, because a chunk's terrain-and-mesh step (≈ 25–30 ms) on top of a ≈ 60 ms frame produced ≈ 100–130 ms frames right after arrival, which broke the 3-frame clean run. Splitting each chunk into two steps (terrain, then mesh) roughly halves the step and gave the figures above. Same work, same total.

**PIN-168-3 (the room, after the deferred work settles).** The probe reads the room 4.5 s after the crossing, on the fixed and the unfixed tree: realm; the viewport list (a fresh identity lists one frame, the plain frame to Nova); the pane live and rendered once; the return ring's `viewOk` and portal view; both crafting-table spots (`{bx 5, bz 8}`, `{bx 11, bz 8}`); the crafting panel opening and closing; the workshop lights. **One distinct state on the unfixed tree (6 runs) and one on the fixed tree (5 runs), and they are equal.** Everything the unfixed arrival built is present on the fixed tree; the deferred pieces were all landed by +2.84–2.97 s on every run (`settledAtMs`).

**PIN-168-4 (a control portal's arrival).** (a) The control path's code is byte-identical — `doCross`, `buildPortalView`, `stepViewportPanes`, `renderViewportPane`, `disposeViewportPanes`, `riftStep`, `flashPortal` are sha256-pinned to the pre-fix tree; `world.js` is untouched; the one changed line in `crossThroughRift` passes `deferView: false` for every realm but the Workshop. (b) Played, portal 149 → Ashfall, same instrument, unfixed vs fixed (3 runs each): the deterministic components are **the same** — `doCross` 180 ms vs 176 ms, `applyRealmSky` 176 vs 173, `showRiftEnd` 424 vs 415; the crossing's blocked task is 1181 ms vs 1167 ms and the first frame after T0 at 1192 ms vs 1144 ms — equal within the control's own run-to-run spread (the unfixed runs alone span 1150–1355 ms). The fix neither helps nor hurts an ordinary crossing, which is the claim.

The first commit of this branch (`4761fcf`) carries §1–§5 and the unfixed tree: the before-split precedes the fix in history.
