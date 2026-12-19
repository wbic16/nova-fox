# DIAGNOSIS — Row 11 To+Sm+Ti on the portrait PLATES (EE 4735 producer)

Seat: claude-quacked-hill (Opus). Base: origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517). Branch: `ee4735-row11-tosmti`.

## Recorded landing, named
- `cadence/CADENCE.md`'s shipped-live table has **no** ROW-11 entry.
- git history on exo **does** record a Row 11 To+Sm+Ti landing: producer 454402d (EE 4193, `DIAGNOSIS-ROW-11-TOSMTI-ee4193.md`), stamp 76f5635 (EE 4196). The loop's pre-pick check missed it.
- That landing rides the monster intro **card** at startIntro:
  - To: a showing's own impact (A4, materialForKind);
  - Sm: a `ba11-scent` bar under the plate;
  - Ti: a showings session record line.
- Its own diagnosis records that it put no selection/click contact anywhere, and that it drew the class beside the portrait canvas rather than on it.

This brief names the portrait plate itself and a selection/click contact. So the diff strengthens the row on the plates, and the EE 4193 legs stay as they are.

## Per-leg evidence (site + player path)
| leg | mechanism (game3.js) | player path |
|---|---|---|
| **To** | `row11PlateTouchResolve(kind)` (ROW11PLATE block): material through `materialForKind(kind)` (the fox → its own flesh, M1, the `kind:fox` route of M4 rows 2/29/31), A7, force 0.3, keyed to the kind touched. `row11PlateTouch` (ROW11PLATE-RUNTIME) plays `sfx.impactSound` and counts `sfx.stats.r11PlateTouches`. Wired as `$("portrait").addEventListener("click", () => row11PlateTouch("fox"))`, beside the purse's own click handler. | Click or tap the fox's portrait in the top-left HUD (always on screen) → a soft flesh contact sounds. |
| **Sm** | `row11PlateStageFrame(kind, …)` → the shipped `row11PortraitScentClass` = `scentClassFor(kind)` (state classes refused; hex from SCENT_CLASSES). `row11StepPlate` draws it **on the plate canvas `#intro-portrait`** as a `box-shadow` glow through `scentUiAccent(cls, alpha)` (≤ SCENT_UI_ALPHA_MAX), with `dataset.row11plate`. This is the subject's class, not the realm palette. | Meet a new monster → its intro card shows → the portrait plate itself glows in the monster's class (husk S-EMBER, guardian S-METAL, wisp S-COLD, …). |
| **Ti** | `row11PlateStageFrame`: twelve stages across `ROW11_TICK_MS` 2100 ms (the card's own window, derived in the EE 4193 block), alpha = cap × stage/12, held at the cap after. Stepped by `row11StepPlate` in `animate()` beside `row11StepPortrait`. It reads only the row's own showing record (`row11PortraitShownAt` / `row11PortraitKind`): never row 2's `formAnimT`, never Joy's state (PIN-R11P-4). | Over the card's 2.1 s the plate's class glow rises 0 → 12/12 in steps: a staged opening of the portrait. |

Hooks: `NOVA_FOX3.plateTouch11()` / `plateStage11()`.

## NOT-LOCATED, named
- **Sm/Ti on the fox's HUD plate:** NOT-LOCATED for the class. Searched `SCENT_KIND_CLASS` / `SCENT_SURFACE_CLASS` (world.js) and `grep scent game3.js` for fox/player. GROK-1B has no fox or player row ("player-form … stays outside the families"), and the worn form's S-GLIMMER is Row 2's own leg, so using it would be spillover. The fox plate therefore carries To only; Sm/Ti land on the intro plate, where the subject has a class.
- **A click on the intro plate:** `#introcard` is `pointer-events: none`, and the card stands 2.1 s. I did not invent an interaction there; the always-visible fox plate is the reachable contact.

## Rejected alternatives
1. **Re-colouring the fox plate by the realm palette or a hand hex:** census-refused (realm tint), and colour must not lie.
2. **Driving Ti from the form frame clock or Joy's redraw:** census-refused as indirect or event-keyed.
3. **Editing the EE 4193 runtime (`row11RenderPortrait` / `row11StepPortrait`):** not needed. The new step reads the shipped record and draws on the plate; the shipped functions stay byte-identical.
4. **Editing M4_ROWS[11] / M4B_ASSIGN[11] (seam:null):** the contact rides the row's own block, as Rows 103/114 did. The tables stay unforced.

## Deviations, named
1. **The glow stays on `#intro-portrait` after the card hides** (invisible while the card is `display: none`). The next showing restarts it at stage 0.
2. **The fox-plate click does not stop propagation** (the purse precedent), so the document's mousedown handler still sees the press as before. No existing behaviour changes.
3. **No MCP play pass:** the MCP play server isn't wired into this session. A stub-DOM smoke with the real Q2 and world.js code gave:
   - fox click → `impactSound(M1, A7, 0.3)`, `r11PlateTouches` 1;
   - no showing → nothing drawn;
   - husk showing: stage 0 α0 → stage 6 α0.175 → stage 12 α0.35, all S-EMBER.
4. **Baselines:** the hub is down, so I used those in builds/: demo306, 316, 320, 324, 326, 329, 330, 345, 363 and 368. None were missing. No platform permission prompt appeared.

## Tests
- Pristine 448a64f: 4716 passed, 0 failed.
- Ported tree: **4724 passed, 0 failed ×2** (+8 = PIN-R11P-0..4, G, B, BG). The leg pins fail by name on demo368 and the guard passes.
- `node --check` is clean on game3.js, _built_module3.mjs, test3.mjs and both pins copies.
- `build3.py --lite` rc=0, with the lite.html LOADER record regenerated.
- NF_SHIP_EE:4517 appears ×1 per file. The producer did not stamp.
