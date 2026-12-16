# DIAGNOSIS — Row 77 So+To+Sm+Ta (EE 4745 producer)

Seat: claude-quacked-hill (Opus). Base: origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517). Branch: `ee4745-row77-sotosmta`.

## Record check
- `cadence/CADENCE.md`'s F-GAME-114 line is the EE 1757 shipped-staged fix of the wall behaviour itself (Si/Ti), not these legs.
- There are no `*ROW-77*` docs at the repo root, and no exo commit names Row 77.
- `grep ROW77 game3.js` was empty before the port.

## Census of record
Row 77 — F-GAME-114 guardian never enters the wall (PACKET-4) — NOT, missing So, To, Sm, Ta.
- **Si/Ti:** world.js `GUARDIAN_BODY_HALF_BLOCKS` 0.8 + the swept body-clear test in the move pass (`_guardianBodyClearAt`). Untouched.
- **To:** `M4_ROWS[77]` seam:null ("no wall-stop event exists in code").
- **So/Sm/Ta:** nothing. The Captain's voice and halo are Row 71's.

## The stop event (world.js untouched)
world.js is SHA-pinned by several standing checks (F-GAME-143 P10, EE2448 P9), so the stop is **read** from the world's own oracle rather than added to the move pass. `row77StepWall(now)` rides `animate()` beside `row69StepForm`. For the Hall's living guardian that is chasing (engaged or aggro) in the fox's realm:
1. `row77ProbeDir` points one sweep sample toward his quarry (the fox's cell). `ROW77_PROBE_CELLS` 0.2 is the move pass's own sample (`Math.ceil(d / 0.2)`). No probe is taken when he is on top of the fox.
2. **At the wall** means `sub._guardianBodyClearAt(g, px, py)` is true where he stands and false at the next sample: the body-clear test is holding him at Hall geometry.
3. `row77StopEdge` fires on its false → true edge (one stop) and re-arms when the probe clears.
4. `row77StopBlock` reads the solid block in the refused body box through `baseBlockAt`/`isSolid`, the same oracle the test reads. The Hall's walls and pillars are BRICK and the pedestal STONE. Past the interior span (the box crossing the perimeter line) it is the perimeter wall, BRICK (worldgen).

## Per-leg evidence (site + player path)
| leg | mechanism (game3.js) | player path |
|---|---|---|
| **To** | **M4_ROWS[77] seamed:** `{ action: "A3" (recoil: a body checked), mat: "block", force: 0.5, seam: "row77StepWall: …" }`. `m4Touch(77, { block })` resolves `materialForBlockName(block)` (BRICK → M3 stone) through m4Resolve and plays via `sfx.impactSound`, counted in `sfx.stats.m4Rows[77]`. | Draw the Captain into a chase in the Hall and lead him at a wall or pillar → when his body is refused, a stone recoil knock sounds. |
| **So** | `row77WallHold(block)`: the wall's own sound as it holds, the shipped held-hum envelope **A10** on the same material, force 0.3 (`ROW77_HOLD`). Counted `sfx.stats.r77WallHolds`. It is not his voice (Row 71) and not another seam's sound. | The stone hums on past the knock. |
| **Sm** | `row77StopFrame(block, n)` → `scentClassForBlock(block)`: BRICK/STONE → **S-STONE**. Hex from SCENT_CLASSES; state classes refused. Drawn by `row77DrawMark` as the fill of the row77 stop mark through `scentUiAccent` (≤0.35). | An ochre square stands on the wall face where he stopped. |
| **Ta** | `row77StopFrame` → `shapeRecipe("block")` = ANGULAR / cube, verb **FILL** (the block rule: FILL for placed: the wall stands whole). The measure is the stops the wall has made this visit, one twelfth each (full at twelve), via `shapeRecipe("credit", {twelfths})`. The mark's fill height is that measure. | Each stop fills the wall's square further: the wall has held him n times. |

The mark is a THREE sprite placed between his body and the wall (his body centre + the probe direction × (body half + probe)), at about head height. It stands `ROW77_MARK_MS` 1500 (DERIVED: a named design value) per stop.

Hooks: `NOVA_FOX3.wallStop77()` / `wallStops77()`.

## Rejected alternatives
1. **Instrumenting world.js's move pass (a stop counter on the monster):** the most direct hook, but world.js is SHA-pinned by standing checks, and editing it would re-pin other rows' guards. The world's own predicate gives the same event read-only.
2. **So = the Captain's voice or slam:** Row 71 / the fight's, census-refused.
3. **Sm from the guardian's class (S-METAL):** that is his halo (Row 71's). The stop is the wall's doing, and the wall is BRICK.
4. **Ta keyed to clearance remaining:** at the stop the clearance is zero by definition, so it has no measure. The stops counted are the wall's own measure.

## Deviations, named
1. **The stop is read toward the quarry:** a slide along a wall while he is not heading into it is not a stop. A wall between him and the fox (the F-GAME-114 rush case) is.
2. **Seaming M4_ROWS[77]** changes a table entry the census recorded as null, as the brief directs. The M4 suite's unseamed/wired checks stay green: the row now resolves through the "block" route.
3. **No MCP play pass:** the MCP play server isn't wired into this session. A smoke with the **real `Subspace`** (world.js) and the real Q4/Q2 code walked the guardian west toward a fox beyond the west wall:
   - the stop fired once at px 20.6, the last clear position;
   - block BRICK, S-STONE, 1/12;
   - sounds `impactSound(M3, A3, 0.5)` then `(M3, A10, 0.3)`, `r77WallHolds` 1;
   - the mark was shown;
   - standing at the wall did not re-fire.
4. **Baselines:** the hub is down, so I used those in builds/: demo306, 316, 320, 324, 326, 329, 330, 345, 363 and 368. None were missing. No platform permission prompt appeared.

## Tests
- Pristine 448a64f: 4716 passed, 0 failed.
- Ported tree: **4724 passed, 0 failed ×2** (+8 = PIN-R77-0..4, G, B, BG). The leg pins fail by name on demo368 and the guard passes.
- `node --check` is clean on game3.js, _built_module3.mjs, test3.mjs and both pins copies.
- `build3.py --lite` rc=0, with the lite.html LOADER record regenerated.
- NF_SHIP_EE:4517 appears ×1 per file. The producer did not stamp. world.js is byte-identical.
