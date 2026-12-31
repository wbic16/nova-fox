# MR-ENTRY — Row 121 So+Ta+Ti (EE 4759 producer)

Branch: ee4759-row121-sotati (wbic16/nova-fox), base origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517).
Item: Row 121 — Graphics #6, portal frames (the Workshop viewport-pane identity) — So, Ta, Ti (census EE 3080, PACKET-6).

Mechanism (builds/demo369/game3.js):
- ROW121SOTATI pure block (carrier region, after ROW75SOTOSMTATI-END):
  - `ROW121_SOUND_BLOCK` CRYSTAL: the S-GLIMMER block, M8.
  - `ROW121_HOLD` A10/0.3.
  - `row121PaneFrame`: shapeRecipe("block") ANGULAR cube FILL, twelfths = the panes standing, rising in twelve 150 ms stages of seen time.
- ROW121-RUNTIME block (after ROW10-RUNTIME-END):
  - `row121PaneUse(vm)` (in useViewport, after m4bTouch(121)): sfx.impactSound(M8, A10, 0.3), counted r121PaneLooks; counts viewportMeshes and the taken pane.
  - `row121StepPane(now, dt)` in animate() (beside row69StepForm) draws the pane121 mark ("Pane k of n", S-GLIMMER via scentUiAccent) while the look stands, hidden at its end.
  - Hook: pane121.
- Unchanged (PIN-R121-G): m4bTouch(121) right after the vm check, viewportFrameColor's S-GLIMMER tint, stepViewportPanes. No gate is added to the panes.

Files:
- builds/demo369/{game3.js, test3.mjs, row121sotati-pins.mjs, _built_module3.mjs, index.html, lite.html}
- row121sotati-pins.mjs (root), this file, DIAGNOSIS-ROW-121-SOTATI-ee4759.md

Tests:
- Pristine 4716/0. Ported 4723/0 ×2.
- demo368: legs FAIL by name, guard PASS.
- node --check clean. build3.py --lite rc=0. NF_SHIP_EE:4517 ×1 each, unstamped.
- The hub is down, so these are local baselines (all ten present). The consumer re-runs the full gate when the hub returns.

Consumer next: merge, unit (expect 4723/0), Jenkins, stamp, deploy, Rule 18 re-score of Row 121 (expected FULLY PRESENT if all three hold strict).
