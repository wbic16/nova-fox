# MR-ENTRY — Row 53 To+Ta, Sm NOT-LOCATED (EE 4740 producer)

Branch: ee4740-row53-tosmta (wbic16/nova-fox), base origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517).
Item: Row 53 — Presence fix (other foxes present) — To, Sm, Ta (census EE 3080, PACKET-3).

Mechanism (builds/demo369/game3.js):
- ROW53TOTA pure block (carrier region, after ROW75SOTOSMTATI-END):
  - `row53LandTouchResolve`: materialForKind("fox"), A5 landing, 0.4.
  - `row53PresenceShapeFrame`: shapeRecipe("figure", {id: name}) FIGURE, FILL one twelfth per state heard since landing.
- ROW53-RUNTIME block (after ROW10-RUNTIME-END):
  - `row53Presence` (first call per mesh = the landing) → `row53LandTouch`: sfx.impactSound, counted r53Landings, one per frame.
  - The row53 figure sprite on the remote mesh; `row53DrawFigure` redraws it on twelfth changes.
  - Hooks: presence53 / landTouch53.
- Wiring: `row53Presence(e, mesh, now)` in mpSyncMeshes, on the line after the mesh is stood.
- Sm: NOT-LOCATED. GROK-1B has no fox class (scentClassFor("fox") = null), the same finding as Row 11. Nothing is lent (pinned).
- Unchanged (PIN-R53-G): M4_ROWS[53], the M5b join preview, buildRemoteFoxMesh, mpSampleAt / glint (Ti).

Files:
- builds/demo369/{game3.js, test3.mjs, row53tota-pins.mjs, _built_module3.mjs, index.html, lite.html}
- row53tota-pins.mjs (root), this file, DIAGNOSIS-ROW-53-TOSMTA-ee4740.md

Tests:
- Pristine 4716/0. Ported 4723/0 ×2.
- demo368: legs FAIL by name, guard PASS.
- node --check clean. build3.py --lite rc=0. NF_SHIP_EE:4517 ×1 each, unstamped.
- The hub is down, so these are local baselines (all ten present). The consumer re-runs the full gate when the hub returns.

Consumer next: merge, unit (expect 4723/0), Jenkins, stamp, deploy, then a Rule 18 re-score of Row 53 (needs a second client for played verification). Row 53 stays NOT while Sm is unlocated. A fox class for GROK-1B is a decision for Will; it would serve Rows 11 and 53 together.
