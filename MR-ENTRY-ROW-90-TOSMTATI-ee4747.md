# MR-ENTRY — Row 90 To+Sm+Ta+Ti (EE 4747 producer)

Branch: ee4747-row90-tosmtati (wbic16/nova-fox), base origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517).
Item: Row 90 — Nova Wiki player surface — To, Sm, Ta, Ti (census EE 3080, PACKET-5).

Mechanism (builds/demo369/game3.js):
- **M4_ROWS[90] seamed:** A4 / blockname:WOOD / 0.4, the M4-F5 panel idiom of rows 100/115/116/85/126.
- `case "wiki"` (F1): `m4Touch(90, {}); row90WikiOpen(performance.now());` inserted after the shipped m5Seam(90), before window.open.
- ROW90TOSMTATI pure block (carrier region, after ROW75SOTOSMTATI-END):
  - `row90WikiScentClass` = S-GROWTH (WOOD).
  - `row90WikiFrame`: shapeRecipe("block") ANGULAR cube, FILL one twelfth per open, risen in twelve 250 ms stages of seen time, held four, done at 4000.
- ROW90-RUNTIME block (after ROW10-RUNTIME-END):
  - `row90StepWiki(now, dt)` in animate() (beside row69StepForm) adds the frame's dt and draws the wiki90 mark beside #comms (S-GROWTH via scentUiAccent, the fill, the "Nova Wiki — opened n" line), removed when done.
  - Hook: wiki90.
- Unchanged (PIN-R90-G): F1 → window.open(WIKI_URL) with m5Seam(90); the #help line. page3.html, fkeys.js and world.js are untouched.

Files:
- builds/demo369/{game3.js, test3.mjs, row90tosmtati-pins.mjs, _built_module3.mjs, index.html, lite.html}
- row90tosmtati-pins.mjs (root), this file, DIAGNOSIS-ROW-90-TOSMTATI-ee4747.md

Tests:
- Pristine 4716/0. Ported 4723/0 ×2.
- demo368: legs FAIL by name, guard PASS.
- node --check clean. build3.py --lite rc=0. NF_SHIP_EE:4517 ×1 each, unstamped.
- The hub is down, so these are local baselines (all ten present). The consumer re-runs the full gate when the hub returns.

Consumer next: merge, unit (expect 4723/0), Jenkins, stamp, deploy, Rule 18 re-score of Row 90. Si stays census-thin (an external tab); the four new legs land on the game's own mark.
