# DIAGNOSIS — Row 44 Sm+Ta+Ti (EE 4738 producer)

Seat: claude-quacked-hill (Opus). Base: origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517). Branch: `ee4738-row44-smtati`.

## Record check
I found no prior Row 44 landing:
- `cadence/CADENCE.md` has no ROW-44 entry;
- there are no `*ROW-44*` docs at the repo root;
- no exo commit names Row 44;
- `grep ROW44 game3.js` was empty before the port.

## Census of record
Row 44 — F-GAME-86 sand-shaping cue (PACKET-3) — NOT, missing Sm, Ta, Ti.
- **Si:** the BEAT-sandmelt toast.
- **So:** `playBeat("BEAT-sandmelt")`.
- **To (thin):** the shaping strike's own impact at the trigger sites.
- **Sm ✗:** sand's S-EARTH stood only on Row 111's placement glow and Row 65's grains.
- **Ta ✗:** nothing in the cue changed shape.
- **Ti ✗:** the only timing was the generic toast expiry (refused) and the cap of 2 (a count).

Live seams in the base tree: `sandMeltCue()` (game3.js, the F-GAME-86 block) is fired by `tryShapeStrike` (`if (struckB === BLOCK.SANDSTONE) sandMeltCue();`) and `tryChisel` (`if (shapedSand) sandMeltCue();`). It is gated by `sandMeltCueAllowed(sandMeltCuesShown)`.

## Per-leg evidence (site + player path)
| leg | mechanism (game3.js) | player path |
|---|---|---|
| **Sm** | `row44SandScentClass()` (ROW44SMTATI block) = `scentClassForBlock("SANDSTONE")` = **S-EARTH** ("dry soil, dust, ash"; GROK-1B's SANDSTONE row). The block is the one both trigger sites name. Hex from SCENT_CLASSES; state classes refused. Drawn by `row44StepSandCue` (ROW44-RUNTIME) as the sand44 mark's fill and border through `scentUiAccent` (≤0.35). | In Delta Wood (or anywhere with sandstone), strike or chisel sandstone → the cue fires ("whoa! you made sand melt!") → an S-EARTH mark stands beside the line in #bottombar. |
| **Ta** | `row44SandSettleFrame` → `shapeRecipe("block")` = ANGULAR / cube. The verb is **SHRINK**, GROK-1C's block rule "SHRINK for dug". Its measure is the sand still standing, in twelfths. The mark's `scale` is that measure, and the dataset carries family/verb/primitive/twelfths/scentClass/stage. | The mark is a small cube that shrinks as the shaped sand settles. |
| **Ti** | The cue's **own settle**: twelve stages of `ROW44_STAGE_MS` 500 ms (`ROW44_SETTLE_MS` 6000), opened by `row44SandCueFire`. That call is in `sandMeltCue` on the line after its toast, so it runs only when the cue truly fires, never past the cap. Stepped by `row44StepSandCue` in `animate()` beside `row69StepForm`. Stage n leaves 12 − n twelfths, and the mark is removed at twelve. It uses neither the toast timer nor the cap. | The cube steps down 12 → 0 over six seconds, outliving the line's 4 s stand, then disappears. |

Hook: `NOVA_FOX3.sandCue44()`.

## Derivations and rejected alternatives
1. **Sm, S-EARTH vs S-EMBER:** the line says the sand "melts", and melt rides S-EMBER in GROK-1B (melt-adjacent, BLOCK EMBER). But the thing struck and shaped at both trigger sites is SANDSTONE, and GROK-1B places SANDSTONE in S-EARTH. Colour must not lie, so the cue wears the class of the block it names. Row 111's and Row 65's S-EARTH draws are not borrowed: the class is resolved and drawn here, on the cue's own mark.
2. **Ta verb:** SHRINK is the dug verb for a block. FILL (placed) and SPLIT (broken) do not describe sand carved away. The cue's subject is a block, so the family is the block's own (ANGULAR cube); no sixth verb is used.
3. **Ti cadence:** `ROW44_SETTLE_MS` 6000 / 500 ms per twelfth is a **named design value** (DERIVED, correctable by Will). No shipped window belongs to this cue except the toast's (refused). The thermal tick (XS-1) and the melt voice (Row 105) are neighbours' mechanisms and were rejected.
4. **Tinting the shaped sand's voxels:** rejected. The trigger calls carry no cell (`sandMeltCue()` takes no arguments, and a pin counts its call text), and the sand's in-world tint is the thermal field's (XS-1/Row 111) surface.
5. **Styling #comms itself:** rejected. #comms is shared by every toast, so a class there would lie on the next line.

## Deviations, named
1. **The mark is a new element in #bottombar,** inserted after #comms and removed at settle. The page markup is unchanged.
2. **At most two cues per session (the shipped cap),** so the legs appear at most twice. The cap is a count, not this row's time leg.
3. **No MCP play pass:** the MCP play server isn't wired into this session. A stub-DOM smoke with the real Q4 and world.js code gave:

   | time | stage | twelfths | scale |
   |---|---|---|---|
   | idle | — (nothing drawn) | — | — |
   | t=0 | 0 | 12 | 1 |
   | +1.5 s | 3 | 9 | 0.75 |
   | +3 s | 6 | 6 | 0.5 |
   | +6 s | 12 | 0 | mark removed |

   The fill was `rgba(161,130,100,0.35)` (S-EARTH), and the mark stood between #comms and #banter-line.
4. **Baselines:** the hub is down, so I used those in builds/: demo306, 316, 320, 324, 326, 329, 330, 345, 363 and 368. None were missing. No platform permission prompt appeared.

## Tests
- Pristine 448a64f: 4716 passed, 0 failed.
- Ported tree: **4723 passed, 0 failed ×2** (+7 = PIN-R44-0..3, G, B, BG). The leg pins fail by name on demo368 and the guard passes.
- `node --check` is clean on game3.js, _built_module3.mjs, test3.mjs and both pins copies.
- `build3.py --lite` rc=0, with the lite.html LOADER record regenerated.
- NF_SHIP_EE:4517 appears ×1 per file. The producer did not stamp.
