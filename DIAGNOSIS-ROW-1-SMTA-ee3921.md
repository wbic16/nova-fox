# DIAGNOSIS — ROW-1-SMTA (EE 3921): In-game idea door, Sm + Ta

## Census finding (EE 3080, PACKET-1, demo333)
Row 1 | In-game idea door | Si ✓ · So ✓ · To ✓ · Sm ✗ · Ta ✗ · Ti ✓ | NOT.
- Sm ✗: "the door's warm glow/lamp (0xffb84d/0xffc37a) pre-dates M3 and is not an M3 class assignment; the only S-GLIMMER accent is the BA-1 plaque (BA1_PROVING_SPEC.provingdoor, row 62), which is row 62's, not row 1's."
- Ta ✗: "shapeFamily POINTED is data-only (BA-1 header says 'no family glyph exists — data only'; sec.dataset.family only), again row 62's record; the door frame is the shipped box geometry."

## Already-complete check (EE 3921, live demo369 tree)
Not complete: no `ROW1`/`row1Door`/`tellingDoorGable` mechanism existed in game3.js or test3.mjs; the glow pane carried only the literal warm colour and the door frame only posts/lintel/step. Port proceeded. (cf. Rows 87/94, which were already complete — Row 1 is not.)

## Grounding for the two legs (the door's own records, not invented vocabulary)
- BA1_PROVING_SPEC.provingdoor (game3.js, BA-1 EE 2972): `{ row: 62, title: "The telling door", accent: "S-GLIMMER", shapeFamily: "POINTED", sound: { family: "ui", arg: "door" }, touch: { material: "door", action: "A4", force: 0.4 } }`. The accent and family were the door's own named values, held as data on row 62's surface. Row 1's legs make both of them the door's own, in play.
- Sm class: `scentSurfaceClass("frame")` = S-GLIMMER (world.js SCENT_SURFACE_CLASS: rift/frame/bore/collectible are "small bright magic"). The telling door is a frame standing in the world; its surface class is the table's, not a new entry — world.js untouched.
- Ta family: POINTED as BA-1 named it. GROK-1C's POINTED taste ("harm, reach, speed") is the family table's gloss for its item classes; the door takes the family's geometry (a point), not an item class — the recipe names its family itself, the Row 18 fixture precedent (fixtures stand outside M6_FAMILIES' class lists; PIN-M6-P3 untouched).

## Mechanism
- Sm pure block: game3.js :1157–1224 (ROW1SM-BEGIN..END, after ROW96SM-END). `ROW1_SM` record; `ROW1_FLASH_MS = 900` (DERIVED); `ROW1_FLASH_TIER = 0.6` (DERIVED); `ROW1_GLOW_BASE = 0xffb84d` (shipped warm, KEPT). `row1DoorScentClass()` = `scentSurfaceClass("frame")`; `row1DoorScentHex()` = class anchor #b8a0ff, never a state class; `row1GlowHex()` = `scentSurfaceTint(ROW1_GLOW_BASE, cls)`; `row1FlashK(age, dist)` = `scentHaloK(0.6, dist) × (1 − age/900)²`; `row1DoorOpened(now)` records `ROW1_SEAMS[1]`, arms `row1DoorScentAt`, returns the CSS colour.
- Sm wiring: toggleIdeas :18273 — `if (show && !m5DoorWas) row1DoorOpened(performance.now());` on its own line under the same closed-to-open condition, directly after the verbatim M5 seam line. Runtime :8829 `row1StepDoorGlow(d, now)` called from `doorStep`: while the flash lives, `tellingDoorGlow.material.color` = the class-tinted hex and opacity = 0.5 + 0.35·k; when spent, base colour/opacity restored and the record clears. The shipped PointLight lamp is untouched.
- Ta pure block: game3.js :1742–1786 (ROW1TA-BEGIN..END, inside the Q4/M6 lifted region, before ROWB1). `ROW1_TA` record; `ROW1_SILHOUETTE_KEY` (DERIVED); `ROW1_APEX_H = 0.52` (DERIVED); `ROW1_GABLE_HALF = 1.08` (the shipped lintel half-span, KEPT); `ROW1_GABLE_ANG = atan2(apex, half)`; `ROW1_APEX_REST = 0.55` (DERIVED). `row1DoorShapeFrame({told, inWorld})`: FILL via `shapeRecipe("credit", {twelfths})`, twelfths = round(12 × inWorld/told) clamped, fill = the resolver's own; apexScale = 0.55 + 0.45 × fill; null on non-object input.
- Ta wiring: buildTellingDoor :8786 builds `tellingDoorGable` (two BoxGeometry(1.24, 0.18, 0.26) bars in frameMat, rotated ∓ROW1_GABLE_ANG, group at lintel top y=3.23) and adds it to the door group; doorStep :8857 re-reads the frame from `BACKEND.ideaRows` (told vs status "shipped") and sets `tellingDoorGable.scale.y = frame.apexScale`, recording `row1DoorShapeLast`.

## Verb and class choices, with rejected alternatives
- Sm: S-GLIMMER via the frame surface (above). Rejected: S-GROWTH via the WOOD block class (the M4 touch names the push's material, not the door's surface; the door's own BA-1 accent already names S-GLIMMER); a new SCENT_SURFACE_CLASS entry (no new vocabulary — "frame" already exists).
- Ta verb: FILL (the credit's measure verb; the door's measure is its lifecycle share in the world). Rejected: TURN (a value shown on a token; the door's facing is shipped and aimed at Arrival), SHRINK (consumed/eaten), NOTCH (stale/owed), SPLIT (broken/spent). No sixth verb.

## Scope held
Smell→colour and shape only. No sound, touch, TIME, sight or economy mechanism touched; world.js untouched; idea lifecycle, submit path, hover line and panel copy byte-as-shipped (guard PIN-R1-G).

## Named re-pins
None. First ported run was 4219 passed / 2 failed — PIN-M5-timing and PIN-BA1-5 (GUARD), both of which pin the M5 seam line `if (show && !m5DoorWas) m5Seam(1, "ui", "door");` verbatim. The first port form shared that line; the wiring was re-formed (the Sm call on its own line, same condition, seam line verbatim including its comment) and both pins pass unmodified on the final tree: 4221/0 ×3.
