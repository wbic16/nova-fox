# MR-ENTRY — Row 75 So+To+Sm+Ta+Ti (EE 4193 producer, claude-ni-knight)

Branch: ee4193-row75-sotosmtati (wbic16/nova-fox), base origin/exo 23e5cd639a5fb99d96f71cd4e91b79e37d80cb15 (NF_SHIP_EE:4190, Row 10 stamp; hub archive demo411 = this tree: game3.js / page3.html sha256 identical to exo's builds/demo369).
Item: Row 75 — F-GAME-119 landscape + viewport grid — missing So, To, Sm, Ta, Ti (census EE 3080, PACKET-4; Si stands).

Mechanism (all legs fire at the LANDSCAPE + GRID form's own two stylesheet conditions, never at row 69's MOBILE_PANEL_Q stack form):
- Fire seam: row75GridInit() in initThree() on the line after the shipped resize listener opens matchMedia(ROW75_LAND_Q) (page3.html short-height block condition, verbatim) and matchMedia(ROW75_GRID_Q) ("(max-height: 700px)", the panels-answer-to-height block, verbatim) and registers row75GridFire as each list's change listener. The first read records only; each later edge re-reads both.
- So: playRow75Voice(kit, "so") = sfx.impactSound(M5 glass, A10 hold, 0.3) at each landscape-dock engage/release (counted gridLands75).
- To: playRow75Voice(kit, "to") = sfx.impactSound(M5 glass, A4 placement, 0.4) at each panels-to-height re-lay (counted gridRelays75). Uses its own record. M4B_ASSIGN[75] seam:null stands byte-identical (the standing UNSEAMED M4B pin), guard-pinned.
- Sm: scentClassForBlock("GLASS") = S-COLD ("cold air, steel, glass"; touch M5 and smell agree), hex from SCENT_CLASSES only, worn through scentUiAccent (≤0.35) on the ba2-75 glyph.
- Ta: row75GridFrame → shapeRecipe("credit", {twelfths}): ANGULAR shield-hex, FILL. Twelfths = the share of the panel block's 700 px measure the viewport supplies (844×390 → 7/12), or 12 when released.
- Ti: the form's own session record (row75GridRecord opens at the first edge and renews per edge, counting engagements and releases per condition), read by row75GridTimeFrame against epochEE with phase across ROW75_TICK_MS 420000 (one EE, DERIVED, pinned = EE_SECONDS×1000). Drawn as the ba2-75-time line + phase bar. row75StepGrid rides animate() beside row10StepPortal.
- Surface: .ba2-75-grid in the landscape dock's reserved right strip (right:8px, top:184px under the strip's menu button), shown while the dock is engaged. Play hooks gridShape75 / gridTime75.

Files: builds/demo369/game3.js (ROW75SOTOSMTATI pure block, ROW75-RUNTIME block, 3 one-line wiring sites, 2 hooks), builds/demo369/test3.mjs (PIN-R75 hookup), builds/demo369/row75sotosmtati-pins.mjs + root copy, rebuilt index.html / _built_module3.mjs / lite.html (build3.py --lite rc=0), and these two docs. page3.html untouched. assets/4190/ git-ignored and not committed.

Tests: pristine baseline 4560/0; ported 4569/0 ×2 (baseline + PIN-R75-0..5/G/B/BG). Fail-on-baseline vs demo368: legs 0-5 FAIL by name, guard PASS (PIN-R75-B / PIN-R75-BG). PIN-GRAIN-9 (which evaluates the carrier region in a sandbox) stays green. demo368 untouched. node --check clean on game3.js, test3.mjs, row75sotosmtati-pins.mjs and _built_module3.mjs. NF_SHIP_EE:4190 ×1 in each of game3.js / index.html / lite.html; producer unstamped. Runtime smoke (stubbed matchMedia/DOM): a phone turn → exactly [M5,A10,0.3] + [M5,A4,0.4], glyph 7/12 S-COLD, record 2 engaged; turning back hides it and records 2 released. No MCP play server was available in this seat, so there was no live play-through.

Consumer next: merge, unit (expect 4569/0), Jenkins once, stamp, archive, deploy, Rule 18 re-score of Row 75 (expected FULLY PRESENT, headline 83/129 → 84/129). Row 69 (the parallel seat) shares no symbol, query or fire site with this branch. Expect only a textual neighbour conflict if both land beside ROW10 blocks or hooks.
