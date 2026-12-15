# DIAGNOSIS — Row 22 To+Sm+Ta+Ti (EE 4741 producer)

Seat: claude-quacked-hill (Opus). Base: origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517). Branch: `ee4741-row22-tosmtati`.

## Record check
I found no prior Row 22 landing:
- `cadence/CADENCE.md` has no ROW-22 entry;
- there are no `*ROW-22*` docs at the repo root;
- no exo commit names Row 22;
- `grep ROW22 game3.js` was empty before the port.

## Census of record
Row 22 — F-GAME-50 Hall name (PACKET-2) — NOT, missing To, Sm, Ta, Ti.
- **Si:** the BEAT-barrow Hall-entry toast, plus the speedrun split "The Unexpected Hall" toasted by srFireSplit.
- **So:** `playBeat("BEAT-barrow")`.
- **To, Sm, Ta, Ti:** nothing at the naming.

## The naming seam (two sites, one naming)
1. **The Hall-entry edge in `animate()`** (quest-gated): `playBeat("BEAT-barrow"); toast(BEAT_LINES["BEAT-barrow"], 7000);`. `row22HallNamed(performance.now())` is called on the next line.
2. **`srFireSplit`**, when the split is the Hall's (`beat === "BEAT-barrow"`): `row22HallNamed` is called after its toast. During a speedrun both sites fire on the same step through the doorway, because the wrapped `playBeat` calls srFireSplit. `row22NameEdge` names the Hall once per `ROW22_NAME_MS` window.

## Per-leg evidence (site + player path)
| leg | mechanism (game3.js) | player path |
|---|---|---|
| **To** | `row22HallTouchResolve()` (ROW22TOSMTATI block): the Hall's own stone, `materialForBlockName("BRICK")` = M3, through the shipped step envelope **A8** (E-STEP: the fox steps into the Hall that is named), force 0.5. `row22HallTouch` (ROW22-RUNTIME) plays `sfx.impactSound` and counts `sfx.stats.r22HallNamings`. | Walk down the Nova shaft into the Unexpected Hall → the beat speaks, and a stone step sounds once with it. A speedrun's split on the same step adds no second touch. |
| **Sm** | `row22HallScentClass()` = `scentClassForBlock("BRICK")` = **S-STONE**. Worldgen builds the Hall's walls, floor and ceiling of BLOCK.BRICK (world.js, the `D.floorY` / `D.ceilY` rows). Hex from SCENT_CLASSES; state classes refused. Drawn on the hall22 mark (border + fill) through `scentUiAccent` (≤0.35). | The Hall-name mark under the naming line wears ochre stone. |
| **Ta** | `row22HallNameFrame` → `shapeRecipe("block")` = ANGULAR / cube (a hall holds), verb **FILL** (GROK-1C's block rule: FILL for placed: the Hall stands built). Its twelfths are the naming's stage, via `shapeRecipe("credit", {twelfths})`. The dataset carries family/verb/primitive/twelfths/scentClass. | The mark is a small cube that fills from below. |
| **Ti** | The naming's **own build clock**: twelve stages of `ROW22_STAGE_MS` 500 ms from the naming, then held full one stage, done at `ROW22_NAME_MS` 6500. Stepped by `row22StepHallName` in `animate()` beside `row69StepForm` (performance.now clock); the mark is removed when done. It uses neither the 7000 ms entry toast nor the 3500 ms split toast. | Over 6.5 s after entering, the cube builds 0 → 12/12, holds, and leaves. |

Hooks: `NOVA_FOX3.hallName22()` / `hallTouch22()`.

## Rejected alternatives
1. **To as the narration or split toast re-labelled:** those are So and Si. The touch is a separate impact on the Hall's stone.
2. **Sm from the Deep Stone or the guardian:** the Deep Stone is the quest goal, a separate seam (DEEPSTONE would also be S-STONE). The guardian is the boss row's subject. The Hall's name names the Hall, and the Hall is BRICK.
3. **Styling #comms:** it is shared by every toast, so a class there would lie on the next line.
4. **A cadence from the beat's audio length:** that is the narration's (So). The 500 ms stage is a named design value (DERIVED), the same idiom as Row 44, correctable by Will.

## Deviations, named
1. **The mark is a new element in #bottombar,** after #comms, removed when done. The page markup is unchanged.
2. **The entry beat is quest-gated (shipped).** After the quest is done, only the speedrun split names the Hall. In a normal post-quest visit there is no naming, so no legs, exactly as there is no beat.
3. **No MCP play pass:** the MCP play server isn't wired into this session. A stub-DOM smoke with the real Q4/Q2/world.js code gave:
   - entry + split in the same frame → one `impactSound(M3, A8, 0.5)`, `r22HallNamings` 1;
   - the mark went 0% → 50% at 3 s → 100% at 6.2 s, then was removed at 6.6 s;
   - the border was `rgba(217,164,65,0.35)` (S-STONE), and the mark stood between #comms and #banter-line;
   - a later re-entry (outside the window) names the Hall again.
4. **Baselines:** the hub is down, so I used those in builds/: demo306, 316, 320, 324, 326, 329, 330, 345, 363 and 368. None were missing. No platform permission prompt appeared.

## Tests
- Pristine 448a64f: 4716 passed, 0 failed.
- Ported tree: **4723 passed, 0 failed ×2** (+7 = PIN-R22-0..3, G, B, BG). The leg pins fail by name on demo368 and the guard passes.
- `node --check` is clean on game3.js, _built_module3.mjs, test3.mjs and both pins copies.
- `build3.py --lite` rc=0, with the lite.html LOADER record regenerated.
- NF_SHIP_EE:4517 appears ×1 per file. The producer did not stamp.
