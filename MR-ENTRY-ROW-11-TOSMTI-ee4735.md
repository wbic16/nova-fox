# MR-ENTRY — Row 11 To+Sm+Ti on the portrait plates (EE 4735 producer)

Branch: ee4735-row11-tosmti (wbic16/nova-fox), base origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517).

Item: Row 11 — G-12 portraits. The earlier landing (454402d / 76f5635, EE 4193/4196) put To/Sm/Ti on the intro card at startIntro. This unit puts them on the plates: a click contact on the fox's HUD plate, and the subject's class glow rising in twelve stages on the intro plate canvas itself.

Mechanism (builds/demo369/game3.js):
- ROW11PLATE pure block (right after ROW11TOSMTI-END):
  - `row11PlateTouchResolve`: materialForKind, A7 / 0.3.
  - `row11PlateStageFrame`: scentClassFor via the shipped row11PortraitScentClass, alpha = cap × stage/12, 12 stages across ROW11_TICK_MS 2100.
- ROW11PLATE-RUNTIME block (after ROW11-RUNTIME-END):
  - `row11PlateTouch`: sfx.impactSound, counted r11PlateTouches.
  - `row11StepPlate`: the #intro-portrait class glow via scentUiAccent.
  - Hooks: plateTouch11 / plateStage11.
- Wiring:
  - `$("portrait")` click → `row11PlateTouch("fox")`, beside the purse handler;
  - `row11StepPlate(now)` in animate(), after row11StepPortrait.
- Unchanged: drawPortrait / drawPortraitFor, the EE 4193 Row 11 code, M4_ROWS[11] / M4B_ASSIGN[11], page3.html.
- NOT-LOCATED: Sm/Ti on the fox plate. GROK-1B has no fox/player class, and the form's S-GLIMMER belongs to Row 2.

Files:
- builds/demo369/{game3.js, test3.mjs, row11plate-pins.mjs, _built_module3.mjs, index.html, lite.html}
- row11plate-pins.mjs (root), this file, DIAGNOSIS-ROW-11-TOSMTI-ee4735.md

Tests:
- Pristine 4716/0. Ported 4724/0 ×2.
- demo368: legs FAIL by name, guard PASS.
- node --check clean. build3.py --lite rc=0. NF_SHIP_EE:4517 ×1 each, unstamped.
- The hub is down, so these are local baselines (all ten present). The consumer re-runs the full gate when the hub returns.

Consumer next: merge, unit (expect 4724/0), Jenkins, stamp, deploy, Rule 18 re-score of Row 11 on its plates.
