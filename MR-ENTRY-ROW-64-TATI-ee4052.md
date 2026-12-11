# MR-ENTRY — Row 64 Ta+Ti (EE 4052, producer)

Branch `ee4052-row64-tati` — one commit, producer stage only (not merged, not shipped).

Row 64 — ExoSand micro-optimizations, "The sand, kept quick" (BA-3) — was NOT, missing exactly Ta and Ti (census PACKET-4):

- **Ta (was data-only):** the descriptor carried `shapeVerb` only as data (`el.dataset.verb`). Now `row64SandWorkShapeFrame` resolves the work's shape through the M6 resolver — `shapeRecipe("block")` → family ANGULAR, primitive "cube" — with BA-3's own codified verb kept verbatim (latest press: melt → SPLIT, set → FILL) and a FILL measure keyed through the credit resolver to the feature's own quantity: the share of reached faces the optimizations left as they were (`unwritten / (warmed+cooled+unwritten)`, in twelfths). `row64RenderSandWork` draws the cube glyph (`.ba3-64-glyph`) on the #sandwork panel itself, fill height = the frame's FILL measure, wearing the panel's shipped `scentUiAccent(desc.accent)`; frame recorded in `row64SandWorkShapeLast` + `sandWorkShape64` hook.
- **Ti (was frozen):** the panel re-read on the 120 ms thermal tick, but it stands only in the Workshop (stone floor, thermal field cleared), so its counts froze while visible. Now the panel keeps its own session record (opened-at, tick renewals — Row 15 idiom, session-only, never stored): `ba3ShowSandWork` opens/rests it, `ba3SandWorkTick` renews it on every tick, and `row64SandWorkTimeFrame` reads it against the live `epochEE` clock (age, opening EE, tick count, phase across the 120 ms seam), drawn as a line + `.ba3-64-phase` bar on the panel; `sandWorkTime64` hook.

Pins: PIN-R64-0..4/G/B/BG (+8). Baseline pristine 4368/0; ported 4376/0 ×2. Fail-on-baseline vs demo368: PIN-R64-0..4 FAIL by name, PIN-R64-G PASS. `node --check` clean; `build3.py --lite` rc=0; producer tree unstamped (NF_SHIP_EE:4050 ×1).

Consumer: merge, unit gate (expect 4376/0), Jenkins once, stamp, archive both homes, deploy.sh only, Gumroad, wiki-sync, work measure, Rule 18 re-score of Row 64, retire branch.
