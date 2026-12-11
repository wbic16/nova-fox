# MR-ENTRY — Row 74 Sm+Ta (EE 4057, producer)

Branch `ee4057-row74-smta` — one commit, producer stage only (not merged, not shipped).

Row 74 — F-GAME-120 rift crosses from its own cell — was NOT, missing exactly Sm and Ta (census PACKET-4):

- **Sm (was indirect only):** the bore's S-GLIMMER tint is M3's surface assignment at mesh build, for every transit — not this row's. Now the crossing resolves its own class at its own event: `row74CrossingScentClass()` = `scentSurfaceClass("rift")` = S-GLIMMER (GROK-1B's surface table, no new row), hex from SCENT_CLASSES (#b8a0ff), state-marked refused, no hand hex — fired in endTransit's crossed branch beside the shipped So/To.
- **Ta (was none):** `row74CrossingShapeFrame` resolves the crossing's shape through the M6 resolver — `shapeRecipe("joy")` → family ROUND, primitive "octahedron-torus", the ring appendage (the rift ring's own codified form) — verb FILL, fill keyed through the credit resolver to the feature's own quantity: the crossing itself (crossed → 12/12 filled; unmade → 0/12). `row74RenderCrossing` draws a torus glyph on the far ring's own group, arc = the frame's FILL measure, material colour = the frame's class hex; frame recorded in `row74CrossingLast` + `riftCross74` hook.

Pins: PIN-R74-0..4/G/B/BG (+8). Baseline pristine 4376/0; ported 4384/0 ×2. Fail-on-baseline vs demo368: PIN-R74-0..4 FAIL by name, PIN-R74-G PASS. `node --check` clean; `build3.py --lite` rc=0; producer tree unstamped (NF_SHIP_EE:4055 ×1).

Consumer: merge, unit gate (expect 4384/0), Jenkins once, stamp, archive both homes, deploy.sh only, Gumroad, wiki-sync, work measure, Rule 18 re-score of Row 74, retire branch.
