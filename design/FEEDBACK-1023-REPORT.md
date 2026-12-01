# EE 1023 feedback batch — demo31 (GO-LIVE build)

Will's feedback, 2026-11-26 23:29 CST (playtest of demo29), items 1–6; items 7–8 added 23:32 CST. Re-targeted 23:31 CST: **"re-target demo31 for go-live"** — when demo31 stages green, fox.phext.io's default serve and the Gumroad product's files both come from demo31's staging.

- **Seed:** demo29 (wbic16/nova-fox@exo 47a60e6, the EE 1023 staged build), hub nf-env area `demo31` (CDP port 9412), tree `builds/demo31`.
- **Rebase chain (cake rule):** onto demo28-rebased-on-demo29 when it lands, then onto demo30 (Lite/Full packaging) when it lands; gates re-run after each rebase. demo30's packaging (Lite ≤1.9 MB + assets/<EE>/ + Full, GTM at source in page3.html) must be in the final tree — go-live needs the packaging, not just the feedback items.
- **Status at build start (23:32 CST):** exo head 47a60e6; demo28 not yet landed (its rebase onto demo29 in flight); demo30 rebased onto demo29 in its own tree, gates green there (unit 466/466, full suite 79/8 baseline, Lite probe 16/0), not yet committed.

## Design record (written before the code, per brief)

### Item 1 — rifts integrated with the world (replaces demo29's pocket transit)
Demo29's transit teleported the fox to a reserved pocket scroll (512,512) where a canvas-textured kaleidoscope tube stood in a generated corridor. That is the "sprite fakery" being replaced. The new transit never leaves the world the fox is standing in:

- **Warp transit in place.** Stepping into the ring's disc starts a 2.6 s warp envelope (0→1→0). At the envelope's peak the crossing executes through the *same* `crossThroughRift` machinery every crossing has always used (carried monsters, far ring re-armed at the fox's back, arrival beats). Stepping back out of the disc before the peak aborts the crossing, unmade. The pocket scroll, the canvas tube, the gravity forcing, and the 90 s patience timer are all removed.
- **Real screen warping.** The main render gains a post pass (render target + fullscreen warp shader: swirl, radial pinch, chromatic aberration, destination-band tint) whose strength is the warp envelope. It warps the actual rendered 3D scene — no overlay art. A standing rift also bends the picture slightly at all times (proximity-scaled shimmer centered on the ring's projected position): rifts visibly warp the world around them, not only while crossed.
- **Hyperspace in the scene.** A line-segment streak field rides the camera during the envelope (real geometry rushing past), plus an FOV punch (74→90→74).
- **Subspace accommodates rifts.** Rift links now *register in subspace* (`sub.riftLinks`): while a link stands, the physics tick steps Life/growth for the far end's scroll as well as the player's neighborhood — the two ends of a rift are stitched in the simulation, so the world across the door stays alive while the door stands. Before this build a rift was a view-layer object only; subspace now carries it.
- **Named limit:** the far side's *chunk meshes* remain view-side (the portal view already renders the far landing live through the ring). The simulation stitch is real; a fully unified two-realm mesh scene is not what this engine does anywhere, and is not faked here.

### Item 2 — more frequent random dialogue
The banter discipline lives in `BANTER_TUNABLES` (banter.js). Tightened: global gap 45 s → 20 s, same-group gap 90 s → 40 s, opening grace 20 s → 12 s. Pool lock and the named-line protections unchanged.

### Item 3 — monsters: cute interactions + aggro + red when attacked
- **Aggro (world.js):** a struck surface familiar or guardian that survives *aggroes*: it engages (phase pinned visible), hunts the fox from beyond its haunt radius at +1 step speed, and holds the grudge for 300 ticks (~3¼ min at the 650 ms tick) before cooling. The training wisp is exempt from hunting (canon: it waits where it was set) but still flashes.
- **Red when attacked (view):** a landed strike stamps a hit-flash; the familiar's materials blend toward hot red for 0.7 s, and an aggroed familiar keeps a low ember-red tint until it cools.
- **Cute interactions (view):** familiars with a neighbour within ~5 blocks occasionally face each other and hop in turns ("chatter"); a lone familiar near the fox occasionally does a happy twirl. Hash-windowed, so the moments are sparse and shared between witnesses. Aggro or transit suppresses the charm.

### Item 4 — opening lines ~40% faster, no gaps
The narration queue (game3.js) plays guide beats (N-01…N-09) at `playbackRate` 1.4 and drops the 240 ms breath between lines when the line that just ended is an opening line. Event beats and banter takes keep their recorded pace. (The guide's *text* advances on play conditions, not on the voice; the forced slowness Will heard is the voice's pacing and the inter-line breath — both are what changed.)

### Item 5 — equip the sword; show it when swinging
- Ownership is now tracked (`ownsSword`/`ownsLance`, set at pickup). A new remappable binding, **Equip weapon** (default KeyZ — KeyR is a note key), puts the other owned weapon in hand, or the sword if the hand is empty; the choice is toasted by name.
- The swing: when the Small Sword is in hand, the generic swoosh wedge is replaced by a camera-held sword model (the same blade/guard/grip construction as the world item) that raises and sweeps across the view on the swing clock. The Star Lance keeps its larger wedge.

### Item 6 — waypoints to the hall
- **In-world:** a golden light pillar + slowly turning gem at the Unexpected Hall's entrance shaft (Nova, 44,30), visible across the home realm while the quest is unfinished; it fades as you arrive and is gone once the Deep Stone is reached.
- **HUD:** a diamond waypoint marker tracks the shaft — projected on screen when visible, clamped to the screen edge with the distance in blocks when it isn't — until the quest is done or the fox is inside the hall.

### Item 7 — geometry shifts subtly as you traverse the overworld
Rides the world's existing growth machinery (the mesher already rebuilds chunks whose growth signature drifts): a *moving* fox lends the Life cells around his path a growth floor (0.34 × pace factor, within 10 cells), so bloom and crystal geometry creeps up along the walked country and ebbs after he passes. Standing still lends nothing. Real blocks, real rebuilds — no overlay, no shader trick.

### Item 8 — single click to carve (interpretation, stated plainly)
The carve mechanic in the code is the **chisel**: aim at a block, press C (or a non-strike click) — three strokes shaped it down by degrees and the third broke it through. One stroke now completes the carve: `chiselBlock` breaks the block through on the first stroke, writing the same `break` inscription the third stroke used to write. **The tune system is untouched** — three notes still make a tune and a place, exactly as the brief's guardrail requires ("keep the tune/place semantics intact"). The guide's chisel step (in-code tutorial text, not the ratified N-script) is reworded to match. Named consequence: the three Chisel Degree ladder rungs' shop *effect text* describes the old degrees; the rungs never gated the chisel in code (checked — no `ownsRung` consult in the stroke path), so nothing mechanical depends on the text, but the copy is stale and is flagged here rather than silently rewritten.

## Build log

- EE ~1029: seeded from demo29 @ 47a60e6 in nf-env area `demo31`
  (CDP port 9412); `builds/demo31` copied from `builds/demo29`.
  All edits applied to BOTH `builds/demo31` and `engine/integration`
  (identical at seed; nf-unit defaults to engine/integration and
  demo30's pattern re-seeds demo trees from it).
- world.js + banter.js + first test pins: unit 479/1 → the one
  failure was my own traversal pin mis-stating the lend as a cap;
  pin corrected → **480 passed, 0 failed**.
- game3.js edits (items 1, 3-view, 4, 5, 6, 7-tick, 8-copy) +
  page3.html waypoint + NOVA_FOX3 EE 1023 handles + view-side pins:
  both game3.js copies parse clean (SourceTextModule check) →
  **unit 488 passed, 0 failed**.
- One EE 995 pin was rewritten, deliberately: "the rift is walked:
  stepping in begins a transit through a kaleidoscope cylinder"
  pinned the pocket transit EE 1023 replaces; it now pins the warp
  transit and the ABSENCE of the pocket machinery. (Will's EE 1023
  words supersede the EE 995 behavior the pin described — the same
  treatment as the chisel pins.)
- build3.py: index.html **7,139,990 B, sha256
  82e21d8f087151c040f538ef6bf35965d88232ea88f9fa4fcb7bc5ac2d435646**
  (narration: 35 beats embedded, 25 in manifest).
- Tree copied to ~/nf-repo/builds/demo31 (the per-tree Jenkins
  pattern); probe job **nova-fox-e2e-demo31-probe** created via
  REST as builders; build #1 triggered.
- NOTE on probe-995 as a regression gate: its transit legs assert
  the EE 995 pocket (pos.x > 30000 in the passage). Against demo31
  those legs fail BY DESIGN — the behavior they pin is the thing
  EE 1023 replaced. The regression gate for demo31 is the full
  suite (79/8 baseline) + probe-1023; probe-995's non-transit legs
  (Joy, sword, menu, panel, engagement) are re-covered by
  probe-1023 where EE 1023 touches them (sword/equip, panel,
  transit, aggro).

- EE ~1033: previous builder ended silently after probe green (probe
  builds #3/#4 SUCCESS 21/21). Continuation builder restarted the
  remainder in original scope: full e2e → unit re-run → stamp →
  commit → stage. Verified at restart: nf-repo builds/demo31
  index.html 7,141,006 B, sha256 40c25c7b…, stamp still the inherited
  NF_SHIP_EE:1023; origin/exo still 47a60e6; demo28/demo30 not landed
  (both wait on demo28) — demo31 ships on the demo29 base per the
  brief's fallback and names the packaging gap plainly.

- EE ~1034: pre-rebase gates on the demo29-seeded tree: unit
  **488 passed, 0 failed** (nf-unit, area demo31 engine/integration);
  Jenkins full job `nova-fox-e2e-demo31` created via REST as builders
  (modeled on the demo29 job, NF_PORT=9414), build #1 triggered.
- EE ~1035: **CHAIN UPDATE (cake rule):** the phone fix landed while
  gates ran — rebased onto demo29, shipped as `builds/demo30`,
  commit **ed482d6** on exo, stamped NF_SHIP_EE:1032, staged at
  awsbox (sha256 5b6248fa…). It is the base of record. demo31's
  demo29-seeded tree will NOT stage (it would regress the phone fix
  at staging); demo31 is being rebased onto ed482d6 and re-gated.
  The unrebased gate results are kept as evidence only.

- EE ~1036: **rebase onto ed482d6 done.** demo31's change set vs
  demo29 (banter.js, game3.js, page3.html, test3.mjs, world.js +
  new probe-1023.mjs) ported by 3-way merge (base demo29@47a60e6,
  ours demo30@ed482d6, theirs demo31) — all 10 merges (builds tree +
  engine/integration) CLEAN, zero conflicts. Rebased tree assembled
  as demo30 copy + merged files; markers verified both parents
  present (demo31: `riftLinks` ×5 in world.js, `OPENING_RATE` ×2;
  phone fix: IP-1 anchoring ×2). Pre-rebase demo31 preserved at
  ~/nf-untracked-backup/demo31-prerebase-ee1035 on the hub.
- Rebased gates so far: unit **507 passed, 0 failed** in BOTH
  builds/demo31 and engine/integration (488 demo31 pins + 19 phone
  pins, exactly as predicted); probe-1023 Jenkins
  `nova-fox-e2e-demo31-probe` build **#5: 21 passed, 0 failed**,
  SUCCESS, zero console errors. Full suite build #2 running.
- Pre-rebase evidence (demo29-seeded tree, kept per instructions):
  unit 488/488; probe #3/#4 21/21 SUCCESS; full suite
  `nova-fox-e2e-demo31` build #1: **79 passed / 8 failed**, failure
  names identical to the demo29 baseline set.

- EE ~1037: exo advanced again during the commit — demo32
  (packaging) landed at 4d14b3b, PRE-STAMP, its staging explicitly
  held behind demo31's. demo31's commit was rebased onto 4d14b3b:
  the only conflict was docs/FEATURE-STATUS.md (resolved as a union:
  demo32's packaging row + demo31's eight rows); the merged
  engine/integration was rebuilt with demo32's build3.py and
  re-verified (unit 507/507; demo31 markers + packaging prefetch
  both present). Final commit **c769f6f** on exo, ls-remote
  verified. builds/demo31's own built file was untouched by the
  rebase (sha256 4a8abd9f…).
- EE ~1037: **STAGED** via nf-stage: awsbox
  ~/fox-phext-launch/site/index.html, sha256
  4a8abd9f81d9dd4edbd793d19cdae0870d37fdad58acd41b8ad234e607663371
  verified at both ends — supersedes demo30's EE 1032 staging.

## Gates

All gates ran on the REBASED tree (demo31 on demo30@ed482d6),
except where marked pre-rebase evidence.

- **Unit:** 507 passed, 0 failed — in builds/demo31 AND
  engine/integration, pre-stamp and re-run post-stamp (488 demo31
  pins + 19 phone-fix pins). After the demo32 rebase, the merged
  engine/integration re-ran 507/507.
- **Probe (EE 1023 legs):** Jenkins `nova-fox-e2e-demo31-probe`
  build **#5: 21 passed, 0 failed, SUCCESS**, zero console errors
  (warp transit, aggro/grudge-hunt, sword/equip, panel). Pre-rebase
  builds #3/#4 also 21/21 SUCCESS.
- **Full suite:** Jenkins `nova-fox-e2e-demo31` build **#2:
  79 passed / 8 failed** — the failure set is IDENTICAL to the
  established baseline (demo29 log-diff verified name-for-name:
  7 portal/crossing legs + the harness page-exception abort). No
  new failures. The job's FAILURE result is the baseline outcome,
  same as demo26/28/29/30. Pre-rebase build #1 on the demo29 seed:
  also 79/8, baseline-identical.
- **Trigger discipline:** all triggers via Jenkins REST as
  builders; no disk one-shot jobs, no Jenkins restarts.

## Go-live readiness

**Verdict: demo31 is deploy-ready and STAGED (EE 1034).** On
Will's install, fox.phext.io serves the EE 1023 feedback batch on
top of the phone fix and everything before it: rift transit
integrated with the world (item 1, with its named limit — the
simulation stitch is real, far-side chunk meshes remain view-side,
nothing faked), more frequent dialogue, monster aggro/red-flash/
cute interactions, opening lines at 1.4× with no gaps, equip-the-
sword with the blade shown on the swing, hall waypoints, traversal
geometry shift, and single-click carve. GTM-WKWHLW6B is in the
build and goes live with this install. The Small Sword / chisel
flag from the design record stands: the Chisel Degree ladder
rungs' shop text describes the old three-stroke degrees — copy is
stale, Will's word, not silently rewritten.

**The one pending rebase:** the Lite/Full packaging has landed on
exo as **demo32 (4d14b3b, pre-stamp)** — its tree was built on the
phone-fix base and does NOT yet contain demo31's EE 1023 items, and
its own commit holds its staging behind demo31's. Its ship step is
to absorb demo31 (now directly above it on exo), stamp, and
re-stage in the two-artifact layout (Lite as fox.phext.io's
default + assets/<EE>/ + Full for Gumroad). Until then, staging
serves the single Full-form file — the packaging gap named in the
original brief, now narrowed to that one held staging.

**Install (Will's step):**
`sudo install -o www-data -g www-data -m 644 ~/fox-phext-launch/site/index.html /sites/web/fox.phext.io/index.html`
After install: fetch https://fox.phext.io/ and verify served bytes
hash-match 4a8abd9f… with NF_SHIP_EE:1034 present; then the Gumroad
Content tab takes the demo32 Full + Lite files when demo32 stages,
and Will publishes.
