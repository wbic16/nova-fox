# BUILD EE 1525 — THE PALE (monster stream) — demo99 — RESULT

Builder executed hub-side on aletheia-core only (`~/nf-repo`, wbic16/nova-fox@exo),
via fleet-ssh.sh + scp'd scripts invoked by bare path. Item designed at EE 1524
(~/workspace/nova-fox-restructure/design-ee1524-monster/RESULT.md).
**Verdict: BUILD GREEN — demo99 built, unit fully green, committed and pushed.
Producer discipline held: no stamp, no staging, no awsbox contact, no Jenkins
trigger, no e2e, no merge.**

## Preconditions verified (hub-side, before any edit — precheck.out)

- HEAD == origin/exo == ls-remote == `bd6e4471250c2527cd42304d9e3e3e07a67adad1`
  (demo98 stamp EE 1522), branch `exo`, tracked-dirty **0**, fetch exit 0. ✔
- REBASE-NEEDED: grep across all 5 top-level `*.md` in ~/nf-repo — total **0**. ✔
- `builds/demo99` **absent** before the build. ✔
- demo98 `index.html` sha256 =
  `54981ed8e79da75bb2836e5d789a3693d67cf9562e65227120289660fff916d9`,
  exactly **1× NF_SHIP_EE:1522**. ✔
- Hub EE formula at precheck: **1525** (agreeing with the tick label);
  at final verify it read 1526 (clock advanced during the build).
- demo98 never edited: copied `cp -a builds/demo98 builds/demo99`; all edits
  in demo99. Post-build re-hash confirms demo98 index.html sha unchanged
  (test.out, commit.out, verify.out).

## What was built per file (hand-edits: world.js, game3.js, test3.mjs ONLY; build3.py untouched — verified byte-identical, verify.out)

- **`world.js`** (+14 lines vs demo98) — exactly per the EE 1524 design:
  - Fight tables: FIGHT_STAGE_TICKS pale **[6, 18]**; FIGHT_STAGE_NAMES
    **[Dusted, Shaled, Bared]**; MONSTER_ACTIONS **[spit, lunge, guard]**
    (reused bloom permutation — the brace-free space is exhausted);
    FIGHT_ACTION_BASE_TICKS pale **6**.
  - **NO MONSTER_ACCEL entry** (asserted in the build script) — accel default **1.0**.
  - Spawn: `paleRises` after reachRises —
    `kernels.hash(\`${seed}|pale|${sx},${sy}\`) % 4 === 0` (1-in-4); riseKind chain
    in `_createScroll` gains the Halycon Vector branch (`realmId === "halycon"`),
    placed after the reach branch; local hunt rise unchanged (surface only).
  - spawnMonster: hp **2**; role **"hunter"** always (never stalker — the
    hunter assignment sits beside the reach entry in the role chain).
  - **SOLITARY** (build-asserted): pale added to NO pack list — strike-share
    outer/recipient lists untouched, `_noteSeen` recipient lists untouched,
    NO `_noteSeen` call-site for pale.
  - Generic hunt lists (reach precedent): pale added to the reengage-hysteresis,
    engage, disengage-check, local-rise guard (negative list), reaper,
    `_realmSurfaceCount` (cap-counted), and login-guard lists.
  - `_fightTick` spit range ternary **NOT extended** (build-asserted unchanged) —
    spit range **11** standard; range 9 stays husk+withe+reach's.
  - monsterVisible: one added branch beside the bloom branch —
    `if (m.kind === "pale") return m.phase !== 2;` (visible phase≠2).
  - Naming ternaries (braces / struck / morph dark-thing chains ×3) name "pale";
    strikeMonster scar kind list gains `pale` + the scar inner ternary names
    "pale", so a carried pale killed abroad names **Halycon Vector** in its scar line.
  - Snare: no branch (normal — generic snared pace ×0.5; only the husk is deaf).
    Carriable by default (carryMonster excludes only wisp/guardian).
- **`game3.js`** (+25 lines) — MONSTER_INTROS `pale` ("THE PALE", brightest-light /
  stays-in-view / close-and-finish-in-two epithet, verbatim per design §4) +
  `introKindKey` branch; buildMonsterMesh pale branch after the reach branch,
  patterned on reach — low wide flattened body, dark 0x12100c, scale
  (1.35, 0.55, 1.1), body y 0.55, four flat dust slabs (BoxGeometry
  0.55×0.08×0.5) in shades [0x2a2418, 0x33291a, 0x23231f, 0x3a2f1e],
  shared eye pair recolored 0xd8d8c8 / flare 1.5, **NO PointLight of its own**;
  monsterHurt pale branch (tone 175 sawtooth peak 0.16 decay 0.2 slide −70,
  noise peak 0.2 decay 0.2 freq 950 highpass — design values) + monsterMorph
  kind values (148 / 610, between bloom's and reach's);
  rift-carry view lists (computeCarried / crossThroughRift, ×2) include pale.
- **`test3.mjs`** (+222 lines) — import `paleRises`; new per-kind
  `== THE PALE ==` section patterned on the bloom/reach sections with
  **39 checks** named `pale:` pinning every design number: rise determinism +
  1-in-4 density, Halycon-Vector-only scroll spawning (8×8 sweep; none in
  Nova/Best Willow), cap-counted incl. full-realm cap, hp 2 / hunter-only,
  sword ×2 / Lance ×1, tables [6,18] Dusted/Shaled/Bared, actions
  [spit, lunge, guard] base 6 (intervals 6/…/4), first action spit, morph
  Bared at 18, NO MONSTER_ACCEL entry (default 1.0), spit-range ternary
  NOT extended + spit reaches 11 not 12, solitary in both directions
  (strike-share + _noteSeen + kin), guard glance shared rule incl. rear
  strike, hunter normal pace (bloom lane gx 18), snare standard factor
  (gx 24), flute body does not skip it, phase≠2 visibility (shown 0 and 1,
  hidden 2), carriable + nativeRealmId kept, scar-only death + carried scar
  names Halycon Vector, intro card pin, mesh low-wide-flattened branch with
  scale (1.35, 0.55, 1.1) and no THREE.PointLight.
- Regenerated via `python3 build3.py --lite` (build3.py untouched):
  index.html / lite.html / _built_module3.mjs / assets/1522.
  `diff -rq demo98 demo99` differs in exactly: world.js, game3.js, test3.mjs
  + those regenerated outputs (commit.out).

## Build + unit evidence

- Build log (demo99-build.log): exit 0 —
  `narration: 35 beats embedded, 25 in manifest, 10 banter takes hooked as JOY-###`
  ✔ (NOT degraded); `intro film: NOT EMBEDDED` (expected, EE 1232);
  `index.html (Full): 6273007 bytes` (build-reported module construction).
- demo99 `index.html` on disk: **6,276,820 bytes**, sha256
  `866058b34e892f8b17316612aeae51d07567ca5b2f6c10b6310f3b83a60957e3`,
  exactly **1× NF_SHIP_EE:1522** — stamp unchanged, producer did not stamp. ✔
- `node --check`: world.js OK, game3.js OK, test3.mjs OK, _built_module3.mjs OK.
- Unit (`node test3.mjs`, demo99-unit.log): **1853 passed, 0 failed, exit 0** =
  baseline 1814 + 39 new pale checks — green on the FIRST run, no corrections
  needed. Re-verified on the committed tree (commit.out): **1853 passed, 0 failed**.

## Test-stage corrections during BUILD

- **None.** The unit suite was green on the first run (1853/0); no earlier
  section's pin conflicted with this design, and no test or game code was
  adjusted after the initial build.

## Commit + push

- Build/unit logs were copied to this evidence dir, then removed from the tree
  before staging, so **one clean build commit, no cleanup commit**:
  **`e334234c2761bbe49d136b9f175b6b78e14b6fc5`** —
  "demo99: THE PALE (monster stream) — build, unit 1853/0"
  — 1228 files, **all under `builds/demo99/`** (staged_outside=0; commit-scope
  re-check in verify.out: 0 files outside).
- Push: `bd6e447..e334234 exo -> exo`, exit 0, never forced.
- Final state: HEAD == ls-remote == `e334234c2761bbe49d136b9f175b6b78e14b6fc5`,
  tracked-dirty **0**. (Pre-existing untracked items on the hub — builds/demo28,
  demo74, demo75, demo76, hub-verify-ee1080-readonly.sh — were present before
  this build, untouched, not swept in.)

## Deviations

- **None from the design.** Every design number landed exactly as specified
  in the EE 1524 design (kind `pale`, Halycon Vector only, hp 2, hunter only,
  solitary, [spit,lunge,guard], stages [6,18] Dusted/Shaled/Bared, base 6,
  no MONSTER_ACCEL entry, phase≠2 visibility via one added monsterVisible
  branch, spit range 11 with the `_fightTick` ternary untouched, paleRises %4,
  scar-only drops naming Halycon Vector, cap-counted, mesh per design §4
  view numbers: body 0x12100c, scale (1.35, 0.55, 1.1), dust shades, eyes
  0xd8d8c8 at 1.5, hurt 175/950, morph 148/610, no PointLight).
- Rulings preserved: Lance unruled/dormant, token (n)/(o) draft behaviour,
  $6 via Gumroad only — none touched. No new verbs, physics, gravity coupling,
  flee behaviour, visibility mechanism, or drop system; no existing kind's
  numbers changed.

## Explicit confirmations

- **No staging, no stamp** (NF_SHIP_EE:1522 stands exactly once, unchanged),
  **no awsbox contact, no Jenkins trigger, no e2e run** (TEST stage runs e2e via
  Jenkins only). **demo98 untouched** (sha256 re-verified identical after build).
- Next tick per the loop: TEST — dispatch e2e through the ranch Jenkins
  Nova Fox e2e job parameterized by demo99 / commit e334234, then MERGE-READY.

## Files in this directory

RESULT.md (this file); hub-precheck.sh / precheck.out (preconditions);
hub-recon.sh / recon.out, hub-recon2.sh / recon2.out, hub-recon3.sh / recon3.out,
hub-recon4.sh / recon4.out, hub-recon5.sh / recon5.out (code recon);
hub-build.sh / build.out (copy + world/game3/import edits + syntax);
hub-tests.sh / tests-add.out (test section, 39 checks);
hub-test.sh / test.out and demo99-build.log / demo99-unit.log
(hub logs, green run 1853/0); hub-commit.sh / commit.out (commit/push/re-verify);
hub-verify.sh / verify.out (commit scope + line deltas + final state);
run-one.sh (runner).
