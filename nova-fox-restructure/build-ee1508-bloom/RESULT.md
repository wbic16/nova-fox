# BUILD EE 1508 — THE BLOOM (monster stream) — demo97 — RESULT

Builder executed hub-side on aletheia-core only (`~/nf-repo`, wbic16/nova-fox@exo),
via fleet-ssh.sh + scp'd scripts invoked by bare path. Item designed at EE 1507.
**Verdict: BUILD GREEN — demo97 built, unit fully green, committed and pushed.
Producer discipline held: no stamp, no staging, no awsbox contact, no Jenkins
trigger, no e2e, no merge.**

## Preconditions verified (hub-side, before any edit — precheck.out)

- HEAD == origin/exo == ls-remote == `8d9d5c83f01fc7a1cba50145daabe3e933083058`
  (demo96 stamp EE 1504), branch `exo`, tracked-dirty **0**, fetch exit 0. ✔
- REBASE-NEEDED: grep across all 5 top-level `*.md` in ~/nf-repo — total **0**. ✔
- `builds/demo97` **absent** before the build. ✔
- demo96 `index.html` sha256 =
  `b31309356c57a4366b4fc6b2ffba49bd3e6d35d284066bac2e321983536ae6ba`,
  exactly **1× NF_SHIP_EE:1504**. ✔
- demo96 never edited: copied `cp -a builds/demo96 builds/demo97`; all edits in
  demo97. Post-build re-hash confirms demo96 index.html sha unchanged
  (test.out, test2.out, commit.out, verify.out).

## What was built per file (hand-edits: world.js, game3.js, test3.mjs ONLY; build3.py untouched)

- **`world.js`** — exactly per the EE 1507 design:
  - Fight tables: FIGHT_STAGE_TICKS bloom **[9, 22]**; FIGHT_STAGE_NAMES
    **[Budded, Bloomed, Overblown]**; MONSTER_ACTIONS **[spit, lunge, guard]**
    (the last unused brace-free permutation, guard last); FIGHT_ACTION_BASE_TICKS
    bloom **6**.
  - **NO MONSTER_ACCEL entry** (asserted in the build script) — accel default **1.0**.
  - Spawn: `bloomRises` beside witheRises —
    `kernels.hash(\`${seed}|bloom|${sx},${sy}\`) % 4 === 0` (1-in-4); riseKind chain
    in `_createScroll` gains the Orchid Flow branch (`realmId === "orchid"`),
    placed after the withe branch; local hunt rise unchanged (surface only).
  - spawnMonster: hp **3**; role **"hunter"** always (never stalker).
  - **SOLITARY** (withe precedent, build-asserted): bloom added to NO pack list —
    strike-share outer/recipient lists untouched, `_noteSeen` recipient lists
    untouched, NO `_noteSeen` call-site for bloom.
  - Generic hunt lists (withe precedent): bloom added to the reengage-hysteresis,
    engage, disengage-check, local-rise guard (negative list), reaper,
    `_realmSurfaceCount` (cap-counted), and login-guard lists.
  - `_fightTick` spit range ternary **NOT extended** (asserted unchanged) —
    spit range **11** standard; range 9 stays husk+withe's.
  - monsterVisible: one new branch on the husk/bracehold pattern —
    `if (m.kind === "bloom") return m.phase !== 2;` (visible phase≠2).
  - Naming ternaries (braces / struck / morph dark-thing chains ×3) name "bloom";
    strikeMonster scar kind list gains `bloom` + the scar inner ternary names
    "bloom", so a carried bloom killed abroad names **Orchid Flow** in its scar line.
  - Snare: no branch (normal — generic snared pace ×0.5; only the husk is deaf).
    Carriable by default (carryMonster excludes only wisp/guardian).
- **`game3.js`** — MONSTER_INTROS `bloom` ("THE BLOOM", spit-first/full-range/
  closing-guard epithet) + `introKindKey` branch; buildMonsterMesh bloom branch —
  dark body opened into broad petal planes (six petal planes around the body,
  petal shades), shared eye pair recolored 0xf0b8d8 / flare 1.45 sitting at the
  throat of the bloom, **NO PointLight of its own**; monsterHurt bloom branch
  (petal-tear/sigh) + monsterMorph kind values (144 / 580);
  rift-carry view lists (computeCarried / crossThroughRift, ×2) include bloom.
- **`test3.mjs`** — import `bloomRises`; new per-kind `== THE BLOOM ==` section
  patterned on the withe section with **39 checks** named `bloom:` pinning every
  design number: rise determinism + 1-in-4 density, Orchid-Flow-only scroll
  spawning (none in Nova/Best Willow), cap-counted incl. full-realm cap, hp 3 /
  hunter-only, sword ×3 / Lance ×2, tables [9,22] Budded/Bloomed/Overblown,
  actions [spit, lunge, guard] base 6 (intervals 6/…/4), first action spit,
  morph Overblown at 22, NO MONSTER_ACCEL entry (default 1.0), spit-range
  ternary unextended + spit reaches 11 not 12, solitary in both directions
  (strike-share + _noteSeen + kin), guard glance shared rule incl. rear strike,
  hunter normal pace (thicket lane gx 18), snare standard factor (gx 24),
  flute body does not skip it, phase≠2 visibility (shown 0 and 1, hidden 2),
  carriable + nativeRealmId kept, scar-only death + carried scar names
  Orchid Flow, intro card pin, mesh petal-planes branch with no PointLight.
- Regenerated via `python3 build3.py --lite` (build3.py untouched): index.html /
  lite.html / _built_module3.mjs / assets/1504. `diff -rq demo96 demo97` differs
  in exactly: world.js, game3.js, test3.mjs + those regenerated outputs
  (verify.out).

## Build + unit evidence

- Build log (demo97-build.log): exit 0 —
  `narration: 35 beats embedded, 25 in manifest, 10 banter takes hooked as JOY-###`
  ✔ (NOT degraded); `intro film: NOT EMBEDDED` (expected, EE 1232);
  `index.html (Full): 6266502 bytes`.
- demo97 `index.html` on disk: **6,270,275 bytes**, sha256
  `3dc89b0e9730ee6bb828c77d1ab2c3cfd9d07e18d8c23bf335f72aa794c7bb65`,
  exactly **1× NF_SHIP_EE:1504** — stamp unchanged, producer did not stamp. ✔
- `node --check`: world.js OK, game3.js OK, test3.mjs OK, _built_module3.mjs OK.
- Unit (`node test3.mjs`, demo97-unit.log): **1775 passed, 0 failed, exit 0** =
  baseline 1736 + 39 new bloom checks. Re-verified on the committed tree
  (commit.out): **1775 passed, 0 failed**.

## Test-stage correction during BUILD (recorded, not absorbed)

- First unit run was **1774 passed, 1 failed**: `bloom: blooms rise in Orchid
  Flow scrolls blooms=0` (test.out). Root cause was the TEST, not the build:
  Orchid density is 0.005 (sparse) and the realm cap holds the sweep total at
  32 — a hub probe (hub-probe.sh → probe.out) showed 6×6 → 0 blooms,
  8×8 → 5 blooms, first bloom-rising scroll at (6,0), outside a 6×6 sweep,
  with `bloomRises` true for that scroll. The test sweep was widened 6×6 → 8×8
  (hub-fix-test.sh → fix-test.out), with the reason commented in the test;
  no game code changed. Re-run: **1775/0** (test2.out).

## Commit + push

- Build/unit logs were copied to this evidence dir, then removed from the tree
  before staging, so **one clean build commit, no cleanup commit**:
  **`fc375adfa727bdd46235267ff1457fbcfce8b704`** —
  "demo97: THE BLOOM (monster stream) — build, unit 1775/0"
  — 1122 files, **all under `builds/demo97/`** (staged_outside=0; commit-scope
  re-check in verify.out: 0 files outside).
- Push: `8d9d5c8..fc375ad exo -> exo`, exit 0, never forced.
- Final state: HEAD == ls-remote == `fc375adfa727bdd46235267ff1457fbcfce8b704`,
  tracked-dirty **0**. (Pre-existing untracked items on the hub — builds/demo28,
  demo74, demo75, demo76, hub-verify-ee1080-readonly.sh — were present before
  this build, untouched, not swept in.)

## Deviations

- **None from the design.** The only correction was the test-sweep width above
  (test harness geometry, not a design number).
- Rulings preserved: Lance unruled/dormant, token (n)/(o) draft behaviour,
  $6 via Gumroad only — none touched. No new verbs, physics, gravity coupling,
  flee behaviour, or drop system; no existing kind's numbers changed; the
  `_fightTick` range ternary is byte-identical to demo96.

## Explicit confirmations

- **No staging, no stamp** (NF_SHIP_EE:1504 stands exactly once, unchanged),
  **no awsbox contact, no Jenkins trigger, no e2e run** (TEST stage runs e2e via
  Jenkins only). **demo96 untouched** (sha256 re-verified identical after build).

## Files in this directory

RESULT.md (this file); hub-precheck.sh / precheck.out (preconditions);
hub-recon.sh / recon.out, hub-recon2.sh / recon2.out, hub-recon3.sh / recon3.out
(code recon); hub-build.sh / build.out (copy + world/game3/import edits +
syntax); hub-tests.sh / tests-add.out (test section, 39 checks);
hub-probe.sh / probe.out (sparse-density probe); hub-fix-test.sh / fix-test.out
(8×8 sweep correction); hub-test.sh / test.out (first run 1774/1) and
test2.out (regeneration + green run 1775/0); demo97-build.log, demo97-unit.log
(hub logs, green run); hub-commit.sh / commit.out (commit/push/re-verify);
hub-verify.sh / verify.out (commit scope + tree diff); run-one.sh (runner).

**Next stage: TEST** — unit already green at build; e2e via Jenkins only
(nova-fox-e2e, parameterized by demo97 / fc375ad), per the loop.
