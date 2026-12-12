# MR-ENTRY — Row 10 Sm+Ta+Ti (EE 4186 producer)

Branch: ee4186-row10-smtati (wbic16/nova-fox), base origin/exo 6d71acedcdba0a059dfe99548dae8b0e80145201 (NF_SHIP_EE:4184, Row 9 stamp).
Item: Row 10 — Portal codes from CYOA — missing exactly Sm + Ta + Ti (census EE 3080, PACKET-1).

Mechanism:
- Sm: row10PortalScentClass(block) = scentClassForBlock(block) for the ground block the code crossing lands on, read at the landing by row10GroundBlockName (the Row 119 read; WATER when wet); hex only from SCENT_CLASSES, state-marked refused, no new table row.
- Ta: row10PortalShapeFrame({block, code, kind}) resolves shapeRecipe("credit", {twelfths}) — ANGULAR shield-hex, verb FILL — twelfths keyed to the code's digit sum (314→8, 666→18 capped at 12 twelfths, sum uncapped on the frame, codes stay distinct), drawn by row10RenderPortal as the ba2-10 glyph in #topleft, recorded in row10PortalShapeLast + portalShape10 hook.
- Ti: the code crossings' own session record — row10PortalRecord opens at the first code crossing, renews per crossing; row10PortalTimeFrame reads it against epochEE (opening EE, ageS, crossings, phase across ROW10_TICK_MS=8000, DERIVED: doCross's arrival toast window) — drawn as the ba2-10-time line, recorded in row10PortalTimeLast + portalTime10 hook.
- Fire seam: row10PortalFire(target.code, target.kind) in doCross on the line after the shipped m4Touch(10/23/119) contact line, inside the state.lastPortal branch. row10StepPortal rides animate() beside row9StepFlight. M4_ROWS[10], state.lastPortal write, travelOpen OPEN ticks byte-identical, guard-pinned (PIN-R10-G).

Tests: pristine baseline 4552/0; ported 4560/0 ×2 (baseline + PIN-R10-0..4/G/B/BG); fail-on-baseline vs demo368: legs FAIL by name ×5, guard PASS; demo368 untouched; node --check clean ×4; build3.py --lite rc=0; stamps NF_SHIP_EE:4184 ×1 each, producer unstamped.

Consumer next: merge, unit (expect 4560/0), Jenkins once, stamp, archive, deploy.sh, Gumroad, wiki-sync, work measure, retire branch, Rule 18 re-score of Row 10 (expected FULLY PRESENT, headline 82/129 → 83/129).
