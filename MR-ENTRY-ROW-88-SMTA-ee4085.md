# MR-ENTRY — Row 88 Sm+Ta (EE 4085, producer)

Branch `ee4085-row88-smta` — one commit, producer stage only (not merged, not shipped).

Row 88 — Character audio set (F-GAME-34..39) — was NOT, missing exactly Sm and Ta (census PACKET-5; identity judged and named as the fox's synthesized sfx kit, per the briefs note):

- **Sm (was none):** the fox is player-form, outside M3's kind classes, so no kind or surface class can name him. Now the step resolves its own class at its own event from what the footfall touches: `row88GroundBlockName` reads the ground block under the fox on the shipped landing column (WATER when wet), and `row88StepScentClass(block)` = `scentClassForBlock(block)` through GROK-1B's block table (GRASS/WOOD S-GROWTH, STONE S-STONE, WATER S-WATER), hex from SCENT_CLASSES, state-marked refused, no hand hex, no new table row, unnamed blocks null — fired in updatePlayer's bobPhase stride edge, beside `sfx.step()`.
- **Ta (was "sprite-frames" only):** `row88StepShapeFrame` resolves the step's shape through the M6 resolver — `shapeRecipe("credit", {twelfths})` → family ANGULAR, primitive "shield-hex", verb FILL, twelfths keyed to the feature's own quantity: this session's own stride count (one twelfth per stride-edge step, capped at twelve; the count rides the frame uncapped) — and carries `shapeRecipe("player-form")`'s primitive "sprite-frames" as `playerPrimitive`. `row88RenderStep` draws a shield-hex glyph low over the canvas wearing the frame's class hex as its fill, its fill height the frame's FILL measure, standing over ROW88_FLASH_MS = 600 under `row88StepGlyph` beside autoCaptureStep; frame recorded in `row88StepLast`, on the glyph's dataset, and exposed by the `stride88` hook.

Rejected, named in DIAGNOSIS: a kind-table class (no kind is the fox), a surface-table class (no surface entry names a footfall), the worn form's S-GLIMMER (Row 2's leg — spillover), firing at jump or hurt (neither is a ground contact), the player-form recipe alone as the Ta leg (family null, no verb — the census's own finding), and TURN/SHRINK/NOTCH/SPLIT.

Pins: PIN-R88-0..4/G/B/BG (+8). Fail-on-baseline vs demo368: PIN-R88-0..4 FAIL by name, PIN-R88-G PASS. `node --check` clean; `build3.py --lite` rc=0; producer tree unstamped (NF_SHIP_EE:4083 ×1). Test counts and hashes: see the producer RESULT.

Consumer: merge, unit gate, Jenkins once, stamp, archive both homes, deploy.sh only, Gumroad, wiki-sync, work measure, Rule 18 re-score of Row 88, retire branch.
