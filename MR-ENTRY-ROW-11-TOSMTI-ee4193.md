# MR-ENTRY — Row 11 To+Sm+Ti (EE 4193 producer)

Branch: ee4193-row11-tosmti (wbic16/nova-fox), base origin/exo 23e5cd639a5fb99d96f71cd4e91b79e37d80cb15 (NF_SHIP_EE:4190, Row 10 stamp).
Item: Row 11 — G-12 portraits — missing exactly To + Sm + Ti (census EE 3080, PACKET-1). Ta stands as shipped, guard-pinned only, never re-booked.

Mechanism:
- Sm: row11PortraitScentClass(key) = scentClassFor(key) for the monster whose intro portrait is shown (key = introKindKey(kind), the same key drawPortraitFor draws); hex only from SCENT_CLASSES, state-marked refused, no new table row. Drawn by row11RenderPortrait as the ba11-scent bar in #introcard wearing scentUiAccent(cls), card dataset.row11scent naming the class.
- To: row11PortraitTouchResolve(key) takes the subject's OWN material through materialForKind (guardian M1, bouncer M4, moss M6) with DERIVED ROW11_TOUCH A4/0.4 (the portrait is placed on its card at the showing); row11PortraitTouch plays it through sfx.impactSound once per showing, counted in sfx.stats.r11TouchRows.
- Ti: the portrait showings' own session record — row11PortraitRecord opens at the first showing, renews per showing; row11PortraitTimeFrame reads it against epochEE (opening EE, ageS, showings, phase across ROW11_TICK_MS=2100, DERIVED: startIntro's own card window — introUntil +2100, 2.1 s animation, 2100 ms setTimeout) — drawn as the ba11-time line in #introcard, recorded in row11PortraitTimeLast + portraitTime11 hook.
- Fire seam: row11PortraitFire(kind) in startIntro on the line after the shipped sfx.uiSound("preview") line, beside the drawPortraitFor(introKindKey(kind)) call. row11StepPortrait rides animate() beside row10StepPortal. drawPortraitFor, the preview line, the silhouette helpers, M4_ROWS[11]/M4B_ASSIGN[11] seam:null and the introUntil line all stand byte-identical, guard-pinned (PIN-R11-G).

Tests: pristine baseline 4560/0; ported 4568/0 ×2 (baseline + PIN-R11-0..4/G/B/BG); fail-on-baseline vs demo368: legs FAIL by name ×5, guard PASS; demo368 untouched; node --check clean ×4; build3.py --lite rc=0; stamps NF_SHIP_EE:4190 ×1 each, producer unstamped.

Consumer next: merge, unit (expect 4568/0), Jenkins once, stamp, archive, deploy.sh, Gumroad, wiki-sync, work measure, retire branch, Rule 18 re-score of Row 11 (expected FULLY PRESENT, headline 83/129 → 84/129).
