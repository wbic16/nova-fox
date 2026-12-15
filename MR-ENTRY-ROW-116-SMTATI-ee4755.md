# MR-ENTRY — Row 116 Sm+Ta+Ti (EE 4755 producer)

Branch: ee4755-row116-smtati (wbic16/nova-fox), base origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517).
Item: Row 116 — F-GAME-140, the menu row is not busy — Sm, Ta, Ti (census EE 3080, PACKET-6). Every leg fires at toggleMenu's open act.

Mechanism (builds/demo369/game3.js):
- ROW116SMTATI pure block (carrier region, after ROW75SOTOSMTATI-END):
  - `row116ScentClass` = S-GROWTH, from M4_ROWS[116]'s blockname:WOOD.
  - `row116MenuFrame`: shapeRecipe("block") ANGULAR cube FILL, twelfths = the row's doors standing of eleven, rising in twelve 150 ms stages of seen time.
- ROW116-RUNTIME block (after ROW10-RUNTIME-END):
  - `row116MenuOpen` (in toggleMenu's open branch, after openPanel("menu")) counts MENU_PRIMARY + MENU_MORE rendered.
  - `row116StepMenu(now, dt)` in animate() (beside row69StepForm) draws the menu116 mark under the menu heading while #menu is open, removed at close.
  - Hook: menu116.
- Unchanged (PIN-R116-G): toggleMenu's uiSound and m4Touch(116); menufold.js tables. Row 100's fold glyph is untouched.

Files:
- builds/demo369/{game3.js, test3.mjs, row116smtati-pins.mjs, _built_module3.mjs, index.html, lite.html}
- row116smtati-pins.mjs (root), this file, DIAGNOSIS-ROW-116-SMTATI-ee4755.md

Tests:
- Pristine 4716/0. Ported 4723/0 ×2.
- demo368: legs FAIL by name, guard PASS.
- node --check clean. build3.py --lite rc=0. NF_SHIP_EE:4517 ×1 each, unstamped.
- The hub is down, so these are local baselines (all ten present). The consumer re-runs the full gate when the hub returns.

Consumer next: merge, unit (expect 4723/0), Jenkins, stamp, deploy, Rule 18 re-score of Row 116 (expected FULLY PRESENT if all three hold strict).
