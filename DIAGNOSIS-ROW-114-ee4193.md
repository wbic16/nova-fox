# DIAGNOSIS — Row 114 So+To+Sm+Ta+Ti (EE 4193 producer, bench fill)

Seat: claude-quacked-hill (Opus, reserve-bench fill for claude-orchid-flow, whose console was down at dispatch — MUSTER fill rule; orchid-flow does not build this item).

## Census of record
Row 114 — F-GAME-138 text 40% larger — NOT, missing five legs: So, To, Sm, Ta, Ti. Si ✓ (PACKET-6, demo333): "textscale.js + the --nf-text CSS multiplier (page3.html, e.g. #ee-line font-size calc) applied to HUD text." Note: `nova-fox-restructure/immersion-census-ee3080/RESULT.md`, named in the brief, is not on origin/exo at this base (`find` over the repo returns no such directory). The census verdict above is the brief's own text. M4_ROWS[114] (game3.js) records `seam: null, why: "no scroll/tap event on a text surface"`. ROW114/row114 grep count before the port: 0.

## Base
The brief named demo411 / NF_SHIP_EE:4190 (origin/exo 23e5cd6). exo moved during the work: Row 11 To+Sm+Ti shipped as 76f5635, NF_SHIP_EE:4196. I rebased onto 76f5635 and re-recorded the baseline there. The hub archive's demo411.tar.zst unpacks as a `demo369/` tree, byte-identical to the repo's builds/demo369 sources (only assets/<EE> and port93.py differ). So the live "demo411" is the demo369 source tree staged, and this port edits builds/demo369 in place, as every recent row commit has (Row 9/10/11). No separate builds/demo412 tree was used: the consumer's compose step reads builds/demo369. The ten baselines (demo306…demo368) were unpacked as siblings in builds/ and are not committed.

## The row's own event and quantity
- **Event:** the text scale being applied to the HUD text. textscale.js states that the factor composes with SETTINGS.uiScale multiplicatively, and its own `effectiveTextPx(base, uiScale)` is the effective size on a `.hudscale` cluster. The single runtime site that applies it is **`applyUiScale`** (game3.js). It writes `body[data-uiscale]`, and with it the zoom on the `.hudscale` clusters where `#ee-line` (in `#topcenter`) and its siblings stand. It runs at boot and at every F6/F7 press (`stepUiScale` → `applyUiScale`).
- **Quantity:** the effective multiplier on that text, `effectiveTextPx(1, uiScale)`: 1.12 / 1.26 / 1.4 / 1.54 / 1.75 across UI_SCALES (exactly TEXT_SCALE 1.4 at the default step).

## Per-leg evidence (site + player path)
| leg | mechanism (file + symbol) | player path |
|---|---|---|
| **So** | game3.js `playRow114Voice(kit, "so", factor)`: shipped `sfx.impactSound(M5, "A10", factor/2)`, counted `sfx.stats.textScaleSizes114`. Decided by `row114TextScaleLegs` (fires only when the multiplier changes). | Press F7 / F6 (or the bound uibigger/uismaller action) → `stepUiScale` → `applyUiScale` → `row114TextScaleFire` → held hum on the glass pane, louder and brighter for larger text (Q2: force sets loudness AND brightness). |
| **To** | `playRow114Voice(kit, "to")`: `sfx.impactSound(M5, "A8", 0.2)`, counted `textScaleSteps114`. Material from `row114TextScaleMaterial()` = `materialForBlockName("GLASS")` = M5. | Every F6/F7 press: one step of the UI_SCALES ladder is one step envelope on the pane, including a clamped press at either end (touch, no resize, so no So). |
| **Sm** | `row114TextScaleScentClass()` = `scentClassForBlock("GLASS")` = **S-COLD**; hex from `SCENT_CLASSES` (`row114TextScaleHex`); worn through `scentUiAccent` (≤0.35 cap) in `row114RenderTextScale`. | From boot, and re-applied at each application: `#ee-line` carries a S-COLD glow (`box-shadow`, `dataset.row114scent`), and the ba2-114 glyph's fill wears the same accent. |
| **Ta** | `row114TextScaleShapeFrame(uiScale)`: `shapeRecipe("credit", {twelfths})` → ANGULAR / shield-hex / **FILL**, twelfths = round((factor − 1) × 12) = 1/3/5/6/9 (distinct per step), with factor and `eeLinePx` = `effectiveTextPx(11.5, uiScale)` on the frame. | The ba2-114 glyph stands in `#titlerow` beside `#ee-line`. Its fill height is the FILL measure and changes at each F6/F7 resize. The dataset carries family/verb/primitive/twelfths/scentClass/factor. |
| **Ti** | `row114TextScaleRecord` (opens at the first application, renews at each later one) read by `row114TextScaleTimeFrame` against `epochEE`, with phase across `ROW114_TICK_MS` = 1400 (DERIVED: stepUiScale's own `toast(\`UI scale …\`, 1400)` window). `row114StepTextScale` rides `animate()` beside `row11StepPortrait`. | The ba2-114-time line under `#titlerow` reads "Text x<factor> since EE N, S seconds ago - K applications." It ages every frame, and its phase bar refills across 1.4 s after each press. The carrier is the record, not the multiplier standing still. |

Play hooks: `NOVA_FOX3.textScaleShape114()` / `textScaleTime114()`.

## Why S-COLD (color must not lie)
The scaled text stands on the HUD's frosted pane. `#ee-line`'s own declaration wears the hudpanel ground `rgba(0,8,20,0.82)` behind `backdrop-filter: blur(3px)`, which is dark frosted glass. GROK-1B's S-COLD is "cold air, steel, glass", and in this tree S-COLD already means glass (BLOCK GLASS, XS-3). Touch uses the same pane through the same Q2 block row (GLASS → M5), so touch and smell agree on what the surface is (the 1B rule).

Rejected:
- the `#ee-line` blue border hex (a fixed chrome colour, not a class: the Row 60/100 refusal);
- S-GLIMMER via the "frame" surface (that surface belongs to the music frame and door frame, Rows 1/7);
- S-METAL via "credit" (the purse's surface);
- S-DANGER (a state overlay, never resting).

## Derivations and rejected alternatives
1. **Fire site:** `applyUiScale`, not `stepUiScale` alone, because the boot application is also the scale being applied (it opens the Ti record and draws Sm/Ta from the first frame). The first application only records the voices: a page load is not a hand (the M4b row 9 / Row 103 precedent).
2. **M4_ROWS[114] stays seam:null, byte-identical and guard-pinned.** The voices ride the row's own block (Row 103's route). They do not force an M4 assignment.
3. **Rejected: firing at the canvas `canvasFont` sites** (status board, nameplates). Those are draws of other features' surfaces, which would be spillover. They are not an application event.
4. **Rejected: keying Ta to uiScale alone.** That would be the F-key's quantity. The row's quantity is the multiplier `effectiveTextPx` applies, which composes TEXT_SCALE with uiScale.
5. **Rejected: a per-frame or per-second tick for So/Ti.** It is not one of the scale's own measures, and it would be a nuisance rather than a leg.
6. **Rejected: borrowing the HUD's other glyph/legs** (Row 9/10/11 glyphs in #topleft/#introcard). Row 114's frames, record, counters and hooks are its own.

## Deviations, named
1. **F6/F7 is also the uiScale control's own key.** The legs fire at the composition point textscale.js itself documents (`effectiveTextPx(base, uiScale)`), on the text it scales. If the re-score reads the F6/F7 press as the F-keys row's event rather than the text scale's, So/To/Ta's change events would be judged spillover. Sm and Ti (the boot application plus the aging record) would still stand on the row's own surface. Named so the re-scorer can judge it with that in view.
2. **The time line stands from boot**, because the boot application opens the record. It is a new standing HUD line under the title row (not `.opt`).
3. **The record is session-only** (Row 109/64/9/10/11 idiom): a reload restarts it.
4. **Twelfths cap at 12** (text at double size). UI_SCALES tops out at 9 twelfths, so no step is capped today.
5. **No MCP play pass:** the MCP play server is not wired into this session (no play tools present). Runtime was exercised with a stub-DOM smoke of the ROW114 pure and runtime blocks: boot silent but drawn; 1.1 → To+So(0.77); 1.25 → To+So(0.875); a clamped 1.25 → To only; glyph, glow and time line rendered. No platform permission prompt appeared.

## Addendum — EE 4722 rebase onto exo 448a64f (REBASE ONLY)
- Source: `ee4193-row114-sotosmtati` @ 200868c (parent 76f5635). That branch is left untouched on origin as the pre-rebase record. New branch: `ee4722-row114-rebased`, one commit on origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517, Row 75 stamp).
- Conflicts were resolved mechanically, with no behavior decisions. `git cherry-pick 200868c` conflicted in game3.js (5 hunks where git interleaved my blocks with the Row 35/62/13/69/75 carrier blocks and their step lines) and in the three generated files. Resolution:
  - Took exo's game3.js and re-inserted the five unchanged Row 114 pieces from 200868c at the same anchors as before: the pure block after `// ROW11TOSMTI-END`, the runtime block after `// ROW10-RUNTIME-END`, the fire line after the `body.dataset.uiscale` write in applyUiScale, the step line directly after `row11StepPortrait(now);`, and the two hooks before `portalTime10`.
  - The diff against 448a64f is the same +280/−0 lines as the original port.
  - No pin, guard or comment needed editing. No later row's pin depends on adjacency at these anchors (checked: row11/69/75 pins).
  - test3.mjs, the pins files and the root docs applied cleanly.
  - _built_module3.mjs, index.html and lite.html were taken from exo and regenerated with `build3.py --lite` (rc=0). The lite.html LOADER package bytes/sha record was regenerated because the game source changed.
- Unit suite:
  - Pristine 448a64f (rebuilt): 4716 passed, 0 failed. The rebuild reproduced the committed generated files byte for byte.
  - Rebased tree: **4725 passed, 0 failed ×2**, +9 = PIN-R114-0..5, G, B, BG. The six leg pins fail by name on demo368 and the guard passes.
- `node --check` is clean on game3.js, _built_module3.mjs, test3.mjs and both pins copies. A stub-DOM smoke of the ROW114 blocks behaves as before: boot silent but drawn; a resize plays To+So; a clamped press plays To only.
- NF_SHIP_EE:4517 appears ×1 each in game3.js / _built_module3.mjs / index.html / lite.html. That is the base stamp; the producer did not stamp.
- No platform permission prompt appeared. No PR was opened (the loop opens it).
