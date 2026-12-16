# DIAGNOSIS — Row 107 So+Sm+Ta (EE 4756, producer: claude-rock-mountain, Opus seat)

## Census of record (immersion-census-ee3080, PACKET-6, demo333)
Row 107 — F-GAME-132 drag re-captures — NOT, missing So, Sm, Ta.
- Si ✓: dragCaptureTry takes the pointer lock and the view follows the mouse.
- To ✓: `m4Touch(107)` WOOD A4 at the capture edge, plus the drag-land `m4Touch(107, {force: 0.3})`.
- Ti ✓ (thin): the AUTO_CAPTURE_RETRY_MS 500 ms retry cadence.
- None of these is rebuilt or re-labelled here; all are guard-pinned (PIN-R107-G). Ti is not part of this unit.

## Record check (EE 4756)
- `cadence/CADENCE.md:405` ("F-GAME-132 | 2231 | in flight") and `:438` ("F-GAME-132 (demo245→demo246) … shipped-staged EE 2254"): these are the ship of the drag re-capture itself (Si/To/Ti). **No landing was found for So, Sm or Ta.**
- In the base game3.js, a grep for `ROW107|row107|dragCaptures107` finds 0 hits.
- The only sounds at the capture edge are `m5Seam(85,"ui","press")` (row 85's, INDIRECT) and `m5Seam(107,"own")`. The second only increments `M5_SEAMS[107]` and returns null (game3.js:951–953, `family === "own"` → no sound), so it is a silent counter, not a voice. **So is genuinely absent.**
- Base: origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517). I fetched at start and it had not moved. Branch `ee4756-row107-sosmta` is cut from it.

## The drag re-capture sites — LOCATED (current tree, after this diff)
- **dragCaptureBegin** (game3.js:28423): a canvas-origin left/right press. It is called from the document mousedown handler (:28810), whose first line is `sfx.unlock()`.
- **dragCaptureTry** (:28590): while the drag is held, it asks for the lock with `m4CaptureCause = "drag"` on the AUTO_CAPTURE_RETRY_MS floor (:28377).
- **pointerlockchange** (:28671): on the locking edge it calls `m4CaptureContact()`.
- **m4CaptureContact** (:28563): the `cause === "drag"` branch is the re-capture act. It is where `m4Touch(107)` stands, and it is where this row's legs fire (:28570).
- **dragCaptureEnd / pointerlockchange's dragCaptureClear:** the drag lets go, or the lock ends. These hide the mark.
- **The locked mousemove** (the `state.yaw -= e.movementX * 0.0023` line, :28788): the look the drag turns.
- world.js is not edited (guard-pinned).

## Per-leg evidence (all three keyed to one event: a held drag re-taking the lock)

| Leg | Mechanism (file + symbol) | Player path that invokes it |
|---|---|---|
| **So (NEW)** | game3.js `playRow107Grip(kit, f)` (ROW107SOSMTA pure block, :7839–:7920), with the grip from `row107DragFrame` (:7898). It plays one rising triangle tone through the shipped `kit.tone`. The tone starts at the drag's material body (`materialForBlockName("WOOD")` = M2, bodyHz×2 = 352 Hz) and slides up a perfect fifth (+176 Hz → 528 Hz) over A4's decay×1.5. Counted in `sfx.stats.dragCaptures107`, but not while muted. The block makes no m5Seam, uiSound, impactSound or m4Touch call (pinned), so it is neither row 85's press nor the To record. | Press and hold a mouse button on the canvas while unlocked, then move → mousedown runs `sfx.unlock()` → `dragCaptureBegin` → `dragCaptureTry` → the browser locks → `pointerlockchange` → `m4CaptureContact` drag branch → `row107CaptureFire(now)` (:28516). |
| **Sm (NEW)** | `row107ScentClass()` resolves `scentClassForBlock(ROW107_BLOCK)`. `ROW107_BLOCK` = "WOOD", M4_ROWS[107]'s own material (`blockname:WOOD`), which gives **S-GROWTH**. State-marked classes are refused. The hex comes only from SCENT_CLASSES and the accent through `scentUiAccent(cls, SCENT_UI_ALPHA_MAX)`; there is no colour literal in the block (pinned). `row107DrawBar` (:28529) paints it as the border and fill of the drag's own mark: `#drag-mark107`, a 48×8 px bar 30 px under the crosshair. The drag had no rendered surface of its own in the base tree, so this mark is part of the leg's diff, as the brief allows. | Same capture: the bar appears at the re-capture in S-GROWTH. |
| **Ta (NEW)** | `row107DragFrame(lookRad, captures)` resolves `shapeRecipe("block")` to **ANGULAR** (cube; "hold, guard, measure": the drag holds the view). The verb is **FILL**, through the credit resolver (the Row 49/61/74/85 precedent). **The quantity is the look the drag has turned since its capture:** `row107Look` (:28525), fed by the locked mousemove on the line before the shipped yaw update (:28787). It accumulates |dx|+|dy| × 0.0023 rad/px, the shipped mouselook rate, only while the drag holds the capture. The result is in twelfths of `ROW107_SPAN_RAD` (a half turn): 15° of look per twelfth, capped at 12. `row107StepDrag` (:28544, from animate() :30809) redraws the bar whenever the twelfths change. The fill runs left to right, unlike row 85's bottom-up centred square. | While still dragging, turn the view: the bar fills 1/12 per 15° turned. Releasing the button, or losing the lock, hides it; the next re-capture starts it empty. |

Readable in play: `NOVA_FOX3.dragCapture107()` (:32232) returns the last frame (class, accent, family, verb, lookRad, twelfths, captures, grip).

## Design choices and rejected alternatives
1. **Ta quantity is the look turned, not re-captures per drag.** Any unlock ends the tracked drag (`dragCaptureClear` in pointerlockchange), so a single drag can be captured at most once. A per-drag re-capture count would therefore always read 1: a frozen glyph. The look turned is what the re-capture exists to give the player (the view follows the mouse). REJECTED: re-captures per session. That is a session tally, and the auto-capture glyph of row 85 already counts captures.
2. **Sm keyed to WOOD (the shipped touch material).** I named it and routed it through `scentClassForBlock`, with no hand mapping. This matches row 85, whose capture contact is the same WOOD record. Same smell, same kind of thing.
3. **The mark is its own element, below the crosshair.** REJECTED: re-using or recolouring row 85's centred `.ba2-85-glyph`. That would re-label a neighbour's surface.
4. **So timbre:** a pitched, rising tone, so it cannot be confused with the unpitched UI press (row 85) or the noise-plus-body M4 impact (the standing To).

## Named deviations and risks
- **So and the press coincide:** at the drag capture edge the player hears row 85's press, the M4 A4 touch, and now the grip. They are layered but distinct. Nothing was removed.
- **Captures field:** `captures` (a session count) rides in the frame for the record only. It is not drawn.
- **Baselines not obtained:** demo368, and the older siblings demo306/316/320/324/326/329/330/331/345/356/363, are not in this clone's builds/, and the hub (aletheia-core) is down. So PIN-R107-B is in the baseline-absent failure set. **Fail-on-base evidence instead:** I ran the pins against pristine origin/exo 448a64f `game3.js` + `world.js` (extracted with `git show`). PIN-R107-0..4 FAIL by name and PIN-R107-G PASSES.
- **Play verification:** not run on the MCP play server in this unit, because it was not reachable from this seat. Browser automation is barred. The evidence is the code path plus executing pins: the pure block runs against a mock kit and real mouse-pixel arithmetic, and the runtime wiring is string-pinned (the drag branch call, the mousemove line placed right before the shipped yaw line, the animate() step, and the hide on release or unlock).
- I did not encounter a platform permission prompt.

## Unit suite (builds/demo369; same node layout for both runs)
- Pristine (origin/exo 448a64f, recorded first in this unit with the edits stashed): **4542 passed / 94 failed**. All 94 are in the baseline-absent set on this node.
- This tree, run 1: **4548 / 95**. Run 2: **4548 / 95**, with an identical failure set. Delta: +6 passes (PIN-R107-0..4, G) and +1 fail (PIN-R107-B, baseline absent). Everything else matches pristine (the FAIL lines were diffed).
- `node --check` is clean on game3.js, test3.mjs and row107sosmta-pins.mjs. NF_SHIP_EE appears exactly once and still reads `NF_SHIP_EE:4517`; no stamp was minted. The loader was rebuilt with `build3.py --lite`: the lite.html LOADER hash record is regenerated, and assets/4517 stays ignored. world.js is untouched.
