# MR-ENTRY — Row 123 To+Sm+Ta+Ti (EE 4751 producer)

Branch: ee4751-row123-tosmtati (wbic16/nova-fox), base origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517).
Item: Row 123 — Graphics #8, the video tuning surface — To, Sm, Ta, Ti (census EE 3080, PACKET-6).

Mechanism (builds/demo369/game3.js):
- **To fixed:** the seven dead `m4Touch(123, {})` texts are removed from the Q3 comments. Each slider input handler (vid-fov/fog/bright/stars/sky/galaxy/bob) calls `row123Tune(key, SETTINGS.key)` after its clamp, and `row123Tune` executes `m4Touch(123, {})`: the existing seamed record, A4 / blockname:GLASS / 0.4 → M5.
- ROW123TOSMTATI pure block (carrier region, after ROW75SOTOSMTATI-END):
  - `row123ScentClass` = S-COLD (GLASS).
  - `row123TuneFrame`: shapeRecipe("credit") ANGULAR shield-hex FILL, twelfths = the slider's position across its VIDEO_TUNING range, settling in twelve 100 ms stages of seen time, holding eight, done at 2000.
- ROW123-RUNTIME block (after ROW10-RUNTIME-END):
  - `row123Tune`; `row123StepTune(now, dt)` in animate() (beside row69StepForm) draws the tune123 mark in the active slider's .setrow (S-COLD via scentUiAccent), removed when done.
  - Hook: tune123.
- Unchanged (PIN-R123-G): each handler's uiSound preview, clamp and save; the VIDEO_TUNING ranges. page3.html is untouched.

Files:
- builds/demo369/{game3.js, test3.mjs, row123tosmtati-pins.mjs, _built_module3.mjs, index.html, lite.html}
- row123tosmtati-pins.mjs (root), this file, DIAGNOSIS-ROW-123-TOSMTATI-ee4751.md

Tests:
- Pristine 4716/0. Ported 4723/0 ×2.
- demo368: legs FAIL by name (including the dead-code detector), guard PASS.
- node --check clean. build3.py --lite rc=0. NF_SHIP_EE:4517 ×1 each, unstamped.
- The hub is down, so these are local baselines (all ten present). The consumer re-runs the full gate when the hub returns.

Consumer next: merge, unit (expect 4723/0), Jenkins, stamp, deploy, Rule 18 re-score of Row 123 (expected FULLY PRESENT if all four hold strict).
