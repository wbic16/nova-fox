# MR-ENTRY — Row 106 Sm+Ta (EE 4108, producer)

Branch `ee4108-row106-smta` — one commit, producer stage only (not merged, not shipped).

Row 106 — F-GAME-131 phone screen busyness fix — was NOT, missing exactly Sm and Ta (census PACKET-5):

- **Sm (was none):** the row's own stuff is named by its own touch — M4B_ASSIGN[106] names its material "ground", the shipped ground default (M6 earth, A4, 0.45). Now the press resolves the ground block standing under the fox at the press (the Row 88 ground read, WATER when wet) through GROK-1B's block table — `row106TouchScentClass(block)` = `scentClassForBlock(block)`, hex from SCENT_CLASSES, state-marked refused, no hand hex, no new table row — fired at the touch row's own presses beside its shipped m4bTouch(106). Never the recall slot's metal glow: the census names that row 109's leg.
- **Ta (was none):** `row106TouchShapeFrame` resolves the press's shape through the M6 resolver — `shapeRecipe("credit")` → the measure frame's own family (ANGULAR), primitive (shield-hex) and proportions, verb FILL, twelfths keyed to the feature's own quantity: this session's touch-row presses (one twelfth per press, capped at twelve; the count rides the frame uncapped). `row106RenderTouch` draws a glyph over the canvas at bottom:54% wearing the frame's class hex as its fill, its fill height the frame's FILL measure, fading over the press window under `row106StepTouch` beside row100StepFold; frame recorded in `row106TouchLast`, on the glyph's dataset, and exposed by the `touch106` hook. Fire sites: inside tBtn (dock buttons in M4B_TOUCH_ROW), the run stone's touchstart, and the recall stone's click — each on the line after its shipped m4bTouch(106).

Rejected, named in DIAGNOSIS: the recall slot's S-METAL glow (row 109's leg), a fixed earth block picked by hand (a choice, not a read), a surface-table class (no touch-row entry; a new row is not a derivation), a kind class (the press strikes at no kind), the ward recipe as the Ta identity (the ward is the Ti carrier), the ward timeout or boss numbers as the Ta measure (borrowed quantities), and TURN/SHRINK/NOTCH/SPLIT.

Pins: PIN-R106-0..4/G/B/BG (+8). Fail-on-baseline vs demo368: PIN-R106-0..4 FAIL by name, PIN-R106-G PASS. `node --check` clean; `build3.py --lite` rc=0; producer tree unstamped (NF_SHIP_EE:4107 ×1). Test counts and hashes: see the producer RESULT.

Baseline as-run at the EE 4107 base: **4448 passed, 0 failed** (pristine, pre-edit). Ported tree counts: see RESULT (4456 expected = 4448 + 8 pins).

Consumer: merge, unit gate, Jenkins once, stamp, archive both homes, deploy.sh only, Gumroad, wiki-sync, work measure, Rule 18 re-score of Row 106, retire branch.
