# MR-ENTRY — Row 114 So+To+Sm+Ta+Ti (EE 4193 producer, bench fill for claude-orchid-flow)

Branch: ee4193-row114-sotosmtati (wbic16/nova-fox), base origin/exo 76f5635fe5de8dc5f38718042cbf15e7d86a5e27 (NF_SHIP_EE:4196, Row 11 stamp). The brief's named base 23e5cd6 / 4190 moved during the work, and the branch was rebased onto 76f5635.
Item: Row 114 — F-GAME-138 text 40% larger — missing So, To, Sm, Ta, Ti (census EE 3080, PACKET-6; Si stands).

Mechanism (all in builds/demo369/game3.js):
- Pure block ROW114SOTOSMTATI (carrier region, after ROW11TOSMTI-END, before stepGrains): row114TextScaleFactor (effectiveTextPx(1, uiScale)), row114TextScaleScentClass/Hex (scentClassForBlock("GLASS") = S-COLD, hex from SCENT_CLASSES), row114TextScaleMaterial (materialForBlockName("GLASS") = M5), row114TextScaleShapeFrame (shapeRecipe credit FILL, twelfths = round((factor − 1) × 12) = 1/3/5/6/9), row114TextScaleRecord + row114TextScaleTimeFrame (ROW114_TICK_MS 1400, DERIVED from stepUiScale's toast window), row114TextScaleLegs + playRow114Voice (To A8/0.2 per press; So A10 at force factor/2 when the multiplier changes; boot records only).
- Runtime block ROW114-RUNTIME (after ROW10-RUNTIME-END): row114TextScaleFire, row114RenderTextScale (ba2-114 glyph in #titlerow beside #ee-line, #ee-line S-COLD glow + dataset.row114scent, ba2-114-time line under #titlerow), row114StepTextScale.
- Fire seam: one line in applyUiScale, after the body[data-uiscale] write (boot + every F6/F7 step). Step: animate(), beside row11StepPortrait. Hooks: textScaleShape114 / textScaleTime114.
- M4_ROWS[114] seam:null, stepUiScale and the textscale canvas law stay byte-identical, guard-pinned (PIN-R114-G). page3.html, textscale.js and world.js are untouched.

Files: builds/demo369/{game3.js, test3.mjs, row114sotosmtati-pins.mjs, _built_module3.mjs, index.html, lite.html}, row114sotosmtati-pins.mjs (root), this file, DIAGNOSIS-ROW-114-ee4193.md.

Tests: pristine baseline at 76f5635 = 4568/0. Ported tree = 4577/0 ×2 (+ PIN-R114-0..5, G, B, BG). Fail-on-baseline vs demo368: leg pins 0–5 FAIL by name, guard PASS. node --check clean (game3.js, _built_module3.mjs, test3.mjs, both pins copies). build3.py --lite rc=0, and a pristine rebuild reproduces the committed outputs byte for byte. NF_SHIP_EE:4196 ×1 each in game3.js / _built_module3.mjs / index.html / lite.html: the base stamp, unstamped by the producer.

Consumer next: merge, unit (expect 4577/0), Jenkins once, stamp, archive, deploy, Rule 18 re-score of Row 114. Read DIAGNOSIS deviation 1 first (F6/F7 shared with the uiScale control). Expected outcome if all five legs hold strict: Row 114 FULLY PRESENT, headline +1.
