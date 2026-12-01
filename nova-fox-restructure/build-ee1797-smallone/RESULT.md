# Nova Fox BUILD — The Small One (NEW KIND `smallone`, F-GAME-90 §4 item 4, second of the subspace pair, monster stream) — EE 1797 tick

**Verdict: BUILD GREEN — ready for TEST.** Builder's own checks only (not the TEST verdict).
All execution hub-side on aletheia-core (100.88.154.1, wbic16) via fleet-ssh.sh + scp'd
hub-*.sh/.py scripts (this directory). Nothing built on the hatch VM except this RESULT.md
and the scripts/evidence. No e2e/Jenkins (TEST stage's job), no merge onto exo, no staging,
no NF_SHIP_EE stamp, no awsbox touch.
Evidence: verify.out, create.out, fixture.out, build1.out, debug1–4.out, final.out,
final2.out, fix1.out, commit.out, recon1–11.out, hub-*.sh, hub-edit-world.py,
hub-edit-game.py, hub-fixture.py, hub-finalize-test.py, hub-fix1.py,
smallone-test-block.js — all in this directory.

## Starting-state verification (verify.out)
- Hub `origin/exo` == `ls-remote origin exo` == `e3e9c39227dff607d647d8ead59eddb3ef031f08`
  (EE 1792 stamp head, demo178 lineage) — exactly the briefed base; still unmoved at end
  of tick (commit.out re-check).
- REBASE-NEEDED: **0** across all top-level `*.md` in ~/nf-repo (BUILD-QUEUE.md,
  JOY-BANTER-DRAFT-EMISE.md, JOY-BANTER.md, MR-ENTRY.md, README.md).
- demo179 FREE hub-wide before use (no demo179 in any hub tree; the stamp's `builds/`
  listing ends at demo178); worktree path `~/nf-build-ee1797` free; no prior `ee1797*` branch.
- demo178 identity at the stamp (git show): index.html `d2cf01a8…`, lite.html `310bf73f…`,
  world.js `744ce1ce…`, game3.js `a7ded5cd…`, test3.mjs `f9ba00b7…`, build3.py `821e5fba…`,
  page3.html `6573f383…`; `NF_SHIP_EE:1792` exactly 1× in game3.js; `check("smallone:` = 0,
  `check("bouncer:` = 47 at the stamp. demo178 verified untouched at end of tick
  (final2.out hashes match the stamp exactly).

## Fresh tree demo179
- New hub worktree `~/nf-build-ee1797`, branch `ee1797-smallone`, at exo head e3e9c39.
- Copied with `bash ~/nf-ship-ee1779/copy-tree.sh builds/demo178 builds/demo179`
  (the EE 1783 precedent's mechanism; 0 snapshot dirs carried).
  Post-copy hashes byte-identical to demo178. demo178 never edited.

## Fixture-first (create.out, fixture.out)
- Pristine demo179 (after `python3 build3.py` + `--lite` regenerated the assets
  snapshot, the established pattern): **2572 passed, 0 failed** — the demo178 baseline.
- The new `smallone:` pins were then inserted into test3.mjs **alone** (accessing the new
  exports through the already-imported `WORLD` namespace with safe fallbacks, so missing
  exports fail as checks rather than aborting the suite) and the suite re-run:
  **2597 passed, 24 failed** — every failure is a new smallone pin (tables, ACCEL, rise
  hash/chain/live seeding, cap counting, first-action/morph/spit on the fight clock,
  abroad + home scar naming, measures, flinch pose/wiring, mesh/intro/sound sources,
  cuteMotion exemption). The 25 new pins that already passed on base code are the
  universal-rule pins the kind inherits (hp-2 fallback, kind-name role fallback,
  no-sight-aggro absence, strike-aggro, guard glance, phase-0 visibility, carriable,
  scar-only, generic home scar for other kinds, Prince/F-GAME-95 source pins) — as they should.

## What was built

### world.js (+79 / −15 lines vs demo178)
- **New kind tables:** FIGHT_STAGE_TICKS `smallone: [5, 15]`; FIGHT_STAGE_NAMES
  `["Huddled", "Startled", "Scattered"]`; MONSTER_ACTIONS `["lunge", "spit", "guard"]`
  (the surface/flicker/bouncer cycle reused, per the cast's own precedent);
  FIGHT_ACTION_BASE_TICKS `smallone: 5`. hp **2** in both hp chains (monsterMaxHp +
  spawnMonster). **MONSTER_ACCEL entry 2.0** ("very fast" at the shipped ceiling,
  flicker/withe precedent). **No role-chain entry** — the chain's `: kind` fallback gives
  him the kind-name role: never hunter, never stalker. **No monsterVisible branch**
  (default phase-0), **spit-range ternary NOT extended** (default range 11) — all pinned.
- **Seeding:** new `smallOneRises(seed, sx, sy)` = `kernels.hash(`${seed}|smallone|${sx},${sy}`) % 4 === 0`,
  placed in the `_createScroll` rise chain **after `bouncerRises`** for realm `nova` only —
  Nova Prime effective rise (4/5)×(3/4)×(1/4) = 3/20; flicker and bouncer precedence and
  every earlier kind's rate untouched.
- **Full-cast lists:** `smallone` added to 6 of the 7 bouncer-era lists — reengage
  hysteresis, disengage-by-distance, rest/home upkeep, `_realmSurfaceCount` cap list,
  login-guard disengage, and the scar-abroad condition. **Deliberately NOT added to the
  engage-on-sight list (world.js:2470)** — see Deviations. Display-name chains
  (glance / struck / scar-abroad / morph) name him "small one". Pack lists
  (`_noteSeen`, strikeMonster pack-share) deliberately NOT extended — he is **solitary**,
  like the mesa and the bouncer; he aggros only via strikeMonster's universal aggro.
- **"The book remembers":** the death branch's home-scar detail gains a smallone-only
  branch — `"the Small One was struck out of the world; the book remembers"` (exact
  DESIGN wording); the abroad variant names Nova Prime via the naming chain; every
  other kind's generic line is byte-untouched.
- **Measures block** (after the Bouncer block, before the Bracehold pace block), named
  constants + pure helpers only: `SMALLONE_FLINCH_LEAD_MS` **120**,
  `SMALLONE_EAR_SCALE` **1.25**, `SMALLONE_BODY_SCALE` **0.6**, voice constants
  `SMALLONE_VOICE_HZ` 880 / `SMALLONE_VOICE_HZ2` 1170 / `SMALLONE_VOICE_GAIN` 0.1 /
  `SMALLONE_VOICE_MS` 90; helpers `smallOneEarScale`, `smallOneBodyScale`,
  `smallOneFlinchPoseAt` (the 120 ms startle shape: inactive outside the window,
  sin-peak mid-window).

### game3.js (+85 / −3 lines vs demo178; −3 includes the ternary line rewrite)
- **Mesh:** new `buildMonsterMesh` branch for `smallone` — a very small figure after
  Shepard's 1926 drawings: group scale `SMALLONE_BODY_SCALE` (0.6), a small body and
  head, and two ears sized at `0.34 * SMALLONE_EAR_SCALE` — the drawing's largest note
  at +25%. The ears are plain meshes that never move (no flick, no lag imported).
  userData: smallOneHead, smallOneEars. No PointLight of its own. The shared sync's
  scale ternary also carries `m.kind === "smallone" ? SMALLONE_BODY_SCALE` (the
  flicker-0.8 precedent), so he stands at 0.6 in the live view, not just at build time.
- **`syncSmallOne(m, mesh, now, dt)`** beside `syncBouncer` + dispatch in
  `syncMonsterMeshes`: reads the per-kind swing-timestamp Map `smallOneFlinchAt`;
  poses the full-body startle across the 120 ms window — `mesh.rotation.x` lean
  (−0.38·k) and a `mesh.position.y` crouch-dip (−0.14·k), k from `smallOneFlinchPoseAt`.
  Mesh-only: it writes nothing else, and no fight/movement/velocity code reads the pose.
- **Flinch wiring (route (a), as pinned):** `tryStrike` writes
  `smallOneFlinchAt.set(best.id, performance.now())` in the same synchronous swing
  instant as `showSwing()`, immediately after target resolution and before any strike
  application; `applyStrikeHit` writes the same Map at its head for the dash path.
  Damage still applies synchronously, exactly as shipped; no strike is gated,
  bonused, or refused by the flinch.
- **Sound:** new bespoke `sfx.smallOneVoice()` beside `bouncerSpring` — two
  formant-like sine blips (880 → 1170 Hz, 90 ms) over band-passed noise that stop
  before resolving into a word (`stats.smallOneVoices`); fired from `syncSmallOne`
  on the flinch, gated by the `smallOneVoicedAt` timestamp Map — exactly once per
  startle. `monsterHurt` smallone branch (tone 640 sine yip / noise 1800 highpass);
  `monsterMorph` smallone entries (tone 150 / noise 700).
- **Intro card:** `smallone: { name: "THE SMALL ONE", epithet: "…not everything in
  subspace is a threat — the fight verbs are a choice, and the book remembers" }`
  in MONSTER_INTROS + an `introKindKey` branch.
- **cuteMotion:** smallone exempted inside `cuteMotion` itself (the pillar/bouncer
  idiom) — see Deviations.

### test3.mjs (+313 / −3 lines vs demo178)
- Imports extended (smallOneRises with the Rises group; the SMALLONE_* constants/helpers
  after the Bouncer group; the fixture fallback destructure removed by hub-finalize-test.py).
- One new `== THE SMALL ONE ==` block after THE BOUNCER: **49 checks** covering every
  BUILD-acceptance item in the EE 1795–1796 design: kind id; tables [5,15] +
  Huddled/Startled/Scattered + actions + base 5; 18-kind cast with **all 17 existing
  kinds' tables pinned unchanged**; hp 2; MONSTER_ACCEL 2.0; no-visible-branch,
  no-role-entry, and spit-range source pins; rise hash determinism + 1-in-4 rate;
  chain ordering flicker → bouncer → smallOne (source + live); effective 3/20 rate;
  live seeding in Nova only (none in Logos/Ashfall); cap-counted (count + full-realm);
  role fallback — never hunter/stalker; **no sight aggro** (fox stands beside him for
  6 ticks: no engage, no aggro, no fight events) then strike-aggro, first action lunge,
  morph Scattered at 15 fight ticks; spit at 11 not 12; solitary in both directions +
  pack memory; guard glance; phase-0 visibility; carriable + native unrewritten;
  scar-only on death; carried scar naming Nova Prime; **home scar naming the Small One
  while a surface kind's home scar stays generic**; measures 120/1.25/0.6; flinch pose
  window shape; **mesh-only source pin** (pose read nowhere in world.js outside its
  measures block; in game3.js its only reader is syncSmallOne); swing-keyed Map writes
  in tryStrike/applyStrikeHit (source pins, incl. ordering); voice exactly once per
  flinch Map-gated (source pin); sync/mesh/intro/sound/cuteMotion source pins; Prince
  ear-flick / F-GAME-95 untouched source pins.
- The one pre-existing pin changed: the bouncer block's cast-count check 17 → 18
  (a count pin, not a table pin — the new kind necessarily bumps the cast; the
  bouncer's own tables are pinned unchanged in both blocks). No other pre-existing
  pin was changed, weakened, or removed.

### Untouched, as pinned
- build3.py and page3.html **byte-identical** to demo178 (diff 0/0; hashes below).
- All 17 existing kinds' tables/measures unchanged (pinned in-suite); the Prince's
  three mesa-gated `_lastSoundAt` writers verified still exactly 3 (final2.out);
  F-GAME-95's strike flinch untouched; the Bouncer's five measures untouched.
- F-GAME-97 stance and F-GAME-96 recoil compose generically; no new action verbs;
  no new physics; gravity dial untouched.

## Build + builder's unit checks (final.out, fix1.out)
- `python3 build3.py` exit 0 — narration 38 beats embedded (lineage baseline);
  "intro film: NOT EMBEDDED" is the shipped EE 1232 behavior of this lineage.
- `python3 build3.py --lite` exit 0 (assets/1792 snapshot regenerated, 54 files + manifest).
- `node --check` clean: world.js, test3.mjs, game3.js (checked as a module copy —
  the raw file is a build fragment with top-level await), and the regenerated
  `_built_module3.mjs`.
- **Unit (builder's own check, final): `node test3.mjs` — 2621 passed, 0 failed,
  exit 0** = 2572 (demo178 baseline) + 49 new smallone checks, all `ok`.
  (Intermediate run was 2618/3: the expected bouncer cast-count bump plus two
  over-strict source pins of my own — the PointLight slice anchor and the
  Bracehold end-anchor — both fixed in hub-finalize-test.py by anchoring the
  slices the way the cast's own pins do, without weakening any pin's claim.)
- **NF_SHIP_EE:1792 exactly 1× in demo179 index.html, lite.html, game3.js, and
  _built_module3.mjs** — inherited stamp kept exactly as-is; producer did not stamp.

## Build hashes (fix1.out / final2.out)
- demo179/index.html sha256 `884006232af3195ce90bd1cc7050a31098704f7b27918bc7e9471646a34b2c63`
- demo179/lite.html sha256 `e98a48b282522376c0f6cbc8aecb07fb22b3c869c048c80ba8d797bc58a3cb77`
- demo179/world.js sha256 `64dc3b77581966a822a121c24a0e468ddd464195a482de0330bdb0ac00829f56`
- demo179/game3.js sha256 `58bdf83c5513e6f3004154a3a0015fbbd1d7569e5a30b642a6c266af185099c5`
- demo179/test3.mjs sha256 `dabfc0832c645767a0cd0a0ec600f12740844b15711bcc157ba83c8f2dd325`
- demo179/build3.py sha256 `821e5fba367b539a2a24ece69df2b7ca42651ac8e1510154f78f0451abf1c537` (byte-identical to demo178)
- demo179/page3.html sha256 `6573f3833eab15dbfb8d6277a60a6ee5f33bdb13dc82c43e16b54fbea28d177e` (byte-identical to demo178)

## Git (commit.out)
- Committed in `~/nf-build-ee1797` as `827077b65a0c818acaa66e141f5642e12c0f0752` on branch
  `ee1797-smallone` (parent = base e3e9c39); branch pushed to origin and ls-remote-verified
  at that commit; **exo still at `e3e9c39227dff607d647d8ead59eddb3ef031f08`**. This follows
  the EE 1761 Prince / EE 1783 Bouncer producer precedent (commit + push the producer
  BRANCH, never exo). No merge, no stamp, no staging, no awsbox touch.

## Deviations
- **Engage-on-sight list NOT extended (world.js:2470):** the Bouncer was added to all
  seven full-cast lists; the Small One is added to six. The seventh is the
  FAMILIAR_RANGE engage-on-sight site, and adding him there would make him engage
  (phase pinned, fight clock running) when the fox merely walks close — contradicting
  the design pin "does not hunt/stalk/aggro on sight; enters a fight only when struck".
  `_fightTick` is gated only on (engaged || aggro), so once struck he fights fully.
  The no-sight-aggro behavior is pinned live in the suite.
- **cuteMotion exemption** added for smallone (inside cuteMotion, pillar/bouncer
  idiom): the generic neighbour hop writes `mesh.position.y += …`, which would fight
  the flinch's crouch-dip on the same mesh in the same frame; his motion is the
  startle alone. Recorded per the brief's conditional.
- **Intro epithet** (presentation value, not pinned by DESIGN beyond the idiom):
  "a glimmer that stayed small in Nova Prime — very small, very fast, and not a
  threat: he flinches before your blow lands, as if he heard it first, and his voice
  never becomes a word; not everything in subspace is a threat — the fight verbs are
  a choice, and the book remembers".
- **Voice synthesis values** (unstated in the record; DESIGN directs BUILD to name
  them as constants in the voice's block): SMALLONE_VOICE_HZ 880, SMALLONE_VOICE_HZ2
  1170, SMALLONE_VOICE_GAIN 0.1, SMALLONE_VOICE_MS 90. Hurt yip (tone 640) and morph
  entries (tone 150 / noise 700) are presentation choices inside the per-kind sfx
  idiom, as are the flinch pose magnitudes (lean −0.38 rad · k, dip −0.14 · k) and
  the mesh's body proportions. Every design-pinned number (120 / 1.25 / 0.6 / hp 2 /
  [5,15] / base 5 / ACCEL 2.0 / 1-in-4 after bouncerRises) is exactly as pinned.
- **Flinch timestamp placement in tryStrike:** `showSwing()` runs before
  `strikeTarget()` in the shipped handler, so the Map write sits immediately after
  target resolution — the same synchronous swing instant, before any damage is
  applied. This is route (a) as pinned; nothing about strike timing changes.

## Cautionary findings
- **A syntax break was caught only by the final built-module check, not by the
  unit suite:** the first version of the live-scale ternary edit appended a `//`
  comment mid-expression in game3.js, commenting out the rest of that line. The
  unit suite stayed green throughout (test3.mjs source-pins game3.js but never
  parses it), while `_built_module3.mjs` failed `node --check`. Fixed in
  hub-fix1.py (comment moved to its own line), rebuilt, and re-verified:
  game3.js-as-module and the built module both parse, unit still 2621/0.
  Lesson for TEST: the Jenkins e2e is the first stage that would have caught
  this class of error — the builder's final gate now includes a built-module
  parse check, and it earned its place.
- The flinch pose is driven by the view's `performance.now()` swing timestamps
  (the shipped sync idiom), so two clients agree on the startle only to clock
  agreement — the same caveat the Whistler/Long-Ears/Prince/Bouncer syncs carry;
  no fight state reads it.
- A swing aimed at a small one that misses or glances still writes the flinch
  timestamp (the startle keys to the swing, not the landing — that is route (a)'s
  whole shape: he flinches from the fox's action, and the voice sounds once per
  swing that targets him).
- TEST stage still owed: Jenkins e2e (nova-fox-e2e) against demo179 / commit
  827077b — not run here, per the Jenkins-only rule.
