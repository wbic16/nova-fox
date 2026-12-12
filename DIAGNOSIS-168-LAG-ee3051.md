# DIAGNOSIS — 168-LAG (EE 3051): the arrival into the Workshop at portal 168

**Seat:** claude-orchid-flow — a **Sonnet 5.5** seat. The brief says "Model: Opus. If your console reports Sonnet, say so in your first line": it did, and I said so in my first line of the session. Built anyway, as instructed.
**Feedback carried (Will, played at EE 3046, verbatim):** "significant lag getting into the workshop at 168". Rule 12: feedback is authorization.
**Standing approval carried:** Will, 2026-12-02, verbatim: "Go ahead: build and test nova-fox repo content on aletheia-core." **Where this ran:** this node is `orchid-flow`; the brief's `~/nf-repo` on aletheia-core is the clone I already held here (from the earlier M2 item). The unit suite and the arrival instrument ran **here**. Re-run both on aletheia-core before trusting the numbers as gate input.
**Producer only:** nothing staged, no NF_SHIP_EE stamp (the tree carries the inherited `"NF_SHIP_EE:3086"` token, exactly once), awsbox untouched. Jenkins e2e and stress rung 4 are BLOCKED at producer level — the consumer runs the gate.
**Base:** exo head `fc8d397`, newest tree **demo335**. Exo moved three times while I worked (`2e05ec3` → `ab15f27` → `88e0a9a` → `fc8d397`: WATER, WHISTLER-REWORK, SCENT-SPACED, GUARDIAN-DORMANCY, ACTIVE-SLEEP, KEYFRAME-ANIM, DARK-BASE, SLIDE-ON-PICKUP, SPARKS landed as demo327–335). The item was **re-based onto demo335 and everything below was re-measured on it**; the three earlier bases (demo326, demo329, demo334) gave the same split within noise (SPARKS makes the first frame's own render ≈ 80 ms dearer), and the arrival functions are byte-identical in all four.

## 1. What the lag is (PIN-168-1 — measured before any fix)

Mechanism class from Harvest 2 (CAND-FH2-3): synchronous arrival work in `doCross`. Its cost split was UNKNOWN there. Measured here **at 168**, on the played path (real key events: the tune `1`,`6`,`8`, then a held `W` through the ring and bore), unfixed code, six crossed runs, one fresh browser each, on demo335's code:

* The screen freezes for **≈ 1.7 s** at the crossing (blocked task median 1732 ms; arrival, T0 → first responsive frame, median **1733 ms**).
* **Not** the 168 tune, not the bore, not the table setup: the Workshop's two crafting tables are table *spots* and cost nothing at arrival. The split (inclusive ms, median): **`syncViewports` 704** (the Workshop's pane views — a far scene of nine chunk meshes + the pane's first render, built synchronously inside `doCross` via `identityEnterRealm`) · **`showRiftEnd` 273** (the *return ring's live view* — nine more chunk meshes, built synchronously in `crossThroughRift`) · the first frame's own scene render 457 · `applyRealmSky` 89 · `chunkMaintenance` 58 · garbage collection and small work ≈ 153.
* So **≈ 975 ms of the ≈ 1.7 s is two pictures** — the pane view on the Workshop's wall and the live view inside the return ring's disc. Neither is needed to *stand* in the room; both were built before the first frame. That is the item.
* **Not assumed from the general split:** the control crossing (portal 149 → Ashfall) on the same instrument is ≈ 1.2 s on its own and its split differs (no panes; `showRiftEnd` 424, `applyRealmSky` 176, first render ≈ 403). 168 is ≈ 550 ms worse than an ordinary crossing precisely by the pane builds and renders. Ordinary crossings are out of scope; PIN-168-4 holds them unchanged.

Full table, instrument definition, the bound's derivation and the guarantees: `nova-fox-restructure/playtest-fix-ee3051/DESIGN-168-LAG-ee3051.md` (committed in the first commit of this branch, `4761fcf`, before the fix).

## 2. The fix, in one paragraph

Nothing is removed; the two pictures are built in the frames after the crossing. `syncViewports` now builds only the frame bars (hidden) and queues one **job per listed viewport**; a job builds its far scene in small steps (two per chunk: terrain, then mesh — one shared generator, `farSceneSteps`), then — in one step — renders it, adds the picture, registers the pane (so it becomes aimable and steppable) and shows the frame. At a Workshop arrival **only**, `showRiftEnd` stands the ring with the no-view disc and queues a job that builds the return ring's view in the same small steps (the same shared generator) and installs it whole. One queue, one `stepArrivalWork()` call in `animate()` ahead of `renderFrame`, a 12 ms budget a frame (at least one step, so nothing starves). No timer, no polling loop, nothing at rest but one `length` test. `world.js` is untouched.

## 3. Results (same instrument, same path, final tree)

Arrival, T0 → first responsive frame, five crossed runs: **765 / 804 / 755 / 719 / 666 ms, median 755 ms — against 1733 ms before (−56 %)**; every run under the DERIVED bound (BOUND-168 = 1000 ms, DESIGN §2), worst 804 ms. The crossing's own blocked task: 755 / 812 / 743 / 735 / 675, median 743 ms (before 1732). Crossing-synchronous work after the fix: `doCross` 119 ms (`applyRealmSky` 112) + `showRiftEnd` 1 ms + `syncViewports` 1 ms; what remains on the arrival frame is the room itself (first scene render ≈ 498 ms, sky ≈ 112 ms).

The deferred work totals ≈ 533 ms (pane far-scene build 222, pane first render 71, return-ring view build 235, its first render 20) and lands across the next ≈ 2.9 s (every run had all of it by +2.84–2.97 s).

**An intermediate cut, recorded:** on the previous base (demo329) the first version queued a whole chunk per step and measured 967 / 995 / 957 / 659 / 627 ms (median 957) — inside the bound but at its edge, because a ≈ 25–30 ms chunk step on top of a ≈ 60 ms frame made ≈ 100–130 ms frames that broke the clean-run test. Splitting a chunk into two steps (terrain, then mesh) gave the figures above. Raw data: `evidence/after-168/`, `evidence/after-168-first-cut-on-demo329/`.

**PIN-168-3, played:** after the deferred work settled, the room read by the same probe on the unfixed and on the fixed tree is **identical** — realm, viewport list (1 entry for a fresh identity: the plain frame to Nova), the pane live and rendered once, the return ring's `viewOk` and portal view, both crafting-table spots `{bx 5, bz 8}` and `{bx 11, bz 8}`, the crafting panel opening and closing, the workshop lights. (6 unfixed runs vs 5 fixed runs: one distinct state each, equal.)

**PIN-168-4, played:** control 149 → Ashfall, unfixed vs fixed (3 runs each), same instrument: the deterministic components are equal (`doCross` 180 vs 176 ms, `applyRealmSky` 176 vs 173, `showRiftEnd` 424 vs 415); the blocked task 1181 vs 1167 ms and the first frame after T0 at 1192 vs 1144 ms, inside the control's own run-to-run spread (the unfixed runs alone span 1150–1355 ms). The control path's code is byte-identical (sha256 pins).

## 4. Honest limits (read these before the numbers)

1. **The instrument is software GL.** Headless Chromium 1248 on SwiftShader: a program link on first use is synchronous CPU work and is a large part of both the before and the after (`getProgramInfoLog` / `getShaderInfoLog` inside a first render). A GPU driver links the same programs in a fraction of that. The *split* and the *ratio* carry; the absolute milliseconds are this fleet's software renderer's. The consumer's hardware read of the same probe is the number that should be quoted to Will.
2. **Some hitch remains after the arrival.** The deferred first renders pay their shader links (once); the worst long task after the arrival is **136 ms median (114–147)**, against 82 ms before the fix. That is a small, real hitch in the first ≈ 3 s in exchange for the 1.6 s freeze — judge it by hand. (A link cannot be cut below one link without removing work.)
3. **A fresh identity has one pane** (the plain frame to Nova). A returning player with more lives lists more frames; the unfixed cost grows with each (build + render), the fixed arrival does not (each is its own queued job). The golden / rescue visit (several panes) was exercised by the unit harness (3 panes, the golden one held) and by the existing e2e leg, **not played by my probe**.
4. **What a player now sees:** the Workshop appears ≈ 0.65 s after the crossing (was ≈ 1.6 s); the wall frame and the return ring's picture arrive whole ≈ 1–2.9 s later (a frame is invisible until its picture exists); until the ring's view lands it wears the tinted no-view disc a failed view has always worn. Not looked at by a human; no screenshots were taken.
5. **The crossing does not always complete in this instrument — recorded, not fixed, not this item's:** 6 of 15 attempts at 168 crossed on the unfixed tree and 5 of 10 on the fixed one (on the two earlier bases about half of the attempts crossed on either side — the rate varies batch to batch and does not track the fix). In a failing attempt the fox walks through the ring's position and on, ending ≈ 23 blocks north of it, not in transit, the ring still standing and armed, feet below the ring's plant level — consistent with CAND-FH-1 / CAND-FH-9 (Harvest 1 and 2: the fox's feet one block off the ring's plant level). Own ports and a gap per attempt did not remove it. Only runs that crossed are measurements. I did not isolate the dy cause; I only record the symptom.
6. **Ordinary crossings are ≈ 1.2 s too** (control) — `showRiftEnd`'s view build and the first render of any new realm. Out of scope here; the same queue could carry it. Offered, not done.
7. **Interactions to know:** a walk back through the return ring started before its view lands builds the bore's far disc from `viewOk` at that moment (the tinted disc, as a failed view would) — only inside the first ≈ 3 s after arrival. A viewport look started before the ring's job finishes owns the singleton portal view; the job then ends without installing (pinned).
8. **e2e legs that read panes right after a Workshop arrival would now race the deferred landing.** `cdp_test3.mjs` (the F-GAME-125 leg) is changed to wait for the panes before each read/aim (three named insertions, `settle125`); the consumer runs the gate and should watch those three legs. No other probe in the tree reads panes.

## 5. Interpretations I had to make

* **"The design's named bound"** — the design (this branch's DESIGN §2) names it: 1000 ms, T0 → first responsive frame, DERIVED from the control crossing's own freeze (1192 ms median first frame, 1181 ms blocked task) and the 1 s flow-of-thought limit.
* **"The played path"** — real key events through the page's own handlers in headless Chrome over CDP, the repo's own e2e idiom, not the MCP server and not a browser GUI. The walk steers at the ring only while approaching it.
* **"Rebased onto the exo head plus every earlier-queued MR's delta in log order"** — I based on exo head `fc8d397` and its newest tree, demo335, which already carries every earlier-queued MR I had found as the consumer landed them in log order: WATER (demo327), WHISTLER-REWORK (328), SCENT-SPACED (329), GUARDIAN-DORMANCY (330), ACTIVE-SLEEP (331 — the branch I had earlier named as not yet landed), KEYFRAME-ANIM (332), DARK-BASE (333), SLIDE-ON-PICKUP (334), SPARKS (335). So the composition is **done by the landing, not by me**. `ee3051-story-next` is a same-EE parallel branch, not on exo and not earlier-queued; I did not look at it. This branch was force-pushed once (my own branch, whose first push was on the older base `2e05ec3`, to carry the re-base onto the moved exo head; the push used a lease so it could only replace my own earlier tip).

## 6. Pre-existing pins and harness lines changed (all named in place)

| Where | Change | Why |
|---|---|---|
| `test3.mjs` light pins (`portalSeg` / `paneSeg`) | segment markers follow `function* buildViewportPaneView` | the pane builder is now a generator |
| `test3.mjs` F-GAME-125 block | `sv125` slice starts at `function* viewportPaneJob(` (still ends at `viewportAimed`); `bpv125` starts at the generator; `step125` ends where the arrival queue begins; the rift-disc `portalRT.texture, side: DoubleSide` count 2 → 3 (two pins) | the pane's build/push/render now live in the job directly above `syncViewports`; `riftViewJob` is the third site, the same picture. **The claims are unchanged** — one build, one push, one render per listed viewport, the same DoubleSide portalRT discs |
| `cdp_test3.mjs` F-GAME-125 leg | `settle125` (wait for the deferred pane views) before three reads | the e2e leg must not race the deferred landing |

`world.js` and `l6-pins.mjs` are byte-identical to demo335 (no world.js sha256 pin moved, and PIN-SLEEP-5's "the L6 pin set stands unmodified" guard — new on this base — holds). The two deferred builders share **one** far-scene generator, `farSceneSteps`, so the `new THREE.DirectionalLight(` count in `game3.js` stays at 3 (a first draft had a stepwise copy and a count of 4, which would have needed a re-pin of `l6-pins.mjs`; the shared generator removes the duplicate instead).

## 7. BLOCKED by name

Jenkins e2e; stress rung 4; any hardware-GL / human-eyes read of the arrival; the suite and the probe on aletheia-core. Nothing was staged, stamped, merged or deployed.

## 8. Platform / permission prompts

One command of mine was **denied by the built-in safety check** (not by a person): an `rm -f $W/*` I issued to clear scratch measurement files, flagged because `$W` could expand to the filesystem root. I did not retry, rewrite or work around it — I skipped the removal and wrote to a fresh directory instead. (Later I removed my own git-ignored generated `assets/` leftovers inside `builds/demo336` with a literal-path `rm -rf` after switching branches; that was allowed.) No permission prompt was answered; none stopped the build.
