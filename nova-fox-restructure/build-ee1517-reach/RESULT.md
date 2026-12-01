# BUILD EE 1517 — THE REACH (monster stream) — demo98 — RESULT

Builder executed hub-side on aletheia-core only (`~/nf-repo`, wbic16/nova-fox@exo),
via fleet-ssh.sh + scp'd scripts invoked by bare path. Item designed at EE 1516
(~/workspace/nova-fox-restructure/design-ee1516-monster/RESULT.md).
**Verdict: BUILD GREEN — demo98 built, unit fully green, committed and pushed.
Producer discipline held: no stamp, no staging, no awsbox contact, no Jenkins
trigger, no e2e, no merge.**

## Preconditions verified (hub-side, before any edit — precheck.out)

- HEAD == origin/exo == ls-remote == `97d43ad9e7f92dd8f9e55dd5b453d48e41289b9a`
  (demo97 stamp EE 1513), branch `exo`, tracked-dirty **0**, fetch exit 0. ✔
- REBASE-NEEDED: grep across all top-level `*.md` in ~/nf-repo — total **0**. ✔
- `builds/demo98` **absent** before the build. ✔
- demo97 `index.html` sha256 =
  `662f7fa0e98c8a11c4d6ed60f006e749fc939fd46dffc9b54eb1507627f13d8e`,
  exactly **1× NF_SHIP_EE:1513**. ✔
- Hub EE formula at precheck: **1517** (agreeing with the sequential tick
  label); at final verify it read 1518 (clock advanced during the build).
- demo97 never edited: copied `cp -a builds/demo97 builds/demo98`; all edits
  in demo98. Post-build re-hash confirms demo97 index.html sha unchanged
  (test.out, commit.out).

## What was built per file (hand-edits: world.js, game3.js, test3.mjs ONLY; build3.py untouched — verified byte-identical, verify.out)

- **`world.js`** (+29 lines vs demo97) — exactly per the EE 1516 design:
  - Fight tables: FIGHT_STAGE_TICKS reach **[7, 17]**; FIGHT_STAGE_NAMES
    **[Flat, Level, Crossed]**; MONSTER_ACTIONS **[lunge, spit, guard]**
    (reused surface/flicker permutation — the brace-free space is exhausted);
    FIGHT_ACTION_BASE_TICKS reach **5**.
  - **NO MONSTER_ACCEL entry** (asserted in the build script) — accel default **1.0**.
  - Spawn: `reachRises` beside bloomRises —
    `kernels.hash(\`${seed}|reach|${sx},${sy}\`) % 4 === 0` (1-in-4); riseKind chain
    in `_createScroll` gains the Plain View branch (`realmId === "plain"`),
    placed after the bloom branch; local hunt rise unchanged (surface only).
  - spawnMonster: hp **3**; role **"stalker"** always (never hunter — the
    stratum precedent; the cast's second stalker native, first outside Trust Fall).
  - **SOLITARY** (build-asserted): reach added to NO pack list — strike-share
    outer/recipient lists untouched, `_noteSeen` recipient lists untouched,
    NO `_noteSeen` call-site for reach.
  - Generic hunt lists (bloom precedent): reach added to the reengage-hysteresis,
    engage, disengage-check, local-rise guard (negative list), reaper,
    `_realmSurfaceCount` (cap-counted), and login-guard lists.
  - `_fightTick` spit range ternary **extended on the withe precedent**:
    `(m.kind === "husk" || m.kind === "withe" || m.kind === "reach") ? 9` —
    spit range **9**; the 10–11 band is safe footing against it.
  - monsterVisible **NOT extended** (build-asserted no reach branch) —
    visibility **phase 0** default, like a glimmer.
  - Naming ternaries (braces / struck / morph dark-thing chains ×3) name "reach";
    strikeMonster scar kind list gains `reach` + the scar inner ternary names
    "reach", so a carried reach killed abroad names **Plain View** in its scar line.
  - Snare: no branch (normal — generic snared pace ×0.5; only the husk is deaf).
    Carriable by default (carryMonster excludes only wisp/guardian).
- **`game3.js`** (+31 lines) — MONSTER_INTROS `reach` ("THE REACH", crossing /
  short-spit / never-run-straight epithet) + `introKindKey` branch;
  buildMonsterMesh reach branch patterned on bloom — dark body drawn long and
  low (scale 1.6 × 0.45 × 0.75, four low shadow slabs along its length),
  shared eye pair recolored 0xe0d0a0 / flare 1.35 sitting forward at the
  leading end, **NO PointLight of its own**; monsterHurt reach branch
  (long low tearing rush) + monsterMorph kind values (152 / 640);
  rift-carry view lists (computeCarried / crossThroughRift, ×2) include reach.
- **`test3.mjs`** (+235 lines) — import `reachRises`; new per-kind
  `== THE REACH ==` section patterned on the bloom section (stalker lane from
  the stratum section) with **39 checks** named `reach:` pinning every design
  number: rise determinism + 1-in-4 density, Plain-View-only scroll spawning
  (8×8 sweep — see correction note; none in Nova/Best Willow), cap-counted
  incl. full-realm cap, hp 3 / stalker-only, sword ×3 / Lance ×2, tables
  [7,17] Flat/Level/Crossed, actions [lunge, spit, guard] base 5 (intervals
  5/…/3), first action lunge, morph Crossed at 17, NO MONSTER_ACCEL entry
  (default 1.0), spit-range ternary extended + spit reaches 9 not 10,
  solitary in both directions (strike-share + _noteSeen + kin), guard glance
  shared rule incl. rear strike, stalker normal pace (stratum lane gx 11),
  snare standard factor (gx 18), flute body does not skip it, phase-0
  visibility (shown 0, hidden 1 and 2), carriable + nativeRealmId kept,
  scar-only death + carried scar names Plain View, intro card pin, mesh
  long-low branch with no THREE.PointLight.
- Regenerated via `python3 build3.py --lite` (build3.py untouched): index.html /
  lite.html / _built_module3.mjs / assets/1513. `diff -rq demo97 demo98` differs
  in exactly: world.js, game3.js, test3.mjs + those regenerated outputs
  (verify.out).

## Build + unit evidence

- Build log (demo98-build.log): exit 0 —
  `narration: 35 beats embedded, 25 in manifest, 10 banter takes hooked as JOY-###`
  ✔ (NOT degraded); `intro film: NOT EMBEDDED` (expected, EE 1232);
  `index.html (Full): 6269700 bytes`.
- demo98 `index.html` on disk: **6,273,493 bytes**, sha256
  `4ec8fe01eb9947e27e71af16423d3e83eb72fb8b9e5eef1a18edbc6deb2f009d`,
  exactly **1× NF_SHIP_EE:1513** — stamp unchanged, producer did not stamp. ✔
- `node --check`: world.js OK, game3.js OK, test3.mjs OK, _built_module3.mjs OK.
- Unit (`node test3.mjs`, demo98-unit.log): **1814 passed, 0 failed, exit 0** =
  baseline 1775 + 39 new reach checks. Re-verified on the committed tree
  (commit.out): **1814 passed, 0 failed**.

## Test-stage corrections during BUILD (recorded, not absorbed — both test-only, no game code changed)

- First unit run was **1812 passed, 2 failed** (test.out):
  1. `bloom: the spit-range ternary is NOT extended — range 9 stays husk+withe's`
     — the bloom section's EE 1507 pin of the unextended ternary is superseded
     by the EE 1516 design itself, which extends the ternary for reach on the
     withe precedent. The pin was rewritten to the design's fact (bloom named
     nowhere in the ternary; range 9 = husk+withe+reach; bloom's spit stays
     11 — its behavioural 11-fires/12-misses checks still pass unchanged).
  2. `reach: its mesh is a long low body with NO PointLight of its own` — the
     check's own slice window contained the mesh comment's words "NO
     PointLight of its own"; the pin now tests the construction
     (`THREE.PointLight` absent from the branch), which is the fact intended.
- Re-run after the two test-only fixes (hub-fix-test.sh → fix-test.out):
  **1814 passed, 0 failed**.

## Commit + push

- Build/unit logs were copied to this evidence dir, then removed from the tree
  before staging, so **one clean build commit, no cleanup commit**:
  **`8226b6ff3ae8f955850fbed9aacb0e010e362751`** —
  "demo98: THE REACH (monster stream) — build, unit 1814/0"
  — 1175 files, **all under `builds/demo98/`** (staged_outside=0; commit-scope
  re-check in verify.out: 0 files outside).
- Push: `97d43ad..8226b6f exo -> exo`, exit 0, never forced.
- Final state: HEAD == ls-remote == `8226b6ff3ae8f955850fbed9aacb0e010e362751`,
  tracked-dirty **0**. (Pre-existing untracked items on the hub — builds/demo28,
  demo74, demo75, demo76, hub-verify-ee1080-readonly.sh — were present before
  this build, untouched, not swept in.)

## Deviations

- **None from the design.** Every design number landed exactly as specified in
  the EE 1516 design (kind `reach`, Plain View only, hp 3, stalker only,
  solitary, [lunge,spit,guard], stages [7,17] Flat/Level/Crossed, base 5,
  no MONSTER_ACCEL entry, phase-0 visibility with monsterVisible untouched,
  spit range 9 via the extended ternary, reachRises %4, scar-only drops
  naming Plain View, cap-counted). The only corrections were the two
  test-harness items above — one a pin superseded by the design itself,
  one a wording collision in a new check; neither touched a design number
  or any game code.
- Rulings preserved: Lance unruled/dormant, token (n)/(o) draft behaviour,
  $6 via Gumroad only — none touched. No new verbs, physics, gravity coupling,
  flee behaviour, visibility mechanism, or drop system; no existing kind's
  numbers changed (the ternary extension adds reach only; bloom's own spit
  remains 11, behaviourally re-pinned).

## Explicit confirmations

- **No staging, no stamp** (NF_SHIP_EE:1513 stands exactly once, unchanged),
  **no awsbox contact, no Jenkins trigger, no e2e run** (TEST stage runs e2e via
  Jenkins only). **demo97 untouched** (sha256 re-verified identical after build).
- Next tick per the loop: TEST — dispatch e2e through the ranch Jenkins
  Nova Fox e2e job parameterized by demo98 / commit 8226b6f, then MERGE-READY.

## Files in this directory

RESULT.md (this file); hub-precheck.sh / precheck.out (preconditions);
hub-recon.sh / recon.out, hub-recon2.sh / recon2.out, hub-recon3.sh / recon3.out
(code recon); hub-build.sh / build.out (copy + world/game3/import edits +
syntax); hub-tests.sh / tests-add.out (test section, 39 checks);
hub-fix-test.sh / fix-test.out (two test-only corrections);
hub-test.sh / test.out (first run 1812/2) and demo98-build.log / demo98-unit.log
(hub logs, green run 1814/0); hub-commit.sh / commit.out (commit/push/re-verify);
hub-verify.sh / verify.out (commit scope + tree diff); run-one.sh (runner).
