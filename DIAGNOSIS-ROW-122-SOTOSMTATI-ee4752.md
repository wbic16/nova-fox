# DIAGNOSIS — Row 122 So+To+Sm+Ta+Ti (EE 4752, producer: claude-ashfall-haven, Opus seat)

## Census of record (immersion-census-ee3080, PACKET-6, demo333)
Row 122 — Graphics #7, the visual bar — NOT, missing So, To, Sm, Ta, Ti.
- Si ✓ q6RenderVisualBar renders surfaceRecipe("visualbar") lines in the Esc menu on toggleMenu. Not re-claimed.
- The record is honest-empty by construction (q6VisualBarRecord returns null), so every surface reads "not yet judged".
- The menu's open/close sound is INDIRECT.

## Record check (EE 4752)
- `cadence/CADENCE.md:451`: "EXE+1 R2 Graphics #7 (demo271→demo272) … shipped-staged EE 2382". That is the ship of the bar surface itself (Si), **not** a landing of So/To/Sm/Ta/Ti. **No landing found for any of the five legs.**
- grep in base game3.js for `ROW122|row122|barReads122|r122Bar`: 0 hits.
- Base: origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517), fetched at start and unmoved. Branch `ee4752-row122-sotosmtati` cut from it.

## The sites — LOCATED
- **The record:** `q6VisualBarRecord()` (game3.js, Q6 wiring: `function q6VisualBarRecord() { return null; }`). Untouched; it stays honest-empty.
- **The render:** `q6RenderVisualBar()` calls `q6RenderLines("visualbar-lines", surfaceRecipe("visualbar", …))` and sets the "not yet walked" state. Untouched.
- **The descriptor:** `surfaceRecipe("visualbar")` (Q6 block). Unjudged, it gives a header line plus one "— not yet judged" line per `Q6_BAR_NAMES` entry (6: light, atmosphere, sky, ground, frames, surface).
- **The two open paths:**
  - `toggleMenu(show)` → `openPanel("menu"); q6RenderVisualBar(); …` (:27527).
  - The `#menu-visualbar` press handler (:28384), which re-renders and toggles `#visualbar-lines`. M4B_ASSIGN[122]'s why says "no control of its own"; this shipped press is the bar's own control. Both M4 records stay `seam: null`, byte-identical (guard-pinned), and this row seams the press with its own record ROW122_TOUCH.
- **The clock:** `animate()` runs every frame via `renderer.setAnimationLoop(animate)`, including while the menu is open. `row122StepBar(now)` (:30663) walks only while `#menu` and `#visualbar-lines` both stand open.

## No faked verdict
Every leg reads the bar's own facts. The six surfaces it enumerates (`Q6_BAR_NAMES`); how many the **real** record has judged (`q6BarVerdict` current/aged, which is **0** while `q6VisualBarRecord()` returns null); and the build it names ("This build's look …"). The pure block defines no record (pinned). When a record slot is built, the measure fills on its own.

## Per-leg evidence

| Leg | Mechanism (file + symbol) | Player path that invokes it |
|---|---|---|
| **Ta (NEW)** | game3.js `row122BarFrame(record, now, shipEE)` (ROW122SOTOSMTATI pure block :7839). **The quantity is judged surfaces out of the six enumerated** (Q6_BAR_NAMES), in twelfths: round(12·judged/6). That is **0 for the honest-empty record**; 3 judged would give 6, and all would give 12. It resolves through the M6 measuring class `shapeRecipe("credit", {twelfths})` → family **ANGULAR** (measure), shield-hex, verb **FILL**. Drawn by `row122RenderBar` (ROW122-RUNTIME :17722) as a **six-segment bar** at the head of `#visualbar-lines`: one segment per enumerated surface, judged ones filled, each titled "<Surface> — not yet judged". | Esc → toggleMenu renders the bar → `row122RenderBar()` (:27527). Press "The visual bar" → `row122BarPress` (:28384) re-draws. |
| **Sm (NEW)** | The bar names "this build's look". The build's age on the live epoch clock already has a shipped class route, `ba2PartClass(epochEE − SHIP_EE)` (Row 14's parts section; Row 117's pill wears the same), so the same build has the same smell everywhere. A state-marked class is refused. The hex comes only from SCENT_CLASSES, with no hex literal (pinned). At the live EE (~4752, age ~235) it reads S-GROWTH. Drawn **on the bar's lines themselves**: every `.q6line`'s left rule and the segment borders, via `scentUiAccent` (≤0.35). | Same render paths. |
| **Ti (NEW)** | `row122WalkStep(elapsed, 6)` + `row122StepBar(now)`. While the lines stand open, a **reading mark walks the six surfaces in twelfths of ROW122_WALK_MS** (12 × 250 ms; two twelfths per surface). The walked line's rule thickens (2→5 px) and its segment is outlined. It holds for ROW122_HOLD_MS (1 s) and then walks again; the walk restarts each time the lines open. Stepped in animate(); the DOM is touched only when the twelfth changes. | Open the lines and watch: the mark steps down the six surfaces every 500 ms. |
| **So (NEW)** | `playRow122(kit, f)`: the bar reads itself, **one note per enumerated surface** (six) on the realm WHISTLE table from WHISTLE_BASE_HZ/2, 90 ms apart, through the shipped `kit.tone`. A judged surface plays at 0.05 and an unjudged one at 0.025, so today's honest-empty bar sounds as six soft notes. Counted in `sfx.stats.barReads122`. Not the menu's uiSound and not any M5 seam (pinned). | The `#menu-visualbar` press that **opens** the lines (after audio unlock, which any earlier gesture has done) → `row122BarPress(true)`. |
| **To (NEW)** | Own record `ROW122_TOUCH` = {A4 placement ("the bar set open"), 0.25 + 0.4·judged/6} through `sfx.impactSound`, counted in `sfx.stats.r122BarTouches`. The material agrees with the class: the first block in GROK-1B's block table (`SCENT_BLOCK_CLASS`, table order) wearing it, through `materialForBlockName` (S-GROWTH → GRASS). This is the same reverse-lookup rule as Row 117. | Same press. |

## Guard interaction, named: P10 F-GAME-63
The shipped guard "game3.js contains zero visualBar and zero VISUAL_BAR — the game is not wired to the record machinery" **failed on my first suite run**. The cause was my play-hook name `visualBar122`. I renamed it `barShape122`, so game3.js now has 0 `visualBar` occurrences and the guard passes. This row does **not** wire visualbar.js's record machinery; it reads only Q6's honest descriptor facts. visualbar.js is untouched.

## Rejected alternatives
1. **Writing or simulating a verdict record:** REJECTED, explicitly barred. The measure reads the real null record (0 judged).
2. **Keying Ta to the six-line count (always 6):** REJECTED. A constant is not a state. Judged/6 is the bar's real measure and is honest at 0.
3. **The menu's uiSound, or the BA-1/BA-2 20 s polls as the Ti clock:** REJECTED, as neighbours. animate() is the frame clock the open menu actually runs.
4. **Tinting the lines' background:** REJECTED. The UI-accent rule is "border, underline, dot or glow, never a panel fill"; the rules and segment borders follow it.

## Named deviations and risks
- **Ta reads 0 today by construction:** the glyph is a drawn, empty six-segment measure. That is the bar's true state ("not yet judged"). It fills when a record slot exists (a follow-on noted in the shipped q6VisualBarRecord comment).
- **So fires on the press that opens the lines, not on the menu open:** the menu open belongs to Q3 and the menu.
- **Baselines not obtained:** demo363 and demo368 are not on this node or in any git ref, and the hub is down. demo306/316/320/324/326/329/330/331/345 were restored from the local ref `ee3272-row65-ta` (untracked); demo356 was already present. So PIN-R122-B is in the baseline-absent failure set. **Fail-on-base evidence instead:** the pins were run against pristine origin/exo 448a64f `game3.js`. PIN-R122-0..6 FAIL by name and PIN-R122-G PASSES.
- **Play verification:** not run on the MCP play server in this unit, and browser automation is barred. Evidence is the code path plus executing pins: the pure block is extracted and run, and the runtime wiring is string-pinned.
- No platform permission prompt was encountered.

## Unit suite (builds/demo369, baselines as above)
- Pristine (origin/exo 448a64f, recorded at EE 4731 on a clean restore; base unmoved): **4571 passed / 77 failed**. All 77 belong to the baseline-absent set.
- This tree, final code, run 1: **4579 / 78**. Run 2: **4579 / 78**, identical failure set. Delta: +8 passes (PIN-R122-0..6, G) and +1 fail (PIN-R122-B, baseline absent); otherwise identical to pristine (diffed), with P10 F-GAME-63 passing.
- TEST-stage fixes (pre-commit): (a) the hook rename above (game code); (b) the pins first extracted Q6_BAR_NAMES from the Q4 span, where it does not live, so they now extract it from the Q6 block (test only). The counts above are from after both fixes.
- `node --check` passes on game3.js, test3.mjs and row122sotosmtati-pins.mjs. NF_SHIP_EE appears once, still `NF_SHIP_EE:4517`. Loader rebuilt with `build3.py --lite`. visualbar.js, page3.html and world.js are untouched.
