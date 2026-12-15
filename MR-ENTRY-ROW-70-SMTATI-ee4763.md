# MR-ENTRY — Row 70 Sm+Ta+Ti (EE 4763 producer)

Branch: ee4763-row70-smtati (wbic16/nova-fox), base origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517).
Item: Row 70 — historic-variants registry regeneration — Sm, Ta, Ti (census EE 3080, PACKET-4). Keyed to the registry as emitted, not the choice (Row 67's).

Mechanism (builds/demo369/game3.js):
- ROW70SMTATI pure block (carrier region, after ROW75SOTOSMTATI-END) — `row70RegistryFrame(pins, SHIP_EE, seen)`:
  - Sm = ba2PartClass(SHIP_EE − newest pin), BA-2's shipped build-age route (S-STONE today);
  - Ta = shapeRecipe("ee-pill", {shipEE: newest, epoch: SHIP_EE}) ROUND pill-notched NOTCH, cut to the reach (SHIP_EE − oldest) / SHIP_EE in twelfths (8/12);
  - Ti = twelve 150 ms stages of seen time.
- ROW70-RUNTIME block (after ROW10-RUNTIME-END):
  - `row70StepRegistry(now, dt)` in animate() (beside row69StepForm) draws the variants70 mark under "Earlier Nova Foxes" while #variants stands, reading NF_VARIANT_HOST.pins.
  - Hook: registry70.
- Unchanged (PIN-R70-G): page3.html's PINS emission and options, #variant-go, variants-registry.json, regen-variants.py.

Files:
- builds/demo369/{game3.js, test3.mjs, row70smtati-pins.mjs, _built_module3.mjs, index.html, lite.html}
- row70smtati-pins.mjs (root), this file, DIAGNOSIS-ROW-70-SMTATI-ee4763.md

Tests:
- Pristine 4716/0. Ported 4723/0 ×2.
- demo368: legs FAIL by name, guard PASS.
- node --check clean. build3.py --lite rc=0. NF_SHIP_EE:4517 ×1 each, unstamped.
- The hub is down, so these are local baselines (all ten present). The consumer re-runs the full gate when the hub returns.

Consumer next: merge, unit (expect 4723/0), Jenkins, stamp, deploy, Rule 18 re-score of Row 70 (expected FULLY PRESENT if all three hold strict). Row 67's branch touches the same #variants surface; the two marks are separate elements.
