# DIAGNOSIS: EXTRACT-5A, the kernel and world engine boundary (E1/E2) (ENGINE EXTRACTION item 5, sub-unit 5A, EE 4881). Producer: claude-ashfall-haven

- **Seat:** Opus 5.5 (`claude-opus-5-5`).
- **Base:** origin/exo `448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91`, fetched at start and unmoved. Tree: `builds/demo369` (NF_SHIP_EE:4517). Branch: `ee4881-extract-kernel-world`.
- **ENGINE-EXTRACTION.md is not committed to exo.** `git ls-files` finds no such file; EXTRACT-2 records the same gap. I worked from the brief's statement of item 5 / 5A (Rule 15).
- **Items 1–3 are not composed.** EXTRACT-1/2/3 (`ee4872-extract-sense-vocab`, `ee4875-extract-persistence`, `ee4877-extract-tuning`) are branches, not on exo. I branched from exo as it stands, as the brief directs.

## The boundary: `builds/demo369/kernel-world.js` (the KW-ENGINE)

It is one new module: pure logic, with no DOM, no THREE, no clock and no game state. It exports `KW_ENGINE = "kernel-world/1"` and:

| Layer | Engine function | Replaces (game3.js at 448a64f) | Nova fact kept game-side (passed in) |
|---|---|---|---|
| E1 kernel: game loop | `kernelFrameDt(now, last, maxDtS)` | `animate`: `Math.min(0.1, (now - lastT) / 1000)` | the 0.1 s cap |
| E1 kernel: stage sizing | `kernelStageSize(w, h)` → `{w, h, aspect}` or null | `onResize`'s size / zero-area test | the `#stage` holder, the camera, the renderer |
| E2 world: body box | `worldBodyBox(pos, gravDir, half, height)` | `playerBox` | `HALF = 0.3`, `PHEIGHT = 1.8` |
| E2 world: grid collision | `worldBoxHitsSolid(box, solidAt)` | `collides`' cell scan | `solidAt`, the oracle over the game's block grid (chunkStore / `baseBlockAt`) |
| E2 world: axis move and gravity inversion | `worldMoveAxis(body, axis, delta, solidAt, maxStep)` | `moveAxis`: the substep, the face clamp (upright and inverted) and the corner revert | `FOX_FALL_SUBSTEP = 0.4`; `foxBody()` = `{state.pos, state.gravDir, HALF, PHEIGHT}` |
| E2 world: gravity | `worldGravityApply(vy, perSec, terminal, dt)` | `updatePlayer`'s three-line pull and terminal clamp | the gravity model: `gravityStep` (gdial.js: dial magnitude, ripple, the realm's down) |

**How the game consumes it:**
- `playerBox`, `collides` and `moveAxis` keep their names and signatures as one-line glue over the engine, so every caller is unchanged: `moveHorizontal`, `updatePlayer` and the step assist.
- `onResize`, `animate` and `updatePlayer` call the engine at the sites above.

**How the build carries it:**
- `build3.py` appends `kernel-world.js` (with `export ` stripped) to the **world part**, inside a marked `# KW-ENGINE-BEGIN/END` block. No new part is added, so `PART_NAMES`, the package map and the scroll count (57) are unchanged.
- The Full module carries the engine exactly once, between the world.js and economy.js headers.
- Every engine name is declared once in the bundle, and `node --check _built_module3.mjs` is clean.

## Behaviour preservation (the claim, executed)

- **PIN-EX5A-3** slices the game's **own** glue out of game3.js and runs it through the tree's engine. It runs the shipped 448a64f code (verbatim in the pin) beside it on the same inputs:
  - 6 seeded block grids × 400 moves, 2400 moves in total;
  - x / y / z axes, with large falls that force substeps;
  - gravity flipped mid-run (1196 moves inverted, 420 hits).

  It requires every return value, every `pos` coordinate and every `collides()` answer to be **bit-identical**, with the engine really called on every move.
- **Mutation check:** changing the inverted-gravity clamp's `1e-4` to `2e-4` in the engine produces 472 diffs and fails the pin. The pin has teeth.
- **PIN-EX5A-4** runs the game's own `onResize` against a mocked stage, camera and renderer:
  - 800×600 sets aspect 4/3, one projection update and `setSize(800, 600)`;
  - a zero-area holder touches nothing.

  It also checks `kernelFrameDt` against the shipped clamp, and `worldGravityApply` against the shipped three lines over 2000 samples.

## Not moved in 5A (each located, named, not invented)

| Brief name | Where it is | Why it stays this sub-unit |
|---|---|---|
| **EE clock** | `identity.js` `currentEE` (`IDENTITY_EE_ORIGIN_UNIX`, 420 s) | It is already a pure function in its own module. Unit tests import identity.js directly as an ES module, and the one-scope bundle has no import seam: identity.js calling the engine would break standalone. Moving the epoch arithmetic needs an import mechanism in build3.py first. Proposed for the 5A follow-up. |
| **Input** | the keydown handler / `BIND` (Nova bindings) and `isTypingTarget` | The bindings are Nova vocabulary. `isTypingTarget` is held text-exact by the F-GAME-98 source pin (`function isTypingTarget(t)` in game3.js), so moving it would mean re-pinning a shipped feature pin. |
| **Block grid storage** | world.js `Subspace` / `chunkBlock` / `baseBlockAt`, and game3.js `chunkStore` / `getBlockWorld` / `solidAt` | world.js is byte-pinned by F-GAME-143 P10, P9 EE2448, PIN-GRAIN-10 and others. The engine consumes the grid through the `solidAt` oracle; the grid stays game-side as data. |
| **Geometry** (meshing, FACES) | game3.js chunk mesher | This is the renderer, which belongs to 5B. |
| **Portal/rift transit, tunnel walk** | game3.js `beginTransit` (~23196), `transitStep` (~23327), `riftStep` (~23450); world.js `tunnel*` helpers | The transit is threaded through Nova facts (realm codes, tunnel records, the passage's look and sound). It is located and left for a 5A follow-up. Nothing is extracted under these names in this unit. |

## Pins (`builds/demo369/extract5a-pins.mjs`, run from `test3.mjs`)

| Pin | What it shows |
|---|---|
| PIN-EX5A-1 | kernel-world.js loads and exports the E1/E2 surface. Its code, with comments stripped, names no game state, DOM, THREE, clock, storage, fox, realm id, or any of the fox's numbers. |
| PIN-EX5A-2 | The game consumes the boundary. Every site routes through the engine and the inline machinery is gone. build3.py has the marked block, and the Full module carries the engine once, inside the world part. |
| PIN-EX5A-3 | E2, executed bit-exact through the game's glue (see above). |
| PIN-EX5A-4 | E1 and gravity, executed (see above). |
| PIN-EX5A-G (guard) | world.js is byte-identical to 448a64f (sha `a091d44a…`); `HALF` / `PHEIGHT` stay in game3.js; `gravityStep` stays in gdial.js and out of the engine; the `PART_NAMES` literal is unchanged. |
| PIN-EX5A-B | Fail-on-baseline against demo368. |

**Fail-on-baseline:** demo368 is **unobtainable** (absent from this clone; the hub is down). Substituted: I ran the runner against a full **pristine exo 448a64f** `builds/demo369`, extracted with `git archive`:
- **FAIL** PIN-EX5A-1, 2, 3 and 4 by name (no engine, and no routing);
- **PASS** PIN-EX5A-G.

**One named re-pin:** `row14-ti-pins.mjs` `restorePartTable` now lifts the marked `# KW-ENGINE` block before the compare (+4 lines). That helper is the measurement PIN-BA2-4 and PIN-KF-10 use for build3.py's producer sha, so both keep their standing shas and pass. No sha value was changed.

## Test evidence (unit suite, `node test3.mjs` in builds/demo369)

| Run | Result |
|---|---|
| Pristine baseline (exo 448a64f, recorded this session) | 4571 passed, 77 failed |
| ee4881 tree, run 1 | 4576 passed, 78 failed |
| ee4881 tree, run 2 | 4576 passed, 78 failed |

- **Delta:** +5 passes (PIN-EX5A-1, 2, 3, 4, G) and +1 failure, PIN-EX5A-B ("the baseline tree demo368 is present").
- **Failure set:** apart from PIN-EX5A-B, it is identical by ID to the pristine 77, and identical across both runs. PIN-BA2-4, PIN-KF-10, F-GAME-98, PIN-SPARKS-1 and the P14 updatePlayer pin all stay green.
- **Baselines not obtained:** `builds/demo368` and `builds/demo363`. The consumer re-runs the gate when the hub returns.

**Other checks:**
- `node --check`: clean on game3.js, kernel-world.js, test3.mjs, extract5a-pins.mjs, row14-ti-pins.mjs and `_built_module3.mjs`. `build3.py` parses.
- `NF_SHIP_EE:4517` appears exactly once and is **not stamped**.
- `build3.py --lite` regenerated `index.html`, `_built_module3.mjs` and the `lite.html` LOADER line. `assets/4517/` is git-ignored.

## Not done, by name

- **No play-server verification and no e2e.** Behaviour preservation is claimed on the executed bit-exact pins above.
- Jenkins e2e and stress rung 4 are consumer gates and were not fired.
- No staging, no stamp, no awsbox.
- **Platform permission prompts:** none encountered.
