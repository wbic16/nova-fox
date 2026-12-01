# W-5 Producer Report — the ship log on the start screen

Item: W-5 (Will's approved addition #5, EE ~1149) — VISIBLE SHIP LOG.
Recent builds + what changed, shown in-game on the start screen;
versions are ship EEs. The wiki front-page leg follows the wiki
decision and is out of scope here.

Producer: Penelope's dispatch, nf-env area `w5-shiplog` @ 787bf4d
(CDP 9436). Landed: **builds/demo58 @ 5ec580a** on exo
(ls-remote verified 5ec580acd74e…), seeded from demo57 (T-3's Lite
shape). Nothing staged, nothing stamped — the tree carries the
inherited NF_SHIP_EE:1081 token, as a producer tree should.

## What was built

- **SHIPLOG.md** (new, tree root of the build) — the source of
  record: a newest-first table in the narration-MANIFEST idiom.
  One row per ship: EE, build name, one plain line. Seeded with
  the real history from DEV-LOOP-LOG.md + the ship commit
  messages: build 42 (this) · demo41 EE 1081 · demo35 EE 1073 ·
  demo34 EE 1046 · demo32 EE 1037 · demo31 EE 1034 · demo30
  EE 1032 · demo29 EE 1023.
- **build3.py** — parses SHIPLOG.md fail-closed (first row must be
  the build being made, EE "this" → 0; shipped EEs must strictly
  descend) and bakes `const SHIP_LOG = [...]` as its own module
  part (PART_NAMES gains "shiplog", between "gdial" and "game").
  In Full the part rides the module; in Lite it is its own scroll
  of the package phext — so the log players see is the log that
  shipped them, in both boots.
- **shiplog.js** (new) — pure helpers in the ideas.js
  roadmapSplit idiom: `SHIPLOG_MAX = 8`, `shipLogRows` (validate,
  newest-first, the ee-0 row at the head), `shipLogHeadline`
  (the cap), `shipLogLine` (letters a row `EE <ee> · <name> ·
  <note>`; the ee-0 row takes the running build's own stamp —
  the same number the title's version row shows — or "this
  build" before any stamp exists).
- **page3.html** — a `#shiplog` block inside the splash panel,
  under the trail line: a "Recent builds" head and `#shiplog-rows`,
  in the splash's own dress (sky head, ruled rows, in-place scroll
  so the headline is one scroll away). Nothing else on the title
  screen moved; the always-visible version row is untouched and
  pinned as standing.
- **game3.js** — `renderShipLog()` fills the rows with text nodes
  only (a build's line is data, never markup), called at boot
  beside the version-row lettering. The panel is up with the
  splash and is dismissed by starting, with the splash.
- **probe-w5.mjs** (new) — the Jenkins probe, legs below.

## Gates

- **Unit: 804 passed / 0 failed** (nf-unit, area w5-shiplog).
  11 new `shiplog:` pins: helper ordering/cap/malformed-drop/
  lettering (incl. the stamp substitution); the SHIPLOG.md seed
  equals the real history exactly; the built Full's SHIP_LOG is
  the source's rows row-for-row (a changed source line changes
  the built panel); the Lite package's shiplog scroll carries
  the same rows, its shell the panel, its game scroll the
  render; the version row stands as it was.
- **Probe: Jenkins nova-fox-e2e-w5shiplog #1 — SUCCESS, 16/0.**
  Leg A (Full, served over http): boots, panel reads back the
  eight seeded ships newest-first, top row lettered with the
  build's own stamp matching the version row, epochs descend,
  panel headed and in view on the start screen, zero page
  exceptions, and starting dismisses the panel with the splash.
  Leg B (Lite, booted from the .phext.gz package): the same
  panel, rows byte-identical to the Full panel's, zero page
  exceptions.
- **Full e2e: Jenkins nova-fox-e2e #27, TREE=builds/demo58 —
  83 passed / 8 failed; the named failure set is byte-identical
  to the lineage baseline** (nova-fox-e2e #24 on demo55@762ca44:
  the 7 portal/crossing legs + the harness page-exception
  abort). NEW failure names: NONE. (Build #26 on this tree was
  an infrastructure failure — the runner looked before the tree
  was materialized in the hub clone; superseded by #27 and
  recorded here so the number is never read as a test result.)

## Consumer note

At stamp time, refresh SHIPLOG.md's top row: replace EE `this`
with build 42's real ship EE (the row's name and line stand as
written), then rebuild so the shipped panel's history is exact.
No other consumer action: the panel composes as an ordinary
module part, and the running build letters its own row from its
stamp even before the source refresh lands.

## Files

builds/demo58/{SHIPLOG.md (new), shiplog.js (new),
probe-w5.mjs (new), build3.py, page3.html, game3.js, test3.mjs}
+ rebuilt artifacts (index.html, lite.html,
assets/1081/*, _built_module3.mjs). Base 787bf4d (demo57).
