# DIAGNOSIS — Row 68 So+To+Sm+Ta (EE 4744, producer: claude-ashfall-haven, Opus seat)

## Census of record (immersion-census-ee3080, PACKET-4, demo333)
Row 68 — Telemetry client emitter — NOT, missing So, To, Sm, Ta.
- Si ✓ the Esc menu's "Where you have been" report: q6RenderReport → surfaceRecipe("report"), fed by window.NF_TELEM.state() and snapshotIndex through q6ReportCounters.
- Ti ✓ (thin) the durS line, re-read at every open.
- So ✗ #menu-report is not in Q3's press list.
- To ✗ M4_ROWS[68] and M4B_ASSIGN[68] are both seam:null.
- Sm/Ta ✗ none.

## Record check (EE 4744)
- `cadence/CADENCE.md` shipped-live table: the only telemetry entry is the original emitter ship (F-GAME-115..118, demo153→156, staged EE 1665), which predates the immersion programme and carries no So/To/Sm/Ta. **No landing found for any of the four legs.**
- grep in base game3.js for `ROW68|row68|reportReads|r68Report`: 0 hits before this port.
- Base: origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517), fetched at start and unmoved. Branch `ee4744-row68-sotosmta` cut from it.

## The act and the report's facts
- **The act** is the `#menu-report` press that **opens** the report (game3.js :28353). The shipped handler re-renders and toggles `#report-lines`. The new legs fire only when that press leaves the report open, not when it closes it, and not on the menu's own open (that sound belongs to the menu).
- **The facts** are those `q6ReportCounters()` gives the report: realms walked (identity's visited sets plus the current realm), crossings ("cross" snapshots), deaths, and durS (from NF_TELEM). A disabled emitter keeps no wander, so the frame is null and nothing sounds or draws. That matches the report's own "not being written down" line.
- **M4 records:** M4_ROWS[68] and M4B_ASSIGN[68] stay byte-identical (guard-pinned). M4B refused the per-packet emitter as a seam, and this row does not use packets at all. It seams the report's own press with the row's own record ROW68_TOUCH (the Row 7/24/37/63 precedent).

## Per-leg evidence (all four on the report-opening act and its facts)

| Leg | Mechanism (file + symbol) | Player path that invokes it |
|---|---|---|
| **Ta (NEW)** | game3.js `row68ReportFrame(counters)` (ROW68SOTOSMTA pure block, :7839). The wander's measure is realms walked (counted against the REALMS table; unknown ids and zero counts ignored) in twelfths of REALMS.length (14): 0 before any realm, at least 1 once one stands, 12 for all. It resolves through the M6 measuring class `shapeRecipe("credit", {twelfths})` → family **ANGULAR** (GROK-1C: measure), primitive shield-hex, verb **FILL** (the Row 7/82 route). Drawn by `row68RenderReport()` (ROW68-RUNTIME, :18284) as a hex glyph at the head of `#report-lines`, with fill height = fill and a title of "N of 14 realms walked". | Esc → menu opens → q6RenderReport, then `row68RenderReport()` (:27495). Press "Where you have been" → `row68ReportPress(opened)` (:28353) re-draws. |
| **Sm (NEW)** | The report records crossings between realms, and each crossing is a rift crossing. GROK-1B's codified surface row says the rift is small bright magic, so a wander with any crossing wears `scentSurfaceClass("rift")` = **S-GLIMMER** (a state-marked class is refused). A wander that never crossed wears **no** class: the panel shows no accent, because colour must not lie. The hex comes only from SCENT_CLASSES, with no hex literal in the block (pinned). Drawn as `#report-lines`' left rule and the glyph's fill via `scentUiAccent` (≤0.35 cap). | Same as Ta. |
| **To (NEW)** | `playRow68Touch(kit, f)` with own record `ROW68_TOUCH` = {A4 placement ("the report set open"), force 0.2 + 0.4·fill}. The material agrees with the smell: a crossed wander uses `materialForBlockName("CRYSTAL")` = M8 glimmer (the stuff S-GLIMMER names), and an uncrossed one uses `materialForBlockName("")` = M6 ground (M4B's "ground" rule). Through `sfx.impactSound`, counted in `sfx.stats.r68ReportTouches`. | The press that opens the report → `row68ReportPress(true)`. |
| **So (NEW)** | `playRow68Voice(kit, f)`: the report reads itself back, with one note per realm walked (1–5), rising on the realm WHISTLE table from WHISTLE_BASE_HZ/2 (392 Hz), struck through the shipped `kit.tone` at 110 ms steps. Counted in `sfx.stats.reportReads68`. Not the menu's open sound, not Q3's uiSound (pinned). | Same press. |

## Design choices and rejected alternatives
1. **Firing on every q6RenderReport (including the menu open):** REJECTED for the sounds. The menu open has its own sound (a neighbour's), so the report's sounds fire only on its own opening press. The drawing does follow every render, so the glyph and rule survive a menu reopen, because q6RenderLines clears the panel.
2. **Sm from the realm walked most:** REJECTED. GROK-1B has no realm→class row, so any mapping would be invented. The rift surface row is codified and true to what the report records (crossings).
3. **Sm when nothing crossed:** NOT ASSIGNED, deliberately. No honest class exists for a single-realm wander, so the panel stays unaccented. That partial-null is named for the re-score.
4. **Ta on durS (the wander's seconds):** REJECTED. durS is the row's census-credited Ti line and has no named scale. Realms walked over REALMS.length is the report's own measure, with a named whole.
5. **Editing surfaceRecipe("report") or q6RenderReport:** NOT DONE. Both are byte-identical (guard-pinned), and the new legs ride beside them.

## Named deviations and risks
- **Sm is conditional:** it is present only when the wander has crossed at least once. A first-session player who never crossed sees the glyph (Ta) but no colour.
- **So with 0 realms walked:** it plays a single note (the report read, nothing walked). A disabled emitter plays nothing.
- **The emitter itself (packets) carries no leg:** the legs live on the emitter's one player surface, the report, and M4B's per-packet refusal stands.
- **Baselines not obtained:** demo363 and demo368 are not on this node or in any git ref, and the hub is down. demo306/316/320/324/326/329/330/331/345 were restored from the local ref `ee3272-row65-ta` (untracked); demo356 was already present. So PIN-R68-B is in the baseline-absent failure set. **Fail-on-base evidence instead:** the pins were run against pristine origin/exo 448a64f `game3.js` with the same world.js. PIN-R68-0..5 FAIL by name and PIN-R68-G PASSES.
- **Play verification:** not run on the MCP play server in this unit, and browser automation is barred. Evidence is the code path plus executing pins: the pure block is extracted and run, and the runtime wiring is string-pinned.
- No platform permission prompt was encountered.

## Unit suite (builds/demo369, baselines as above)
- Pristine (origin/exo 448a64f, recorded at EE 4731 on a clean restore; base unmoved): **4571 passed / 77 failed**. All 77 belong to the baseline-absent set.
- This tree, run 1: **4578 / 78**. Run 2: **4578 / 78**, identical failure set. Delta: +7 passes (PIN-R68-0..5, G) and +1 fail (PIN-R68-B, baseline absent); otherwise identical to pristine (diffed).
- `node --check` passes on game3.js, test3.mjs and row68sotosmta-pins.mjs. NF_SHIP_EE appears once, still `NF_SHIP_EE:4517`. Loader rebuilt with `build3.py --lite`. telemetry.js, world.js and page3.html are untouched.
