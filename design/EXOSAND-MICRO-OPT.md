# EXOSAND-MICRO-OPT — profile-first micro-optimizations, and procedural voxel grains

Design pass EE 1648–1653 (computed clock; Will's direction cited EE ~1664
as handed down). Canonical home: design.6duml (graph chapter 1.2.13, this
text as Appendix J). Working copy generated from that appendix.

Will's directions: "consider micro optimizations for exo sand" and
"procedural voxel grains". Ground: EXOSAND-GEOMETRY-DESIGN.md (XS-1/XS-2
shipped EE 1598/1603, presence fix EE 1616; the hard rule stands —
warmth rides tint, never per-tick remeshing). Tree profiled: builds/
demo142 of the fresh wbic16/nova-fox repo @ exo c443d5c (the EE 1630
ship). Built: builds/demo149 on producer branch ee1648-exosand-micro-opt.

## 1. The profile (measure first)

Two harnesses, same code: a Node bench against world.js directly, and
the real client (Full index.html, headless Chromium, software GL)
instrumented with probe counters in the tick/tint/melt paths, driven
through real play — spawn, walk to sand, stand, walk, and melt at the
Node-verified Nova sand slope (9, -4), h15.

### Node bench (medians, hub)

| Measurement | Pristine |
|---|---|
| thermalTick, stationary, Logos slope, 29-cell field | 235.95 µs/tick (8.1 ms per 1k active-cell ticks) |
| Warm discovery scan: 81 × isSandBearingAt | 636.46 µs (7.858 µs/cell) |
| — of which heightAt alone | 602.86 µs — **heightAt ≈ 94% of the judgement** |
| Cooling tick, 29 cells | 152.3 µs (key spread+split+parse alone: 9.36 µs) |
| Tick at Nova (0,0), no sand anywhere near | 319.77 µs — full price at an empty field |
| meltWouldFlow / applyMelt, record geo 0 + chisel 0 | 990 / 1,426 µs |
| — geo 200 + chisel 100 | 2,942 / 5,256 µs |
| — geo 1000 + chisel 500 | 10,178 / 18,782 µs — **a press ≈ 29 ms, growing linearly with the shared record forever** |
| One meltExcluded call at those populations | 0.35 / 111.64 / 567.5 µs |
| thermalWarmMultiplier | 1.24 µs/call (memo bait — noise) |
| kernels.hash | JS 0.425 µs, wasm 0.658 µs (the client runs wasm; both agree) |
| Grain aggregate (1 hash + extraction) | 0.89 µs/face |
| Per-grain iteration ×16 | 10.45 µs/face |
| Nova sand census, window x,z ∈ [−24,40)² | 391/4096 = 9.5% (EE 1609's 16.6% was a different window) |

### Real client (software GL — frames are render-bound there; the
### counters, not the frame times, are the evidence)

| Phase | Pristine |
|---|---|
| Idle at spawn, field 0 | warm scan 432 µs/tick — the discovery scan runs at full price with no sand near |
| Stand in sand, field 4 | warm 626 µs/tick; tint 266 µs/tick; **894 faces walked per tick; 2 colour-buffer uploads per tick, standing still** |
| Walk, field 11 | warm 1,047 µs/tick |
| Melt ×12 at the (9,−4) slope | 6 events, 20 cells changed; wouldFlow ≈ 8.5 ms/press at a near-empty record |

Honest framing: at a real 60 fps budget the shipped sand costs a
constant ~7.4 ms/s of JS (tick + tint at 120 ms cadence) plus melt
spikes that grow with the shared record — 3–29 ms per press, the
29 ms end being where a long-lived world drifts.

### Where the time actually goes (the verdict of the profile)

1. **The thermal tick is a discovery scan, not a simulation.** The
   field itself is tiny (4–29 cells); the 81-cell scan around the fox
   re-derives terrain heights on every tick to find the sand in it.
2. **The melt exclusion is a per-cell rescan of the whole record.**
   Every candidate cell re-scans every geo/chisel key (with a string
   split per key). Cost per press is O(candidates × record) — the
   only sand cost that grows with the world instead of the fox.
3. **The tint rewrites the world to say nothing changed.** Every
   top face of every warm chunk is rewritten and its buffer
   re-uploaded every 120 ms, warm or cold, changed or not.

## 2. Candidate verdicts (the profile as judge)

| Candidate | Verdict | Evidence |
|---|---|---|
| Active-set simulation (stable cells sleep) | ALREADY the architecture | The field holds only near-fox cells (warm radius 3, forget radius 8). The cost is discovery, attacked via the height cache. |
| Dirty-region warmth updates | ALREADY at chunk granularity; BUILT at face granularity | applyThermalTint already visits only warm ∪ previously-tinted chunks (xsTintedChunks). Per-face applied-warmth state (§3 B1) removes the remaining rewrite/upload churn. |
| Tint via precomputed palette bands | KILLED | The EE 1609 pins hold thermalWarmMultiplier's exact float values per realm; quantizing the warmth→colour map changes pinned values. The win it aimed at already exists via the per-tick multiplier cache. |
| Flat typed-array cell state | BLOCKED for the field; TAKEN where legal | The thermal field's "x,z" string keys are pinned surface (tests read them). Typed arrays land as the per-chunk height cache and the per-geometry applied-warmth array. |
| Chunk-local simulation aligned to residency | ALREADY true | Field radii are fox-local; tint visits resident warm chunks only. No work. |
| Fixed-point heat diffusion | KILLED | No diffusion exists in the shipped rules — warmth is fox-driven gain and uniform cooling. Adding diffusion changes behaviour and the pinned floats. |
| Warm-scan height cache | **BUILT** (B2) | heightAt is pure (pinned by XS-1) and 94% of the judgement. |
| Melt exclusion hoisting | **BUILT** (B3) | The dominant scaling cost in the whole substrate. |
| Cooling-loop spread removal | **BUILT** (B4) | 9.36 → 3.5 µs of pure key mechanics at 29 cells; free. |
| Warmth-multiplier memo | KILLED | 1.24 µs/call is noise against a 236 µs tick. |
| Grains, aggregate per face | **BUILT** (B5 + B1 fold) | 0.89 µs/face, once per chunk build, zero per tick. |
| Grains, per-grain iteration | KILLED | 10.45 µs/face — 12× the aggregate, for detail the face-granularity shading path cannot express. |
| Grain packing steering slump/flow | NO SEAM — design only | The melt rule is direction-free: a column lowers toward its lowest neighbour's height; there is no direction choice for packing to prefer (D-GR-G3). |
| Melt order by grain mix | Outcome-free today — designed as the XS-3 seam | applyMelt snapshots all heights before writing, so final state is processing-order-independent. Order can first matter when set/glass reads the pool (§4). |
| Glass / glass-fruit grain inheritance | DESIGN ONLY | XS-3/XS-5 are unbuilt — **no set/cool verb exists in the tree** (grep-verified). The seam is designed in §4 so XS-3 lands on it. |

## 3. What shipped (demo149, branch ee1648-exosand-micro-opt)

- **B1 — tint applied-state + grain fold (game3.js).** Per geometry,
  the tint keeps the warmth last applied to each face beside the
  standing base colours. A face whose warmth has not changed is not
  rewritten; the colour buffer is flagged for upload only when some
  face actually changed. At first sight of a geometry, each sand top
  face's grain mix (§4) is folded into its standing shade — once per
  chunk build, never per tick; warmth multiplies on top, so cold
  sand wears its grains too.
- **B2 — height cache (world.js).** isSandBearingAt reads heights
  through a per-chunk Float32Array cache (256-chunk bound, clear-all
  past it — a pure cache, so clearing changes no value it can
  return). Only the height is cached; baseBlockAt still judges live
  on every call.
- **B3 — melt exclusion columns (world.js + game3.js).**
  meltExcludedColumns builds the realm's excluded-column set once;
  meltExcluded / meltRefusal / meltWouldFlow / applyMelt take it as
  an optional trailing parameter and build it when absent, so
  standalone callers and tests are untouched. trySandMelt builds it
  once per press and threads both passes (the verb order —
  wouldFlow, spend, apply — is unchanged and pinned). meltWouldFlow
  also gains the height snapshot applyMelt already had.
- **B4 — thermalTick mechanics (world.js).** The cooling loop
  iterates the field Map directly (deleting the current entry
  during iteration is spec-safe; the visit set is identical) with
  indexOf key parsing, and the warm loop skips the write only when
  a cell sits exactly at the ambient cap — the one case where the
  shipped write is provably a no-op (a boosted cell at 2 inside the
  radius is still written down to exactly 1, as shipped).
- **B5 — grains (world.js).** §4.
- **Pins (test3.mjs, +11 → 2290/0).** Cache agreement against the
  direct computation; exclusion-set equivalence; threaded-melt
  identity (wouldFlow, changed set in order, layer state); grain
  determinism, bounds, address format, realm separation, packing
  range; and two PERF pins — thermal under 3 ms per 1k active-cell
  ticks, a melt press against a 1,500-entry record under 12 ms —
  budgets set between the shipped line and the optimised line with
  >3× headroom over the measured optimised values, so the wins
  cannot silently regress.

### Before / after (same harnesses)

| Measurement | Before | After |
|---|---|---|
| thermalTick stationary (Node) | 235.95 µs | **9.2 µs** |
| Warm discovery scan, 81 cells (Node) | 636.46 µs | **11.4 µs** |
| Cooling tick (Node) | 152.3 µs | **21.7 µs** |
| Melt press, 1,500-entry record (Node, unthreaded) | ≈29 ms | **≈2.1 ms** (threaded, as the game calls it: **1.07 ms**, the perf pin's measure) |
| Thermal perf pin | 8.1 ms / 1k cell-ticks | **0.18 ms / 1k cell-ticks** |
| Tint uploads, standing in sand (client) | 2 per tick | **0 per tick** |
| Tint faces rewritten, standing (client) | 894 per tick | **~0** (11–12 faces over 37–53 ticks at the slope — the faces whose warmth actually moved) |
| Melt at the (9,−4) slope, 12 presses (client) | 6 events, 20 cells | **6 events, 20 cells — meltState cells byte-identical** |
| Unit suite | 2279 pins | **2290 passed, 0 failed** |

In-client tick timings under software GL are contention-noisy in
both trees; the deterministic counters (uploads, faces written,
melt state, refusal calls 458 = 458) and the Node bench carry the
before/after claim. Zero console errors in both client runs.

**Behaviour: identical, with one intended visible addition** — sand
faces now carry their per-cell grain tint (§4), folded into the
standing shades the design already had. Melt gates, the |delta| ≤ 2
slump bound, flux costs, warmth floats, and every pinned value are
unchanged; the equivalence pins above are the evidence, not the
assertion.

## 4. Procedural voxel grains (Will: "procedural voxel grains")

Each sand voxel carries a grain field derived deterministically from
its full address — the realm's 9D rift coordinate, carried in
generation by the realm seed, plus the local (x, y, z) — hashed by
the same kernels.hash the tree pass and the value noise already use:

    sandGrainHash(realmId, x, y, z) = kernels.hash(`${seed}|grain|${x},${y},${z}`)

The grain is a function of the address, evaluated on demand: never
stored, never textured from an asset, identical on every client and
every run — the JS and wasm hash implementations agree, and world
generation already relies on that agreement. This is what lets
multiplayer agree on sand without syncing it.

The cell-level read is the **aggregate** of the cell's grains:

- `sandGrainMix` → a per-channel tint multiplier: hash bytes 0/1/2
  map to a ±0.06 jitter per channel; byte 3 at ≥ 0.92 adds a +0.05
  glint lift on all channels (about 8% of cells glint).
- `sandGrainPacking` → a packing class 0..3 from the hash's top
  bits, for the behaviour seams below.

**Render.** The mix is folded into a sand top face's standing shade
once, when its chunk geometry is first tinted (B1) — shading-level
variation riding material tint, never per-tick remeshing, per the
design's hard rule. Grains are cached only inside the active set:
the folded shade lives in resident chunk geometries and the height
cache holds active chunks; a stable cell holds no grain state at
all — leave the chunk and nothing remains but the address.

**Cost.** 0.89 µs per face, once per chunk build; zero per tick.
The field it replaces would be a per-cell texture/record — the hash
stays cheaper by construction (measured, above).

**Behaviour seams (designed, not built).**

- *Glass inheritance (XS-3).* When the set act lands, a set cell's
  glass colour is the mean grain mix of the pool cells that melted
  into it — the melt layer already records the pool (the melt
  event's changed set), so the glass remembers its sand. Glass-
  fruit hue (XS-5) reads the same mean. This is also where melt
  ORDER can first matter: under the snapshot rule order is
  outcome-free for heights, but a pool read by a set act is a
  per-event record, so XS-3 should read the pool as a set (mean is
  order-free) unless Will rules otherwise.
- *Packing and flow.* The current melt rule chooses no direction,
  so packing has nothing to steer (D-GR-G3). If a future rule ever
  breaks a tie between equal lowest neighbours, packing class is
  the designed tie-break input — deterministic from the address on
  every client.
- *Wind drift.* The atmosphere chapter (1.2.11/5.1) already names
  grain drift as a reader of windState — its flagged derivation.
  Grains as built here are still; drift is not claimed by this pass.

## 5. Derivations flagged for Will's correction

- **D-GR-G1 — grain scale.** G = 4 grains per voxel edge is the
  statistical reading behind the aggregate (the mix stands for a
  4×4×4 grain population per voxel). At face granularity the
  aggregate is scale-free; the number matters only if grain detail
  ever becomes mesh-visible, which would be its own ruling.
- **D-GR-G2 — grain constants.** Jitter ±0.06, glint threshold
  0.92, glint lift +0.05 are build readings, chosen so variation
  reads as sand, not noise. One-line constants in world.js
  (GRAIN_TINT_JITTER, GRAIN_GLINT_AT, GRAIN_GLINT_LIFT).
- **D-GR-G3 — packing has no seam today.** Recorded rather than
  forced: the melt rule would have to grow a direction choice for
  packing to steer anything, and that is a rules change, not an
  optimization.
