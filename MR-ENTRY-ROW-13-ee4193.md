# MR-ENTRY — Row 13 So+To+Sm+Ta+Ti (EE 4193 producer)

Branch: ee4193-row13-sotosmtati (wbic16/nova-fox), base origin/exo 23e5cd639a5fb99d96f71cd4e91b79e37d80cb15 (NF_SHIP_EE:4190, Row 10 stamp; live demo411).
Item: Row 13 — X-factor game surfaces — missing So + To + Sm + Ta + Ti (census EE 3080, PACKET-1; Si stands).

Mechanism (all on the surface's own events):
- So: row13XFactorVoice is a rising figure on scentPadHz("S-METAL"). Root+fifth on every granted login, octave added on the granting ("beat") login, twelfth added at x2. sfx.tone plays it from row13XFactorFire("grant") when row13StepXFactor (animate(), beside row10StepPortal) sees xCopyLineNow() turn present. Fires once per boot.
- To: ROW13_TOUCH (M4 metal / A4 placement / 0.4), the row's own table (the ROW7_TOUCH precedent). It sounds at the board's Word line presentation (row13DecorateBoard from renderBoard, once per board opening) and when a multiplied credit or multiplied prize lands (row13XFactorApply from ecoTick's accrue answer and the daily prize draw). M4_ROWS[13] / M4B_ASSIGN[13] stay null, not forced.
- Sm: scentSurfaceClass("credit") = S-METAL, the grant's subject being the credit multiplier (same class as the credit floaters). Hex from SCENT_CLASSES, no new row. The #topleft panel, the glyph fill and the Word line's left rule all wear it.
- Ta: row13XFactorShapeFrame → shapeRecipe("credit", {twelfths}) ANGULAR shield-hex FILL, six twelfths per multiple (x2 full, x1 half). Drawn as the ba2-13 glyph in #topleft and beside the Word line.
- Ti: the grant's own session record. row13XFactorRecord opens at the granted read-back's landing and renews per multiplier application. row13XFactorTimeFrame reads it against epochEE across ROW13_TICK_MS=12000 (DERIVED: the welcome beat's toast window) and draws it as the ba2-13-time line.
- Gateway answer flow byte-identical: X-SURFACES block and xfactor.js fnv-pinned (PIN-R13-G). Added call lines: ecoTick ×1, prize branch ×1, renderBoard ×1, animate ×1, play hooks xfactorShape13/Time13/Voice13/Touch13.

Tests: pristine baseline 4560/0 (build tree demo412 from the demo411 archive). Ported 4570/0 ×2 (+PIN-R13-0..6/G/B/BG). Fail-on-baseline vs demo368: legs FAIL by name ×7, guard PASS. demo368 untouched. node --check clean ×5. build3.py --lite rc=0. NF_SHIP_EE:4190 ×1 per file; producer unstamped.

Consumer next: merge, unit (expect 4570/0), Jenkins once, stamp, archive, deploy.sh, Gumroad, wiki-sync, work measure, retire branch, Rule 18 re-score of Row 13 in play with a granted session (expected FULLY PRESENT, headline 83/129 → 84/129).
