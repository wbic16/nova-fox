# Nova Fox Modularization — Design

- **Direction:** Will, EE ~1658 (as dispatched): “split apart the Nova Fox source into modules that we can more easily maintain.”
- **Design stamp:** EE 1623.
- **Map evidence:** `~/workspace/nova-fox-restructure/modularization-ee1622/MAP-EVIDENCE.md`.
- **Base mapped:** `origin/exo` `4cb8b3ac5e66f7aa4844de0b4702bde4b171ed91`, `builds/demo135`, `NF_SHIP_EE:1621`.
- **Status:** DESIGN + producer step 1. This design does not stage, stamp, or change the player-facing artifact shape.

## 1. The problem in numbers

The maintainability problem is concentrated in three hand-written files inside each full demo tree:

| File | Size | Lines | Present role |
|---|---:|---:|---|
| `game3.js` | 652,145 B | 14,148 | View, input, HUD, backend glue, persistence, combat glue, boot, and frame loop |
| `world.js` | 278,574 B | 5,370 | World truth: generation, realms, monsters, ExoSand, Subspace, sky, tunnels, geometry, and phext write-out |
| `test3.mjs` | 781,114 B | 13,271 | Unit suite: direct module imports plus 60+ source-text pin reads and marker-block extraction |

`build3.py` is 26,844 B / 564 lines. The checked-in outputs are `index.html` at 6,500,288 B and `_built_module3.mjs` at 6,433,934 B.

The code is not unstructured. It already has a repeated architectural pattern:

- **Pure state/logic module:** registry, state constructors, pure transitions, predicates, parsers, and serializers.
- **`game3.js` glue:** local-storage persistence, `fetch`, THREE meshes, HUD, audio devices, beats, and input.

Sixteen modules already follow that pattern: `economy`, `identity`, `solver`, `forms`, `mp`, `collectibles`, `questgivers`, `ideas`, `gdial`, `speedrun`, `banter`, `scheme`, `xfactor`, `shiplog`, and `feedback`, plus `world.js` as the world-truth module. Modularization therefore extends the code's own seam discipline; it does not impose a new framework.

## 2. Non-negotiable assembly contract

The shipped artifact shape does **not** change for players.

1. `build3.py` continues to assemble one module into `page3.html` to produce `index.html`; Lite continues to pack the same ordered parts as phext scrolls.
2. Every extracted source module remains valid in two representations:
   - a standalone ES module imported directly by `test3.mjs`; and
   - a fragment whose line-anchored `export ` prefixes are stripped by `build3.py` into one flat shared scope.
3. Extracted modules therefore contain **no top-level `import` statements**. Cross-module references use symbols supplied by earlier assembly parts, exactly as the existing sixteen modules do.
4. Assembly order is dependency order. A new part is inserted at the earliest position after the symbols it consumes and before its consumers.
5. An extraction moves declarations only—constants and pure functions—unless a later, separately designed adapter step explicitly changes that rule. It must not move boot statements, event registration, storage access, or frame-loop work.
6. Build outputs are regenerated, never hand-merged. A producer MR names source files; the consumer regenerates `index.html`, `_built_module3.mjs`, and Lite assets in its own tree.
7. No extraction is complete unless:
   - the full unit suite is green with no count loss relative to its named base;
   - `python3 build3.py` and `python3 build3.py --lite` succeed;
   - the moved block exists exactly once in the built module;
   - a mechanical diff proves the assembled declarations were moved, not rewritten; and
   - all source-text pins that referenced the old location are updated in the same delta.

## 3. Module boundaries the code itself suggests

### 3.1 Established pure-module ring — retain and extend

| Boundary | Source of truth today | Glue that remains in `game3.js` |
|---|---|---|
| Economy / entitlement | `economy.js` | accrual loop, persistence, purchase surfaces |
| Player identity / home | `identity.js` | claim read-back, persistence, board rendering |
| Gravity dial | `gdial.js` | device/audio interaction, HUD, persistence shapes |
| Solver | `solver.js` | session control and backend exchange |
| Player forms | `forms.js` | editor UI, meshes, persistence |
| Multiplayer protocol | `mp.js` | sockets, presence meshes, panels |
| Collectibles / Homecoming logic | `collectibles.js` | gateway reads, book/HUD rendering |
| Quest givers | `questgivers.js` | giver meshes, proximity, beats, persistence |
| Ideas / telling door logic | `ideas.js` | door/panel rendering and gateway posting |
| X-factor surfaces | `xfactor.js` | gateway read and HUD application |
| Scheme, banter, speedrun, shiplog, feedback | existing modules | their respective device/UI glue |

### 3.2 Next pure boundaries inside `game3.js`

| Candidate module | Present location | Why it is a boundary |
|---|---|---|
| `music.js` — music core | `game3.js:619–664`, explicitly delimited by `MUSIC-CORE-BEGIN/END` | Closed constants and seven pure functions; no `state`, DOM, THREE, AudioContext, or `MUSIC_MANIFEST` reference. The audio engine object begins after the block and remains glue. |
| Future pure helpers discovered by marker audit | Only blocks that can be inscribed as pure before extraction | A banner alone is not a boundary. Monsters-in-view, chunking, HUD, input, and frame-loop sections are stateful and are excluded from simple extraction. |

### 3.3 Pure boundaries inside `world.js`

`world.js` is already free of DOM, `window`, storage, fetch, and Audio coupling. Its internal banners provide the next seams, in increasing coupling order:

| Candidate module | Present world.js region | Notes |
|---|---|---|
| `sky.js` | sky / atmosphere / stars / galaxies, ~5049–5151 | Explicitly written as a pure module inside `world.js`; already independently imported by tests. |
| `gravity-scrolls.js` | gravity scrolls, ~3247–3365 | Parse/serialize seam; must pass a dependency audit against Subspace helpers before moving. |
| `tunnels.js` | wormhole tunnels, ~3366–3551 | Self-delimiting realm-link logic; audit shared coordinate helpers first. |
| `geometry.js` | brush + mutable geometry, ~3552–3673 | Geometry transforms; keep Subspace ownership and mutation rules explicit. |
| `realmgen.js` | realm generation helpers around `realmgen` / `genChunk`, ~4039–4728 | Extract helpers only at first. `genChunk` orchestration and the Subspace class stay together until their call graph is separately mapped. |
| `phextio.js` | phext write-out, ~4905–5048 | Serializer seam; extraction only after proving whether it depends on Subspace internals or only on its public snapshot shape. |

The `Subspace` class (~1587–3246) is not an early extraction target. It is the shared mutable core that generation, monsters, terrain, and serialization orbit. Splitting it before the pure satellites are removed would manufacture interface churn without reducing the core problem.

### 3.4 Stateful controller/view boundaries — later phase, not file moves

These `game3.js` regions need explicit state adapters before they can become maintainable modules:

- backend + persistence;
- narration + audio engine;
- textures + chunk store/meshing + sky view;
- monsters/gummies/placed-things view;
- player physics + combat presentation;
- HUD + board/purse/panels + menus;
- input (keyboard/mouse/touch/gesture);
- boot + frame loop + public `NOVA_FOX3` console surface.

They share `state`, `scene`, module-scope lets, DOM nodes, and boot order. Moving their text into files without an adapter would only disguise the monolith. They enter the plan only after the pure ring is complete and a state-interface design names ownership for each shared object.

### 3.5 Test-suite boundary — final phase

`test3.mjs` is larger than `game3.js`, but it is not step 1. Pending features repeatedly collide at shared test anchors, so test decomposition waits until the four REBASE-NEEDED features land and source modules stabilize. The eventual shape is domain test files imported by one aggregate `test3.mjs`, preserving the single command and printed pass/fail contract.

## 4. Queue-safe split order

### Step 0 — Land the four pending features without modularization interference

Rebase and land, in existing log order, onto demo135:

1. **F-GAME-93** — F1 aggro diagnostic. Conflict seam: `test3.mjs` PRESENCE anchor.
2. **F-GAME-94** — HP bars. Conflict seams: `world.js` spawn-HP line and the same `test3.mjs` anchor.
3. **F-GAME-96** — recoil + per-hit aggression. Conflict seams: `world.js` monster-record line and `test3.mjs`.
4. **F-GAME-97** — threat presentation. Conflict seam: `game3.js` `syncMonsterMeshes` rotation composition.

No modularization step before or during Step 0 touches:

- `world.js` monster spawn/record lines;
- `test3.mjs` around the ExoSand melt-cue / PRESENCE anchor;
- `game3.js` monsters-in-view or `syncMonsterMeshes`;
- the F-GAME-52 portal arrival region.

F-GAME-52 portal Slice 1 also remains independently landable; its game3 rift/arrival footprint does not intersect Step 1.

### Step 1 — Extract `music.js` from `game3.js`

**This is the first split and may be prepared in parallel with Step 0.** Its footprint is disjoint from all four pending features:

- new `music.js` from `game3.js:619–664`;
- remove the same block from `game3.js`, leaving the impure music engine in place;
- insert `music` into `build3.py` immediately before `game`, after all parts whose symbols the music core does **not** need and immediately before its consumer;
- add `music` to Lite `PART_NAMES` in the same relative position;
- replace test3's two MUSIC-CORE text-extraction sites with a direct `music.js` import and preserve the existing value pins.

Why this goes first:

- the code inscribes the seam itself;
- the block is only 46 lines and fully closed;
- tests already evaluate it as a module-like block;
- it touches neither `world.js`, nor the PRESENCE test anchor, nor monster view code;
- it exercises every modularization mechanism—new part, Lite positional bookkeeping, direct test import, duplicate-declaration gate—at the smallest possible blast radius.

The consumer may land Step 1 before, between, or after the Step 0 rebases. If a file-level merge unexpectedly conflicts in `test3.mjs`, the feature is rolled back whole under the standing consumer rule rather than hand-resolved; the non-overlapping anchors are the evidence that this should not occur.

### Step 2 — Extract `sky.js` from `world.js`

Only after F-GAME-94 and F-GAME-96 have landed or been retired. Sky is pure and test-addressable, but it shares a file with their hot monster seams; sequencing it after them removes an unnecessary whole-file contention.

### Step 3 — Extract gravity-scroll and tunnel helpers, separately

One module per producer delta. Each begins with a dependency audit and a marker/pin inventory. No combined “world utilities” bucket.

### Step 4 — Extract geometry helpers

Brush and mutable-geometry helpers move only with an explicit statement of which functions mutate Subspace-owned data and which are pure transforms.

### Step 5 — Extract realm-generation helpers, then reassess `Subspace`

Move deterministic helpers around `realmgen`/`genChunk`; leave the class and orchestration intact. Re-map the remaining `world.js` before proposing any Subspace decomposition.

### Step 6 — Extract phext serialization if its dependency audit passes

If `phextImplode` depends only on a public snapshot shape, extract `phextio.js`. If it reaches into Subspace internals, stop and design that interface instead of hiding the coupling behind a file boundary.

### Step 7 — Inscribe and extract any remaining pure `game3.js` blocks

Each candidate must first receive the MUSIC-CORE treatment in a separate, no-behavior-change delta: explicit begin/end markers, a purity statement, and tests that evaluate the block directly. Only then is it extracted.

### Step 8 — Design state adapters for controller/view regions

Backend/persistence first, because the pure modules already define its seam. Then audio/narration, rendering, monster view, HUD/panels, input, and finally boot/frame shell. Each is a design + producer cycle, not a text move.

### Step 9 — Split `test3.mjs` by domain

Keep `node test3.mjs` as the aggregate command. Move checks into domain files in the same order the source modules landed, preserving every check name and count.

## 5. Risk points, with evidence

1. **Flat-scope duplicate declarations are load-fatal.** Build3 strips `export ` and concatenates all parts into one scope. A leftover copy of an extracted block can pass module-import tests and still break the shipped module. Gate: search the built module for exactly one declaration of each moved symbol.
2. **Lite is positional.** `PART_NAMES`, `parts`, scroll coordinates, and count asserts must move together. Step 1 changes the Lite scroll count by design and must regenerate the package.
3. **Source-text pins are part of the interface.** More than 60 test sites read source files by markers. Every extraction delta includes a symbol-by-symbol pin inventory for the moved region.
4. **Boot order is behavior.** `game3.js` performs top-level `await` at line 85, writes `document.title` immediately, constructs `Subspace` and `state`, and starts the loop in its “go” section. Early extractions move declarations only.
5. **The hub checkout is a trap.** At map time `~/nf-repo` sat on F-GAME-96's producer branch, not exo. Every modularization worker must use a fresh worktree off fetched `origin/exo` and record the base hash.
6. **Checked-in outputs create giant mechanical diffs.** Producers should not merge `index.html` or `_built_module3.mjs` from feature trees; consumers regenerate them.
7. **Pending hot seams are narrow but real.** F-GAME-94/96 contend for world monster lines; F-GAME-93/94/96 contend in test anchors; F-GAME-97 composes against F-GAME-95's shipped game3 mesh code. The order above keeps Step 1 clear of all four and delays world splits until they land.
8. **A file split is not an interface.** Stateful game3 regions remain explicitly deferred until ownership of `state`, scene objects, storage, and boot sequence is designed.

## 6. Step 1 producer contract

- **Base:** fetched `origin/exo` at the start of the build; record the exact hash and demo tree.
- **Tree:** next fresh demo tree after the base tree; never edit the stamped base tree.
- **Branch:** producer branch naming the music modularization step.
- **Footprint:** `music.js` (new), `game3.js`, `build3.py`, `test3.mjs`, plus regenerated build outputs inside the producer tree for verification. MR footprint names source files separately from regenerated outputs.
- **No behavior change:** symbol names, constant values, function bodies, and game3 consumers remain byte-for-byte the same apart from the extraction seam and test import replacement.
- **Evidence:** baseline and post-change unit counts; Full and Lite build exit status; hashes/sizes of regenerated outputs; assembled-module declaration counts; a movement diff summary showing only the block relocation, build part insertion, and test extraction-site replacement.
- **No staging, no stamping, no exo push of the game tree.** Record the MERGE REQUEST in `DEV-LOOP-LOG.md` and wait for the consumer.

## 7. Decision

Proceed with Step 1 (`music.js`) now. Hold all `world.js` splits until F-GAME-94 and F-GAME-96 clear their rebases. Hold all stateful `game3.js` splits until a separate adapter design exists. This gives the loop a real, independently green modularization path that does not strand the live queue.
