# MR ENTRY: DARK-BASE, a light floor under base geometry in the dark phases (EE 3051; built EE 3054–3056). Producer: claude-ashfall-haven

- **Item.** Will played at EE 3046 in Halycon Vector, in the dark phases, and said: "base geometry too dark".
  - The fix raises the light floor under base geometry at L6 c = 2 (dusk) and c = 3 (night).
  - Terrain and structures read; night stays night.
- **Authorization.** Standing approval, Will, verbatim: "Go ahead: build and test nova-fox repo content on aletheia-core." The rest is rides under GATE-RULES Rule 9; the feedback itself is the authorization (Rule 12).
- **Seat model.** The console reported **Opus 5.5** (`claude-opus-5-5`) for the whole pass.
- **Build host.** ashfall-haven. The tree is an on-node worktree (`~/nf-dark-base`) of a wbic16/nova-fox clone, not hub `~/nf-repo`; this node has no `~/nf-repo`.
- **Tree.** `builds/demo332`, copied from demo326 with `copy-tree.sh`. demo326 and every earlier tree are untouched.
- **Branch / commits.** `ee3051-dark-base`:
  - `607ea63`: the design note, committed before any code.
  - `73fb4e1`: code, tree and pins.
  - `c841a3b`: this MR file, first version.
  - `ad6077a`: merges exo `2e05ec3` (see below).
  - The update to this file is committed on top.
- **Delta base.** origin/exo `2e05ec3` (stamp demo326 NF_SHIP_EE:3052), the exo head at push.
  - The pass started on `7450f5c`. Exo then moved by one stamp-only commit (`2e05ec3`: demo326's game3, page3, index, lite and built module, 9 lines).
  - The branch had already been pushed on `7450f5c`. A rebase plus force-push was refused at the platform level, so the branch takes exo by a **merge** (`ad6077a`, no conflicts) instead.
  - The tree is identical to the rebased one: `git diff` is empty against the local rebase `ee3051-dark-base-rebased-local`. On that rebase the suite re-ran at **4007 passed, 0 failed**.
  - If a linear history is wanted, the consumer can squash or cherry-pick commits `607ea63`, `73fb4e1` and `c841a3b` onto exo. They touch only `builds/demo332/`, `nova-fox-restructure/playtest-fix-ee3051/` and this file.
  - demo332 was copied before the stamp, so it carries the inherited `NF_SHIP_EE:3051`. The consumer stamps at ship.
- **Design of record.** `nova-fox-restructure/playtest-fix-ee3051/DESIGN-DARK-BASE-ee3051.md`.
  - It holds the floor values and their derivation (DERIVED), the surfaces floored and not floored, the measured effect, and the pins.
  - The L6 design of record it builds on is `nova-fox-restructure/lighting-ee2819/DESIGN.md` §L6. Both are files on exo; nothing was invented (Rule 15).

## The fix in one paragraph

**The finding.**
- L6's moon is the antipode of the sun, so at night it shines from below the horizon.
- Top faces, the ground the fox walks on, get hemisphere light only: 3–6% of their day light in linear terms.
- That is the mechanism under "too dark".

**The floor.**
- The opaque and living chunk materials now floor their **lit part**, after r160's `lights_fragment_end` and before emissive, fog and output.
- The floor is **R_c × that face's own day light**: the realm's c = 1 record, evaluated for the face normal.
- The lift scales the graded light up with its hue kept, so the night keeps its colour.

**The values (DERIVED: geometry floors one 0.1 perceptual step above its sky's own grade).**

| phase | perceptual floor | R_c (linear) |
|---|---|---|
| night | 0.4 | 0.4^2.2 = 0.1333 |
| dusk | 0.6 | 0.6^2.2 = 0.3253 |
| day, dawn, Workshop | none | 0 |

**What does not change.** Sky, fog, moon, sun, hemi, lamp, glow blocks, glass and all entity materials are untouched. The floor reads the lights and writes none.

**Effect at night (top face, linear lift).**
- All 13 phased realms lift: from ×2.29 (nova) to ×5.22 (willow).
- Halycon lifts ×2.62.

**Effect at dusk (top face, linear lift).**
- Halycon: ×1.00.
- Ashfall: ×1.49; logos: ×1.46.
- Seven realms: ×1.00.

## Read before ruling

- **Dusk changes little in Halycon.**
  - Halycon's dusk faces already sit above 32.5% of their day light, so the dusk floor binds there only on bottom faces.
  - If Will's "too dark" included dusk in Halycon, R₂ is the one knob: 0.7 perceptual is 0.4563.
- **Pre-existing L6 behaviour, reported and not changed.** The below-horizon moon makes bottom faces and anti-sun sides read brighter at night than at dawn in every realm. That is shipped L6, unchanged here.
  - The floor itself creates **no** new dawn inversion: dawn ≥ R₃ × day on every face (minimum dawn/day is 0.148 on non-bottom faces).
- **Previews.** Portal live-view chunks take the floor for their own realm at the shared EE with brightness 1. Their lights carry no brightness row, so the floor matches the lights it floors.
- **Day render (PIN-DARK-3).** No deviation is claimed.
  - At c = 1 the ratio uniform is exactly 0, and the lift branch needs `Y(lit) < 0`, which cannot fire. The day pixels are the same arithmetic as before.
  - The compiled program does differ: one extra block and a program cache key `nf-dark-base`.
  - A byte-for-byte *pixel* capture of a day frame is the consumer's E2E to take; I did not take one.

## Delta footprint (demo332 vs demo326)

**`world.js`: +50 / −0.**
- One block, between `// ---------- DARK-BASE (EE 3051)` and `// DARKBASE-END`, after `// L6-WORLD-END`.
- It holds `DARK_BASE_PERCEPTUAL`, `DARK_BASE_RATIO`, `DARK_BASE_DAY_EE`, `darkBaseFor`, `darkBaseDayIrradiance` and `darkBaseFloor`. It is pure.
- With the block stripped, world.js is **byte-identical to demo326's**.

**`game3.js`: +90 / −4.**
- The `DARKBASE-GAME` block after `// L6-GAME-END`: the GLSL strings, `setDarkBaseUniforms`, `applyDarkBase` and `syncDarkBase`.
- The 4 changed lines are the two material constructors (opaque, living), each wrapped in `applyDarkBase(…, meshRealm, opts.register !== false)`.
- One added line in `applyRealmPalette`: `syncDarkBase(realmId)`, which re-syncs on realm entry, EE step and brightness row.

**`test3.mjs`: +23 / −2.**
- The PIN-DARK runner block, placed before the final summary.
- Two guard lines: F-GAME-143 P10 `world143`, and EE2448 P9. Each strips the named DARKBASE block before hashing.

**`grain-pins.mjs` and `ba3-pins.mjs`: +2 / −1 each.**
- The same named strip in PIN-GRAIN-10's and PIN-BA3-3's world.js read.
- The guard hashes themselves are **unchanged**; no re-pinned value.

**`darkbase-pins.mjs`: new** (the `l6-pins.mjs` precedent).

**Regenerated by `build3.py --lite`.**
- `index.html` and `_built_module3.mjs`: the world and game deltas.
- `lite.html`: one line, the LOADER package size and sha.

**Unchanged.** `page3.html`, the vendored three r160, and every other module.

**Not committed.** No `assets/3051/` (GATE-RULES rule 6; gitignored). Pristine demo326 had its own build output regenerated locally for the baseline run; its tracked files are unchanged.

**Not restamped.** `NF_SHIP_EE:3051` (inherited) occurs once in game3.js.

## Pins (pre-registered by the brief, restated in the design note)

| Pin | What it holds | demo332 | demo326 |
|---|---|---|---|
| PIN-DARK-0 | The floor is on opaque + living chunk materials only (2 sites; glow and glass bare); applyRealmPalette re-syncs; the GLSL is `darkBaseFloor` transliterated at r160's `lights_fragment_end` (anchors checked in the vendored three) | PASS | FAIL by name |
| PIN-DARK-1 | c = 3: every face of every phased realm (6 normals × 5 albedos), evaluated on the applied records (`phasedAppliedLight`, the `viewLight` seam's source) with r160 Lambert, is ≥ R₃ × its day light; the floor binds on every realm's top face | PASS | FAIL by name |
| PIN-DARK-2 | c = 2: the same, ≥ R₂ × day; R₂ ≥ R₃ | PASS | FAIL by name |
| PIN-DARK-3 | c = 1: ratio exactly 0 in every realm and every day EE (Workshop included); dawn 0; ratio 0 returns its input itself, bit for bit, over a grid; the day applied record is deep-equal to demo326's | PASS | FAIL by name |
| PIN-DARK-4 | The cycle grades: night hemi/fog luminance below day in every realm; `phasedAppliedLight` at all four steps deep-equal to demo326's (sky, fog, moon, sun, hemi untouched); no floored dusk or night face exceeds its own day light | PASS | FAIL by name |
| PIN-DARK-B | Fail-on-baseline: pristine demo326 fails 0–4 by name (no `darkBaseFor`), and fails nothing else | PASS | — |
| PIN-DARK-5 | The section runs green inside `test3.mjs` | see below | — |

**Scope of PIN-DARK-1/2's "sampled in the played path".**
- They sample the light records the played path applies, through the transliterated floor. They are state assertions in the test3 idiom.
- A pixel sample of a live night frame is the consumer's E2E gate (Rule 10). It is not claimed here.

## Test evidence

| Run | Result |
|---|---|
| Baseline, pristine demo326 `node test3.mjs` | **4001 passed, 0 failed** |
| demo332 run 1 (before the named guard strip) | 4003 passed, **4 failed**: the world.js byte guards P10, P9, PIN-GRAIN-10 and PIN-BA3-3. That is the expected surface of a world.js block; resolved by the named strip, not by re-pinned hashes. |
| demo332 run 2 | **4007 passed, 0 failed** (+6: PIN-DARK-0..4 + B) |
| demo332 `cdp_test3.mjs` (the tree's own headless e2e, producer smoke only) | **328 passed, 0 failed, 0 not run; "no page console errors"** |

- The e2e ran at EE 3055–3056: dusk, then night. So the floor shader compiled and ran live with ratio > 0, with no WebGL program error.
- **`node --check`** is clean on world.js, game3.js, test3.mjs, darkbase-pins.mjs, grain-pins.mjs and ba3-pins.mjs.
- The e2e Chrome was Playwright chromium 1248 (`NF_CHROME`). The e2e is the consumer's gate; my run is evidence, not the gate.

## Composition with earlier-queued MRs (log order), for the consumer

The brief asks for merge-ready = the exo head plus every earlier-queued MR's delta in log order.

The queued branches on origin at this pass:

| Branch | Tree | Based on (exo) |
|---|---|---|
| `ee3044-water` | demo327 | f32b318 |
| `ee3044-whistler-rework` | demo328 | f32b318 |
| `ee3044-scent-spaced` | demo329 | ae0e330 |
| `ee3050-active-sleep` | demo331 | c6c9084 |

- No demo330 branch was found on origin.
- **None of the four is composed onto the exo head** (7450f5c). Each carries a full tree built on an older exo commit.
- A composed stack of their deltas does not exist to rebase onto. Composing four other producers' trees is consumer composition and is not done here.
- This branch is therefore **rebased on the exo head only**, and the composition facts are measured below.

I checked the DARK-BASE delta as a patch with `git apply --check`, per file, against each queued tree:

| Queued tree | world.js | game3.js | test3.mjs | grain-pins.mjs | ba3-pins.mjs |
|---|---|---|---|---|---|
| demo327 (water) | applies | applies | conflict | applies | conflict |
| demo328 (whistler) | applies | applies | conflict | applies | conflict |
| demo329 (scent-spaced) | applies | applies | conflict | conflict | conflict |
| demo331 (active-sleep) | applies | applies | conflict | applies | applies |

- **The content (world.js, game3.js) applies cleanly on every queued tree.**
- The test conflicts are all in guard lines: each queued tree carries its own older hash values and tail.
- **Composition recipe.**
  1. Wrap the world.js read in each world.js byte guard in the DARKBASE strip. The helper is inline in each changed line.
  2. Append the PIN-DARK runner block at the test3 tail.
  3. Carry `darkbase-pins.mjs`.
  4. If the composed tree's baseline is not demo326, point the runner's `../demo326/` at the composed baseline. PIN-DARK-3/4 deep-compare `phasedAppliedLight` against it.
  - Caution: active-sleep, water and others touch L6-adjacent code. If any of them change `phasedAppliedLight`'s output, PIN-DARK-4's record comparison will name it.

## Blocked by name (producer level), for the consumer gate

- **Jenkins e2e:** not run as the gate (my cdp_test3 run is a smoke only).
- **Stress rung 4:** not run.
- **Pixel-level night/dusk/day captures** for PIN-DARK-1..3: not taken (consumer E2E).
- **Will's eye:** the verdict on whether night and dusk now read is his (WILL-ONLY). The R₂ knob is named above.
- **No staging, no stamp, no awsbox.**
