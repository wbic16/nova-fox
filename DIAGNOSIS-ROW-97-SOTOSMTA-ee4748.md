# DIAGNOSIS — Row 97 So+To+Sm+Ta (EE 4748, producer: claude-ashfall-haven, Opus seat)

## Census of record (immersion-census-ee3080, PACKET-5, demo333)
Row 97 — F-GAME-127 enemies walk, never teleport — NOT, missing So, To, Sm, Ta. It is on the M6 none-landed list.
- Si ✓ / Ti ✓ the interpolated render between ticks (MONSTER_TICK_MS 650, MONSTER_SNAP_CELLS 2.0; monsterWorldPos reads px/py). Not rebuilt; read only.
- So ✗ only the Captain's peg strike sounds on a stride.
- To ✗ M4_ROWS[97] is seam:null.
- Sm ✗ the M3 halos are indirect.
- Ta ✗ only the Captain/Honeybear gaits exist.

## Record check (EE 4748)
- `cadence/CADENCE.md:361`: "F-GAME-127 enemy locomotion, never teleport (demo213→demo214) … in flight". That is the locomotion mechanism itself (the Si/Ti legs, later shipped), **not** a landing of So/To/Sm/Ta. **No landing found for any of the four legs.**
- grep in base game3.js for `ROW97|row97|footfalls97|r97Step`: 0 hits.
- Base: origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517), fetched at start and unmoved. Branch `ee4748-row97-sotosmta` cut from it.

## The walk/step site — LOCATED (read from game3.js; world.js untouched)
- **The site:** game3.js `syncMonsterMeshes`, which runs every frame. `const alpha127 = monsterRenderAlpha(now); const ip127 = interpMonsterPos(m, alpha127); … mesh.position.set(...) // F-GAME-127: the interpolated base, set directly` (:17990 onward). That is the walk as the player sees it: continuous, never a teleport.
- **No shipped step event exists** (M4's own why: "enemy steps are a per-frame pose, with no step-contact event"). The honest step is **the distance actually walked along that interpolated path**. `row97StepWalk` accumulates the frame-to-frame |Δ(px, py)| per mesh, and each `ROW97_STRIDE_CELLS` (1 cell, the grid unit the walk crosses) is one step.
- **Re-placements are not steps:** a frame jump over `MONSTER_SNAP_CELLS` (2.0, the shipped re-placement threshold) is not counted and restarts the walk.
- **world.js is not edited** (it is SHA-pinned by standing checks). The state is read from game3.js, as Row 77 did, and PIN-R97-G checks that world.js carries no ROW97 code.
- **Walkers:** every monster kind except the wisp (stationary) and the guardian. The guardian's stride already sounds through the shipped `captainPegStrike` at his own stride seam. Adding a second footfall would double his step, and re-labelling his would be barred.
- M4_ROWS[97] stays `seam: null`, byte-identical (guard-pinned). This row seams itself with its own record ROW97_TOUCH (the 7/24/37/63/68/86 precedent).

## Per-leg evidence (all four keyed to one event: a walker's step)

| Leg | Mechanism (file + symbol) | Player path that invokes it |
|---|---|---|
| **So (NEW)** | game3.js `playRow97Footfall(kit, f)` (ROW97SOTOSMTA pure block, :7839). Each walker has its own footfall: a burst through the shipped `kit.noise`, filtered at **its own body's material** (`materialForKind` → IMPACT_MATERIALS filterType at baseFreq/2: a husk is 120 Hz lowpass flesh, a bouncer 1050 Hz highpass metal), with the A8 step envelope's decay ×2. The level follows the scent distance ramp (`scentRamp`: full by 16 blocks, silent past 48). Counted in `sfx.stats.footfalls97`. No peg strike, signature voice or M5 seam is used (pinned). | Any walking enemy within 48 blocks moves → `syncMonsterMeshes` → `row97StepWalk(m, mesh, ip127, p, now)` (:17992, the line after the interpolated position set) → a step each cell walked. |
| **To (NEW)** | `playRow97Touch(kit, f)` with own record `ROW97_TOUCH` = {A8 step, force 0.15 + 0.2·ramp}, on **the ground it steps on** (`materialForBlockName` of the block under the walker, read with baseBlockAt; grass and stone differ). Through `sfx.impactSound`, counted in `sfx.stats.r97StepTouches`. So is the walker's body and To is the ground's answer. | Same step. |
| **Sm (NEW)** | `scentClassFor(kind)` through GROK-1B (husk S-EMBER, moss S-GROWTH, flicker S-COLD, …). A state-marked class is refused. The hex comes only from SCENT_CLASSES, with no hex literal (pinned). Drawn as **the print the step leaves on the ground** (`row97DropMark`, ROW97-RUNTIME :17725), at the walker's feet, at `SCENT_UI_ALPHA_MAX`, fading over ROW97_MARK_MS (2 ticks) in `row97StepMarks` (:17797). Not the M3 halo. | Same step; the fading runs every frame. |
| **Ta (NEW)** | `row97StepFrame` resolves `shapeRecipe("monster:" + kind)` → family **BEAST** with the kind's own silhouette key. Verb **FILL**: the steps of the current walk in twelfths. It starts at 1 on the first step after a rest of ROW97_REST_MS (2 ticks) and caps at 12. The print is a `RingGeometry` whose arc sweeps twelfths/12 of a turn, so a walk that keeps going leaves fuller prints. Readable in play through `walkStep97` (:32259). | Same step. |

## Design choices and rejected alternatives
1. **A step at each monster tick (gx/gy change) in world.js:** REJECTED. It would require editing SHA-pinned world.js and would sound the tick, not the walk the player sees. The interpolated path is the visible walk.
2. **A per-frame pose as the step (like the Captain's stride phase):** REJECTED for the other kinds, which have no stride clock. Distance walked is the walk's own measure and is kind-agnostic.
3. **The guardian included:** REJECTED, to avoid doubling his shipped peg-strike seam.
4. **Sm on the moving mesh's halo:** REJECTED. That is M3's surface (indirect). The print on the ground is the step's own surface.

## Named deviations and risks
- **Voice rate gate:** at most one footfall+touch voice per `ROW97_VOICE_GAP_MS` (120 ms) across all walkers, so a pack is a patter, not a roar. Every step still draws its print and records its frame. Up to 24 prints are kept (the oldest is recycled).
- **Distance gate:** walkers beyond 48 blocks (ramp 0) neither sound nor print; the frame is still recorded.
- **Hidden walkers:** the step runs only while the mesh is drawn (the shipped `mesh.visible` branch), so a walker in its dark phase leaves no print and makes no sound. That matches what the player can see.
- **Bouncers:** their bounce arc moves along the same interpolated path, so their travel steps too (on their metal body / the ground). Their hang/spring seams (Rows 80/83) are untouched.
- **Baselines not obtained:** demo363 and demo368 are not on this node or in any git ref, and the hub is down. demo306/316/320/324/326/329/330/331/345 were restored from the local ref `ee3272-row65-ta` (untracked); demo356 was already present. So PIN-R97-B is in the baseline-absent failure set. **Fail-on-base evidence instead:** the pins were run against pristine origin/exo 448a64f `game3.js`. PIN-R97-0..5 FAIL by name and PIN-R97-G PASSES.
- **Play verification:** not run on the MCP play server in this unit, and browser automation is barred. Evidence is the code path plus executing pins: the pure block is extracted and run, including a 100-frame simulated walk, and the runtime wiring is string-pinned.
- No platform permission prompt was encountered.

## Unit suite (builds/demo369, baselines as above)
- Pristine (origin/exo 448a64f, recorded at EE 4731 on a clean restore; base unmoved): **4571 passed / 77 failed**. All 77 belong to the baseline-absent set.
- This tree, run 1: **4578 / 78**. Run 2: **4578 / 78**, identical failure set. Delta: +7 passes (PIN-R97-0..5, G) and +1 fail (PIN-R97-B, baseline absent); otherwise identical to pristine (diffed).
- `node --check` passes on game3.js, test3.mjs and row97sotosmta-pins.mjs. NF_SHIP_EE appears once, still `NF_SHIP_EE:4517`. Loader rebuilt with `build3.py --lite`. world.js is untouched.
