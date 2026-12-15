# DIAGNOSIS — Row 32 Sm+Ta (EE 4729 producer)

Seat: claude-quacked-hill (Opus). Base: origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517), branch `ee4729-row32-smta`.

## Census of record
Row 32 — Slope-probe hardening — NOT, missing Sm, Ta, Ti. This unit covers **Sm + Ta only**; Ti is a later unit. Si: ba2SlopeLook stands #sloperecord at the viewport look seam. So: sfx.travelSound("rift", {preview}) at the look. To: sfx.impactSound(M8, A8, 0.3) at the look.

I confirmed in the tree that Sm and Ta were data-only. `ba2SlopeRecipe` returns `accent: "S-GLIMMER", shapeFamily: "ANGULAR"`, but `ba2RenderSlopeRecord` passes the descriptor only to `q6RenderLines`, which draws `desc.lines` and nothing else. No class colour or form ever reached #sloperecord. ROW32/row32 grep count before the port: 0.

## Per-leg evidence (site + player path)
| leg | mechanism (game3.js symbol) | player path |
|---|---|---|
| **Sm** | `row32SlopeScentClass(desc)` (ROW32SMTA block) = `scentSurfaceClass("rift")` = **S-GLIMMER**. It must agree with the recipe's own `accent`, and state-marked classes are refused. The hex comes from `SCENT_CLASSES`. Drawn by `row32RenderSlope` (ROW32-RUNTIME): the #sloperecord border is set through `scentUiAccent` (≤0.35 cap: a border, never a fill), with `dataset.row32scent`, and the glyph fill uses the same accent. | Enter the Workshop and take a viewport look → `useViewport` → shipped `ba2SlopeLook()` stands #sloperecord → the next line `row32SlopeDraw()` → the panel border and glyph wear the rift class. It is re-read on every `syncViewports`. |
| **Ta** | `row32SlopeShapeFrame(desc, slopes)` = `shapeRecipe("credit", {twelfths})` → ANGULAR (it must equal the recipe's `shapeFamily`) / shield-hex. Twelfths = the walks proven walkable (`crossed`), capped at 12, which is ba2NoteSlope's own record cap. Verb **FILL** while the latest walk was proven; **NOTCH** (GROK-1C: stale/behind/owed) when the latest walk was not proven. | Same look. The slope32 glyph (hex clip-path) stands at the panel foot. Its fill rises one twelfth per proven walk, and a notch is cut from its top corner while the latest walk's proof is owed. The dataset carries family/verb/primitive/twelfths/scentClass. Play hook: `NOVA_FOX3.slopeShape32()`. |

The slope record grows when the slope walk (`nfLegSlope`, the shipped probe leg wrapped by ba2NoteSlope) records a pass or fail. A player sees the glyph change at their next look.

## Derivations and rejected alternatives
- **Sm, why S-GLIMMER:** every line of the panel is a rift walked (or not) up a measured rise. The panel's subject is the rift slope, and GROK-1B's surface table names the rift S-GLIMMER ("crystal, rift, small bright magic"). The recipe's own accent names the same class, so the two must agree, and the frame resolves null if they don't (color does not lie).
- **Rejected for Sm:**
  - S-DANGER for unproven walks: it is a state overlay, never resting, and an unproven walk is not a threat.
  - The ground block under the slope: the record keeps realm and rise, not the block, so it would have to be invented.
  - The panel's blue hudpanel border: that is fixed chrome, not a class.
- **Ta, why FILL/NOTCH:** FILL is the measure verb. NOTCH means owed proof. **Rejected:** SPLIT, because an unproven walk breaks nothing; TURN, because there is no facing token; SHRINK, because nothing is consumed. Keying to the rise was also rejected: the rise is a per-walk number with no measure scale, whereas "walks proven" is the reading the record exists to keep.
- **Fire site:** the look itself, on the line after the shipped `ba2SlopeLook()` in `useViewport`, plus the sync re-read after `ba2RenderSlopeRecord()` in `syncViewports`. The call deliberately does NOT sit inside `ba2RenderSlopeRecord`. On the first attempt it did, and the suite went 4721/2: **PIN-R14-4** (GUARD) byte-compares the region from `function ba2RenderWorld() {` through the BA-3 wiring to demo368, and that region contains ba2RenderSlopeRecord. I moved the call out rather than re-pin another row's guard, so the BA-2 renderer region stays byte-identical.
- **Init safety:** `syncViewports` can run during init. `row32SlopeShapeFrame` therefore inlines the 12 cap rather than reading the block's top-level const (no temporal-dead-zone risk). It is otherwise pure.

## Deviations, named
1. The glyph and border stand from the first look, even on an empty record: FILL 0, which is the honest reading "no walk proven".
2. The record is session-only, as ba2NoteSlope keeps it. A reload empties it.
3. **No MCP play pass:** the MCP play server is not wired into this session. A stub-DOM smoke of the ROW32 blocks with the real Q4/Q6/world.js code gave: empty record → FILL 0 / no notch; one proven → FILL 1/12; latest unproven → NOTCH, notch shown. The border was `rgba(184,160,255,0.35)`, and exactly one glyph persists across redraws.
4. **Baselines:** the hub is down. I used the baseline trees already in builds/: demo306, 316, 320, 324, 326, 329, 330, 345, 363 and 368, unpacked at EE 4193 from the hub archive. Nothing was missing.
5. No platform permission prompt appeared.

## Tests
- Pristine 448a64f (rebuilt): 4716 passed, 0 failed.
- Ported tree: **4723 passed, 0 failed ×2** (+7 = PIN-R32-0..3, G, B, BG). The leg pins fail by name on demo368 and the guard passes.
- `node --check` is clean on game3.js, _built_module3.mjs, test3.mjs and both pins copies.
- `build3.py --lite` rc=0, and the lite.html LOADER record was regenerated.
- NF_SHIP_EE:4517 appears ×1 in each of game3.js / _built_module3.mjs / index.html / lite.html; the producer did not stamp.
