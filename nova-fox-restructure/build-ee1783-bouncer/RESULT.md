# Nova Fox BUILD — The Bouncer (NEW KIND `bouncer`, F-GAME-90 §4 item 4, monster stream) — EE 1783 tick

**Verdict: BUILD GREEN — ready for TEST.** Builder's own checks only (not the TEST verdict).
All execution hub-side on aletheia-core (100.88.154.1, wbic16) via fleet-ssh.sh + scp'd
hub-*.sh/.py scripts (this directory). Nothing built on the hatch VM except this RESULT.md.
No e2e/Jenkins (TEST stage's job), no merge onto exo, no staging, no NF_SHIP_EE stamp,
no awsbox touch.
Evidence: verify.out, create.out, fixture.out, final.out, final2.out, commit.out,
recon1–9.out, hub-*.sh, hub-edit-world.py, hub-edit-game.py, hub-fixture.py,
hub-finalize-test.py, hub-fix1.py, bouncer-test-block.js — all in this directory.

## Starting-state verification (verify.out, final.out, commit.out)
- Hub `origin/exo` == `ls-remote origin exo` == `4d88d85d16e22a22ae87b9dd7cbbe72f46ff7f6c`
  (EE 1779 stamp head, demo176 lineage) — exactly the briefed base; still unmoved at end
  of tick (final.out + commit.out re-checks).
- REBASE-NEEDED: **0** across all top-level `*.md` in ~/nf-repo.
- demo177 FREE hub-wide before use (no demo177 in any hub tree, not in the stamp's
  `builds/` listing); worktree path `~/nf-build-ee1783` free; no prior `ee1783*` branch.
- demo176 identity at the stamp (git show): index.html `2f38f85d…`, lite.html `c08c62dd…`,
  world.js `5b2202ca…`, game3.js `00fa5fcc…`, test3.mjs `5f9f09fb…`, build3.py `821e5fba…`,
  page3.html `d7174ac8…`; `NF_SHIP_EE:1779` exactly 1×. demo176 verified untouched at end
  of tick (final.out hashes match the stamp exactly).

## Fresh tree demo177
- New hub worktree `~/nf-build-ee1783`, branch `ee1783-bouncer`, at exo head 4d88d85.
- Copied with `bash ~/nf-ship-ee1779/copy-tree.sh builds/demo176 builds/demo177`.
  Post-copy hashes byte-identical to demo176. demo176 never edited.

## Fixture-first (create.out, fixture.out)
- Pristine demo177 (after `python3 build3.py` + `--lite` regenerated the assets
  snapshot, the established pattern): **2525 passed, 0 failed** — the demo176 baseline.
- The new `bouncer:` pins were then inserted into test3.mjs **alone** (accessing the new
  exports through the already-imported `WORLD` namespace with safe fallbacks, so missing
  exports fail as checks rather than aborting the suite) and the suite re-run:
  **2547 passed, 25 failed, exit 1** — every failure is a new bouncer pin (tables, rise
  hash/chain/live seeding, cap counting, hunter/first-action/morph/spit, measures, arc,
  stripes, spring timing, sync/mesh/intro/sound sources, abroad scar naming). The
  universal-rule pins (scar-only, guard glance, phase-0 visibility, carriable) already
  passed on base code, as they should — they pin shipped behavior the new kind inherits.

## What was built

### world.js (+94 / −14 lines vs demo176)
- **New kind tables:** FIGHT_STAGE_TICKS `bouncer: [6, 18]`; FIGHT_STAGE_NAMES
  `["Crouched", "Sprung", "Loose"]`; MONSTER_ACTIONS `["lunge", "spit", "guard"]`
  (the surface/flicker cycle reused, per the cast's own precedent); FIGHT_ACTION_BASE_TICKS
  `bouncer: 5`. hp **2** in both hp chains (monsterMaxHp + spawnMonster). Role **hunter**.
  **No MONSTER_ACCEL entry** (default 1.0), **no monsterVisible branch** (default phase-0),
  **spit-range ternary NOT extended** (default range 11) — all pinned.
- **Seeding:** new `bouncerRises(seed, sx, sy)` = `kernels.hash(`${seed}|bouncer|${sx},${sy}`) % 4 === 0`,
  placed in the `_createScroll` rise chain **after `flickerRises`** for realm `nova` only —
  Nova Prime effective rise (4/5)×(1/4) = 1/5, flicker precedence untouched.
- **Full-cast lists:** `bouncer` added to all 7 shipped `mesa || moss` kind lists
  (engagement/hunt/search paths, `_realmSurfaceCount` cap list, disengage, scar-abroad
  condition). The one list that omits moss (world.js:2687 in demo176) was left alone,
  mirroring moss's treatment. Display-name chains (glance / struck / scar-abroad / morph)
  name the bouncer. Pack lists (`_noteSeen`, strike-share) deliberately NOT extended —
  he is **solitary**, like the mesa.
- **Measures block** (after the Prince block, before the Bracehold pace block), named
  constants + pure helpers only: `BOUNCER_APEX_HANG_MS` **350**, `BOUNCER_BOUNCE_FRAMES`
  **47** (prime), `BOUNCER_FRAME_MS` 1000/60, `BOUNCER_STRIPE_COUNT` **9**,
  `BOUNCER_STRIPE_BASE_SPACING` 0.11, `BOUNCER_STRIPE_DRIFT` **1.02**,
  `BOUNCER_SPRING_LEAD_MS` **180**, `BOUNCER_SPRING_HZ` 2400, `BOUNCER_SPRING_GAIN` 0.12,
  `BOUNCER_BOUNCE_HEIGHT` 0.85, `BOUNCER_LANDING_COMPRESSION` **0**; helpers
  `bouncerCycleMs`, `bouncerCycleIndexAt`, `bouncerPhaseMsAt`, `bouncerArcAt`
  (rise / hang-at-apex / fall), `bouncerMeshYOffsetAt`, `bouncerCompressionAt` (always 0),
  `bouncerStripeCount`, `bouncerStripeSpacingAt`, `bouncerStripeOffsetAt`,
  `bouncerNextLandingMs`, `bouncerSpringAtMs`, `bouncerSpringDue`.

### game3.js (+123 / −4 lines vs demo176)
- **Mesh:** new `buildMonsterMesh` branch for `bouncer` — long low body, **9 individually
  modelled stripe meshes** (positions from `bouncerStripeOffsetAt(i, 0)`), two
  torus-stack **spring-coil hindquarters** that never shorten, a 5-segment **articulated
  tail chain**, a long low head with ears; amber eyes (0xffa726). No PointLight of its own.
  userData: bouncerStripes, bouncerSprings, bouncerTail, bouncerHead.
- **`syncBouncer(m, mesh, now, dt)`** beside `syncPrince` + dispatch in
  `syncMonsterMeshes`: mesh-only Y arc from `bouncerArcAt(now)` /
  `bouncerMeshYOffsetAt(now)` (added to the position the shared sync set), stripe
  positions re-derived each frame at `bouncerStripeOffsetAt(i, arc.cycle)` (count
  constant, spacing ×1.02^cycle), tail lag that stills on the hang. **It writes no
  scale** (no compression), and no m.px/m.vx/fight state. The spring voice fires from
  the sync, gated by the `bouncerSpringAt` timestamp Map via `bouncerSpringDue` —
  exactly once per bounce, 180 ms before the landing.
- **Sound:** new bespoke `sfx.bouncerSpring()` beside `princeBranchSnap` (triangle twang
  at BOUNCER_SPRING_HZ + band-passed noise, `stats.bouncerSprings`); `monsterHurt`
  bouncer branch (tone 146 / noise 720 highpass); `monsterMorph` bouncer entries
  (tone 142 / noise 660).
- **Intro card:** `bouncer: { name: "THE BOUNCER", epithet: "…strike on the hang, never
  on the rise" }` in MONSTER_INTROS + an `introKindKey` branch.
- **cuteMotion:** bouncer exempted inside `cuteMotion` itself (the pillar idiom — his
  motion is the bounce; a charm hop/twirl would double it). The dispatch line in
  syncMonsterMeshes is byte-identical to demo176 (a whistler pin asserts it verbatim;
  an earlier draft of this build changed it, broke that pin, and was reverted —
  final.out/final2.out carry the evidence).

### test3.mjs (+300 / −1 lines vs demo176)
- Imports extended (bouncerRises with the Rises group; the BOUNCER_* constants/helpers
  after the Prince group). One new `== THE BOUNCER ==` block after THE MOSS: **47 checks**
  covering every BUILD-acceptance item in the EE 1782 design: kind id; tables [6,18] +
  names + actions + base 5; 17-kind cast with **all 16 existing kinds' tables pinned
  unchanged**; hp 2; accel default; no-visible-branch and spit-range source pins; rise
  hash determinism + 1-in-4 rate; chain ordering after flickerRises (source + live);
  effective 1/5 rate; live seeding in Nova only (none in Logos/Ashfall); cap-counted
  (count + full-realm); hunter/solitary (both directions + pack memory); guard glance;
  first action lunge; morph Loose at 18; spit at 11 not 12; phase-0 visibility;
  carriable + native unrewritten; scar-only on death + carried scar naming Nova Prime;
  measures 350/47/1.02/180; cycle wrap; arc hang span; **mesh-only source pin** (arc
  read nowhere in world.js outside its measures block; in game3.js its only reader is
  syncBouncer, which touches no m.px/m.vx/strike/spawn); landing without compression
  (constant 0 + sync writes no scale); stripe count constant + spacing ×1.02^n; spring
  at landing−180 exactly once per bounce; sync/mesh/intro/sound source pins.

### Untouched, as pinned
- build3.py and page3.html **byte-identical** to demo176 (diff 0/0; hashes above).
- All 16 existing kinds' tables/measures unchanged (pinned in-suite).
- F-GAME-97 stance and F-GAME-96 recoil compose generically for the new kind (he is in
  the shipped engagement lists); no new action verbs; no new physics; gravity dial
  untouched.

## Build + builder's unit checks (final2.out)
- `python3 build3.py` exit 0 — narration 38 beats embedded (lineage baseline);
  "intro film: NOT EMBEDDED" is the shipped EE 1232 behavior of this lineage.
- `python3 build3.py --lite` exit 0 (assets/1779 snapshot regenerated, 54 files + manifest).
- `node --check` clean: world.js, game3.js, test3.mjs.
- **Unit (builder's own check, final): `node test3.mjs` — 2572 passed, 0 failed,
  exit 0** = 2525 (demo176 baseline) + 47 new bouncer checks, all `ok`.
  (First full run was 2569/3: the whistler dispatch-line pin + two over-strict source
  pins of my own — all three fixed in hub-fix1.py without weakening any pre-existing pin;
  no pre-existing pin was changed, weakened, or removed.)
- **NF_SHIP_EE:1779 exactly 1× in demo177 index.html, lite.html, game3.js, and
  _built_module3.mjs** — inherited stamp kept exactly as-is; producer did not stamp.

## Build hashes (final.out)
- demo177/index.html sha256 `72ed2e47fccb8542bd508b893e1ca828556f024203818680cef765c625a2606d`
- demo177/lite.html sha256 `46a02d40863973f7789783627d73c4fbcb130217e3e2bed6dae2eee7a0ee9c27`
- demo177/world.js sha256 `744ce1ce1242ec7ec06e79f21557cd814e18cbe7d6367641a512f4c8172ad8b8`
- demo177/game3.js sha256 `56a4887d10dcc8286fadf46be4fd376c72ab93d77add6210f0cc04bddaffd853`
- demo177/test3.mjs sha256 `f9ba00b7891b9268c9e71417c39e3c05e13530057bb1cfd8626e4936d77945f3`

## Git (commit.out)
- Committed in `~/nf-build-ee1783` as `85e533267e42318ea61d6921a6ad9b4902ab02dd` on branch
  `ee1783-bouncer` (parent = base 4d88d85); branch pushed to origin and ls-remote-verified
  at that commit; **exo still at `4d88d85d16e22a22ae87b9dd7cbbe72f46ff7f6c`**. This follows
  the EE 1761 Prince producer precedent (commit + push the producer BRANCH, never exo);
  the demo175/176 pushes to exo were the consumer's land+stamp commits, which a producer
  must not perform. No merge, no stamp, no staging, no awsbox touch.

## Deviations
- **Stripe count value:** §3.6/the design pin stripe-count *constancy* and the ×1.02
  spacing drift, but no numeric count anywhere in the record. The build pins
  `BOUNCER_STRIPE_COUNT = 9` as a named constant (mesh + suite agree); if Will wants a
  different count it is a one-constant change. No other parameter was invented: every
  other number is design-pinned (350 / 47 / 1.02 / 180 / hp 2 / [6,18] / base 5) or a
  presentation choice inside the mesh/sfx idiom (bounce height 0.85, spring 2400 Hz).
- **Bounce clock frame quantum:** the 47-frame cycle is counted in frames via
  `BOUNCER_FRAME_MS = 1000/60` so the world.js helpers stay pure ms functions in the
  Prince/Long-Ears idiom; the apex hang is exactly 350 ms within that cycle.
- **cuteMotion exemption** added for bouncer (inside cuteMotion, pillar idiom) — beyond
  the letter of the hot-files list but inside game3.js and required so the generic
  neighbour-hop charm does not double his bounce; recorded here explicitly.
- Otherwise: **none.**

## Cautionary findings
- The bounce arc is driven by the view's `performance.now()` clock in syncBouncer (the
  shipped sync idiom), so two clients see the same phase only to clock agreement — the
  same caveat the Whistler/Long-Ears/Prince syncs already carry; no fight state reads it.
- `bouncerSpringDue` fires at most once per cycle index per monster (Map-gated); a tab
  that sleeps through a whole cycle skips that cycle's spring rather than doubling it.
- TEST stage still owed: Jenkins e2e (nova-fox-e2e) against demo177 / commit 85e5332 —
  not run here, per the Jenkins-only rule.
