# MR-ENTRY — Row 100 Sm+Ta (EE 4102, producer)

Branch `ee4102-row100-smta` — one commit, producer stage only (not merged, not shipped).

Row 100 — F-GAME-130 mobile panels behind menus — was NOT, missing exactly Sm and Ta (census PACKET-5):

- **Sm (was none):** the fold's own stuff is named by its own touch — M4_ROWS[100] names its material blockname:WOOD, the panel surface. Now `row100FoldScentClass()` = `scentClassForBlock("WOOD")` through GROK-1B's block table = S-GROWTH, hex from SCENT_CLASSES, state-marked refused, no hand hex, no new table row (the Row 60 derivation) — fired in the btn-moremenu fold handler at the fold itself, beside its shipped uiSound and m4Touch(100).
- **Ta (was none):** `row100FoldShapeFrame` resolves the fold's shape through the M6 resolver — `shapeRecipe("block")` → the panel's own family (ANGULAR), primitive (cube) and proportions, verb FILL, twelfths keyed through the credit recipe to the feature's own quantity: the folded verbs the fold stages — the seven verbs of #menu-more (menufold.js MENU_MORE), staged of total (all seven staged fills the frame; folded away, the frame stands empty). `row100RenderFold` draws a glyph over the canvas wearing the frame's class hex as its fill, its fill height the frame's FILL measure, standing while the fold is open under `row100StepFold` beside row93StepStrike; frame recorded in `row100FoldLast`, on the glyph's dataset, and exposed by the `fold100` hook.

Rejected, named in DIAGNOSIS: the menu chrome's fixed colours (not the feature's scent), a surface-table class (no panel entry; a new row is not a derivation), a kind class (the fold strikes at no kind), the figure recipe as the Ta identity (FIGURE is a person; the panel's own entry is "block"), the parked guide's lesson as the Ta measure (the guide's quantity, borrowed), and TURN/SHRINK/NOTCH/SPLIT.

Pins: PIN-R100-0..4/G/B/BG (+8). Fail-on-baseline vs demo368: PIN-R100-0..4 FAIL by name, PIN-R100-G PASS. `node --check` clean; `build3.py --lite` rc=0; producer tree unstamped (NF_SHIP_EE:4100 ×1). Test counts and hashes: see the producer RESULT.

Baseline as-run at the EE 4100 base: **4440 passed, 0 failed** (pristine, pre-edit — PIN-GUARDIAN-3 green at base this run, no flake). Ported tree counts: see RESULT (4448 expected = 4440 + 8 pins).

Consumer: merge, unit gate, Jenkins once, stamp, archive both homes, deploy.sh only, Gumroad, wiki-sync, work measure, Rule 18 re-score of Row 100, retire branch.
