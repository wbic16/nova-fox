# DIAGNOSIS — PORT-168LAG: the arrival hitch at portal 168 (port-check #17) — EE 4878, 2026-12-15

Seat: claude-scroll-central. Base: `exo` 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91. Branch: `ee4878-port-168lag`.
Ruling of record (Will, EE 3046, verbatim): "significant lag getting into the workshop at 168".
Mechanism class of record (CAND-FH2-3): synchronous arrival work in `doCross`; the split at 168 was UNKNOWN. It is measured below and was not assumed.

## 1. Instrument

`builds/demo369/probe-168lag.mjs` (added on this branch). It drives the **real** crossing in headless Chromium (chromium-1248, SwiftShader CPU GL, 1280×800) on scroll-central (16 cores):

- key the 168 tune → the standing rift opens → hold ArrowUp into the ring → `beginTransit`;
- once the transit stands, the fox is set at `along = TUNNEL_LEN − 2` on the bore's own axis (lat 0). The next frame's `transitStep` crosses through the shipped `crossThroughRift → doCross`. This is a walk-completion shortcut only: the headless fox stalls partway down the bore, so the walk itself is not measured. The crossing code path is untouched.
- **frame gaps**: an in-page rAF recorder. *Crossing frame* = the gap from the last frame in the old realm to the first frame that sees the Workshop. That frame ran `transitStep → doCross` and then `renderFrame`.
- **split**: CDP Profiler at 100 µs sampling over that frame, with one level of drill-down into the named functions.
- `SEASON=n` seeds the life's visited list with n realms before boot, so n viewport panes hang in the Workshop (`viewportList`): 1 = a fresh player, 6 = a seasoned one. The control crossing is `TUNE=149 TARGET=ashfall` (the bridge tune).

Before = pristine base tree (`git worktree` at 448a64f). After = this branch. Same probe, same path, same node. Runs were sequential, 3 per cell. Absolute milliseconds are SwiftShader (CPU rasterisation) and are inflated against a real GPU. The claim rests on the split and the before/after ratio.

## 2. Before — the split at 168 (by component)

Crossing frame into the Workshop, base tree (normal frames before the crossing: median 21–38 ms):

| component (inside the crossing frame) | 1 pane (fresh), run 1 | 6 panes (seasoned), run 1 |
|---|---|---|
| **`doCross → identityEnterRealm → syncViewports`** (Workshop only) | **737 ms** | **8586 ms** |
| … of which `ensureNeighborhood → getScroll` (pane destinations' scrolls) | — | 4900 ms |
| … the rest: 9 `genChunk` + 9 `buildChunkMesh` per pane, critters/items, first pane render | exploratory run: `genChunk` 135 + `buildChunkMesh` 148 + first pane render 365 | the remainder |
| `crossThroughRift → showRiftEnd` (the far ring + its portal view; every crossing) | 755 ms | 673 ms |
| `doCross → applyRealmSky` (every crossing) | 85 ms | 139 ms |
| `renderFrame` (first main render of the new realm; every crossing) | 469 ms | 490 ms |
| garbage collector | 163 ms | 1567 ms |
| `chunkMaintenance` | 66 ms | 89 ms |
| **crossing frame, 3 runs** | **2542 / 2984 / 2816 ms** | **11640 / 11693 / 11506 ms** |

`syncViewports` across the 3 runs: 737 / 827 / 1038 ms (1 pane); 8586 / 8812 / 8583 ms (6 panes).

**Mechanism.** `doCross` calls `identityEnterRealm("workshop")`, which calls `syncViewports()`. For **every** viewport (one per realm visited this life, plus the golden one after a death), that synchronously ran `buildViewportPaneView`:

1. raise the destination's 3×3 scroll neighbourhood;
2. generate and mesh its 3×3 chunks;
3. build its critters and items;
4. render it once into its pane render target.

All of it ran in the crossing frame. The hitch is Workshop-only, and it **grows with play**: from ~0.7–1 s for a fresh player to ~8.6–8.8 s at six panes under this instrument. That matches "significant lag getting into the workshop".

The other components (`showRiftEnd`, `applyRealmSky`, the first main render, GC) run on **every** crossing. The control measurement in §4 confirms it.

## 3. The cut

`builds/demo369/game3.js` only (plus rebuilt outputs). Nothing is removed, and nothing about the Workshop's content, tables or state changes.

- **The frames still hang in the crossing frame.** `syncViewports` builds each viewport's frame bars exactly as before and adds them to the room, so the arc is whole at arrival.
- **Each pane's live view is queued as 20 steps** onto `viewportBuildQueue`:
  1. resolve the destination (`viewportPaneDest`, the shipped EE 1984 expression, factored out);
  2. nine steps, one `sub.getScroll` each: `ensureNeighborhood`'s own calls, in its order;
  3. nine steps, one `genChunk` + `buildChunkMesh` each, with the shipped options;
  4. the assembly: the shipped `buildViewportPaneView` takes over the prebuilt chunk meshes (a mismatched hand-over is released and built inline), then the render target, inner pane, `viewportPanes`/`viewportMeshes` push and first `renderViewportPane`. The empty-frame rule on failure is unchanged (EE 2367 D3).
- **The drain.** `stepViewportBuilds(now)` runs from `renderFrame`, the existing per-frame tick. There is no new loop, and an empty queue costs one length check, so nothing burns CPU at rest. It runs `VIEWPORT_BUILD_STEPS_PER_FRAME = 1` step per frame, and never in the frame that queued it: `renderFrame`'s `now` was read before the crossing ran, so `now <= viewportBuildAfter`.
- **Re-sync.** Leaving, a rescue or a re-entry drops pending steps and releases their unused chunk meshes.
- **Debug surface.** `viewportState().pendingBuilds` reports the queue depth; 0 means the room has settled.

## 4. The bound (DERIVED) and the after-numbers

**BOUND-168.** Derived from two things:

- the control: a Workshop arrival should cost what any realm arrival costs;
- EE 2367's frame-locked refresh: ONE pane re-render per frame.

The bound has two parts:

- **(a)** The crossing frame into 168 runs **zero** pane-build work. Its Workshop-specific work is hanging the frames, **≤ 5 ms** (measured max 3.8 ms at 6 panes).
- **(b)** Every later frame runs **at most one** build step: one scroll raise, or one chunk gen+mesh, or one pane assembly with its first render.

Part (a) and the work form of (b) are pinned by executing pins (§5). The millisecond form of (a) is measured here.

| crossing frame | before | after |
|---|---|---|
| 168, 1 pane | 2542 / 2984 / 2816 ms (median **2816**) | 1497 / 1940 / 1614 ms (median **1614**) |
| 168, 6 panes | 11640 / 11693 / 11506 ms (median **11640**) | 1683 / 1651 / 2050 ms (median **1683**) |
| `syncViewports` inside it | 737–1038 ms (1) · 8583–8812 ms (6) | 0.2–0.6 ms (1) · 0.3–3.8 ms (6) |
| **control: 149 → Ashfall** (6 visited) | 1795 / 1907 / 1702 ms (median 1795) | 1546 / 1977 / 1486 ms (median 1546) |

After the cut, the 168 crossing frame sits in the control crossing's band. It is made of the same every-crossing components: `showRiftEnd` 706–922 ms, first main render 454–515 ms, `applyRealmSky` 60–85 ms.

The control is unchanged within run-to-run noise. Its profile shows no viewport work on either tree, because `identityEnterRealm` reaches `syncViewports` only for the Workshop.

**Settling.** The deferred work completes. In every after-run, all listed panes are live and rendered with `pendingBuilds` 0:

- 1 pane: settled in 1.6–2.4 s wall, at ~20 steps;
- 6 panes: settled in 9.5–12 s wall, at 120 steps, with SwiftShader frames of ~80 ms. On a 60 Hz real GPU this is ~2 s (an estimate; no GPU node was measured).

A pane is not aimable or steppable until its assembly step lands, exactly as a failed pane never was. The fox wakes 4.6 blocks from the arc.

## 5. What remains (named, not fixed here)

- **Atomic steps.** One step can still be long, because a single `getScroll` of a never-raised realm cannot be subdivided by deferral. The worst post-arrival frame after the cut was 971–1153 ms (6 panes, one scroll raise) and 139–720 ms (1 pane, the assembly's first pane render with its shader compile). Before the cut, all of that work sat inside the crossing frame.
- **The every-crossing floor.** The 1.5–2 s crossing floor under SwiftShader is `showRiftEnd` (the return ring's portal view: its own 3×3 far scene) plus the first main render and `applyRealmSky`. It is identical on the control portal. The brief keeps a control portal's arrival unchanged, so it is out of this unit. It is the next candidate for the general crossing-hitch class (CAND-FH2-3).

## 6. Contract evidence

- **Unit suite** (`node test3.mjs` in `builds/demo369`), run twice on this tree: **4547 passed, 95 failed** on both runs, with identical check-by-check output.
  - The 95 are the base's 94 pre-existing failures, unchanged by name, plus the new `PIN-168L-B: the baseline tree demo368 is present…`. Every one of the 95 is a "baseline tree demoNNN is present" check, or a check that needs one (demo306–demo368 are not on this node, hub down).
  - At base 448a64f the same suite on this node is 4542 passed, 94 failed.
  - The 5 new passing checks are PIN-168L-1…5. **The suite is therefore not green on this node, at base or on this branch, for the off-node baselines alone.**
- **New pins** (`builds/demo369/port168lag-pins.mjs`, wired into test3.mjs). They EXECUTE the tree's own extracted viewport section, `renderFrame`, `identityEnterRealm` and `identityLeaveWorkshop`, frame by frame in animate()'s order, with counting stubs and the real identity.js:
  - **PIN-168L-1** — crossing frame does zero pane work;
  - **PIN-168L-2** — ≤ 1 scroll / chunk / assembly in any frame;
  - **PIN-168L-3** (GUARD) — the room settles whole: same panes, list order, the 3×3 chunks around each destination, live, rendered, inner pane on its own RT, quiet at rest;
  - **PIN-168L-4** (GUARD, control portal) — a Logos crossing does no viewport work;
  - **PIN-168L-5** (GUARD) — leaving mid-build stops the build and releases every chunk mesh built.

  On the pre-fix tree, staged as `builds/demo368` and run through the suite's own wiring, PIN-168L-1 and -2 **FAIL by name**: the crossing frame builds 4 destinations, 32 scrolls, 36 chunks, 4 assemblies and 5 pane renders. The guards pass: PIN-168L-B, -BG and -BR (the settled room is identical on both trees) all pass. The staged copy is the pristine base demo369 (448a64f), the pre-fix tree; the real demo368 is off-node.

  Mutation check: removing the drain, the same-frame guard or the re-sync release, raising the steps-per-frame to 4, or putting the scroll raises back into one step — each fails a named pin.
- **Build.** `lite.html` loader hash regenerated by `python3 build3.py --lite` (`phextSha256`/bytes changed). The build at base reproduces the committed outputs byte-identically, so the built diff is this edit only.
- **NF_SHIP_EE.** `NF_SHIP_EE:4517` appears exactly once in game3.js and is unstamped (not changed).
- **e2e harness rider** (`cdp_test3.mjs`): the F-GAME-125 legs wait for `viewportState().pendingBuilds === 0`, up to 30 s, after each Workshop arrival (the 168 leg, the return for the golden frame, and the rescue) before reading panes. The legs' conditions are unchanged. The full e2e was **not run** on this node.
