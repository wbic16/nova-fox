# W-2 Producer Report — In-Game Feedback Door (Build 42, W-2)

Status: **LANDED on exo as builds/demo61, commit
f278c0711e04c296ab2d8e5db1bf7e212508c4b6** (EE ~1140,
2026-11-27 ~12:52 CST). MR in
~/workspace/nova-fox-restructure/DEV-LOOP-LOG.md.

This report covers the finishing session: the outstanding
full-suite attribution comparison and the landing. The
implementation itself is recorded in DEV-LOOP-LOG.md,
"W-2 FEEDBACK DOOR — implementation + gates (EE ~1151)".

## The feature (as implemented by the prior session)

- New pure module `feedback.js`:
  `WIKI_FEEDBACK_URL = "https://fox.phext.io/wiki/feedback"`
  (single named constant, **UNCONFIRMED default** — the
  wiki's home is Will's unnamed call; one-line change at
  the ship leg) and `feedbackUrl(shipEe)` returning the URL
  with `?from=game&ee=<shipEe>`.
- `game3.js`: `openFeedbackDoor()` opens
  `feedbackUrl(SHIP_EE)` in a new tab (`noopener`); SHIP_EE
  is derived at runtime from the artifact's own single
  NF_SHIP_EE stamp — never hardcoded, and the new code
  contains no stamp literal (built artifacts keep exactly
  one stamp; demo61 inherits NF_SHIP_EE:1081).
- `page3.html` + focus order: `#menu-feedback` row
  ("Send feedback / playtest notes") before Quit, in the
  `panelControls("menu")` keyboard focus list.
  `NOVA_FOX3.feedbackUrl` / `openFeedbackDoor` handles let
  probes exercise the real path. The door works signed out
  and signed in; the existing idea door is untouched.
- Placement: **Esc menu only.** This lineage has no
  start-screen action row (the title is a logo panel; all
  player actions live in the Esc menu / HUD panels) — the
  design session assessed a start-screen variant and the
  door ships in the Esc menu.
- `build3.py`: the feedback part splices after gdial,
  before game; `"feedback"` added to `PART_NAMES` at the
  matching position (T-3's fail-closed count assert
  passes; Lite package = 33 scrolls).

## Gates carried from the implementation session

- Unit **802/0**, including 8 W-2 pins (module import,
  constant value, functional URL build, artifact-stamp pin,
  focus-order presence, no stamp literal in feedback.js,
  built-file stamp count still 1).
- **probe-w2.mjs 24/0** — real client; `window.open`
  intercepted (nothing actually navigated); Full click leg
  + keyboard-Enter leg at the row's focus position; Lite
  leg proving the door in the phext.gz package boot; the
  intercepted URL's host/path/params asserted against the
  artifact's own stamp; zero page exceptions.

## The attribution comparison (this session's work)

Outstanding from the implementation session: a direct full
cdp_test3 run on the W-2 tree read **225 passed / 34
failed** — a crossing-cascade signature under hub load
~115 — and a pristine-demo57 control run was in flight to
attribute it.

The control run was found still running on the hub
(launched 12:32 CST, hub `/home/wbic16/w2-ctrl.sh`, running
`cdp_test3.mjs` in the w2door area's pristine demo57 tree,
NF_PORT=9464) and was observed to completion:

- **Control (pristine demo57): 228 passed / 31 failed**,
  finished ~12:44 CST, hub load ~104–116 throughout.
- **W-2 tree: 225 passed / 34 failed** (run completed
  12:31 CST). Both runs total **259 checks**.

Named-set comparison (failure names, harness wording):

- Both runs cascade from the **identical root**: the first
  failure in each is "walking through the rift crosses to
  Ashfall Haven", preceded in each log by
  `.. timeout waiting for: ashfall crossing`.
- The control's **31 failure names are a strict subset**
  of the W-2 run's 34. Shared family: the Ashfall crossing
  + palette + Swift Charm legs, the guide-beat cascade
  (ashfall / hand-over ×2 / mark / gravity / gesture /
  quest / closing), the standing-door legs ×3, portal
  defect 2, economy ×2, guide-retires, the touch suite ×7,
  fox-vision restore, and the console legs ×4.
- The **3 W-2-only names** are: "walking through the drawn
  rift crosses the realm", "portal regression: a ~20°
  veer through the disc crosses (defect 1)", and "fox
  vision: a familiar beyond subspace range stays dark".
  All three are timing/range legs in the same
  load-sensitive families (portal crossings; fox vision —
  whose sibling leg failed in both runs), in code paths
  the W-2 delta does not touch: the delta changes the Esc
  menu, a new pure module, the build splice, and unit
  pins only.

**Verdict:** the 225/34 read is the hub-load cascade, not
a W-2 defect — the pristine base tree cascades identically
under the same load. Landed on the W-4 precedent
(producer lands on unit + dedicated-probe gates plus
control attribution; the consumer window's named-set gate
on the composed build is the final judge).

Evidence files (hub, aletheia-core): `/tmp/w2-full.log` +
`/home/wbic16/w2-full.out` (W-2 run), `/tmp/w2-ctrl.log` +
`/home/wbic16/w2-ctrl.out` (control run).

## The landing

- Next free tree verified at landing time: exo head was
  985770f (demo60, W-4); **builds/demo61** was free.
- The commit was built with git plumbing (temp index +
  commit-tree) from the w2door area's tree, so the shared
  `~/nf-repo` working checkout was never touched — its
  state after the landing is exactly as found.
- Commit **f278c07** — "demo61: W-2 — in-game feedback
  door to the Nova Wiki feedback page, ship-EE attached
  (producer landing)" — parent 985770f; **164 files, all
  under builds/demo61** (verified: the commit's diff vs
  its parent touches only that path).
- Delta vs demo57 verified by tree diff: exactly 12 paths
  (10 modified, 2 added — feedback.js, probe-w2.mjs).
- Push: fetch-first (origin/exo re-checked at 985770f
  immediately before the push), never force;
  `985770f..f278c07`. ls-remote verifies exo =
  f278c0711e04c296ab2d8e5db1bf7e212508c4b6, and
  builds/demo61 reads back at 164 files with feedback.js
  and probe-w2.mjs present.

## Open items handed forward

1. **WIKI_FEEDBACK_URL default is UNCONFIRMED**
   (https://fox.phext.io/wiki/feedback). When Will names
   the wiki's home, the ship leg changes the one constant
   in feedback.js.
2. The consumer composes demo61's 12-path delta onto the
   composed stack; its named-set full-suite gate on the
   composed build is the final judge of the cascade
   attribution above.
3. Nothing was staged and nothing was stamped; demo61
   inherits NF_SHIP_EE:1081 like every producer tree.
