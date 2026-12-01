# BUILD EE 1498 — THE WITHE (monster stream) — demo96 — RESULT

Builder executed hub-side on aletheia-core only (`~/nf-repo`, wbic16/nova-fox@exo),
via fleet-ssh.sh + stdin-fed scripts. Item designed at EE 1497, chosen EE 1496.
**Verdict: BUILD GREEN — demo96 built, unit fully green, committed and pushed.
Producer discipline held: no stamp, no staging, no awsbox contact, no Jenkins
trigger, no e2e, no merge.**

## Preconditions verified (hub-side, before any edit — precheck.out)

- HEAD == origin/exo == ls-remote == `22f0e0ac5a1eb22bbf8cf9b61c479067d8c43461`
  (EE 1494 stamp, demo95 lineage), branch `exo`, tracked-dirty **0**, fetch exit 0. ✔
- REBASE-NEEDED: grep across all 5 top-level `*.md` in ~/nf-repo — total **0**. ✔
- `builds/demo96` **absent** before the build. ✔
- demo95 `index.html` sha256 =
  `4e5a596c6ca51efc95f2cc78a38ace967e4263882216de310575a137d085a168`,
  exactly **1× NF_SHIP_EE:1494**. ✔
- demo95 never edited: copied `cp -a builds/demo95 builds/demo96`; all edits in
  demo96. Post-build re-hash confirms demo95 index.html sha unchanged (verify in
  commit.out).

## What was built per file (hand-edits: world.js, game3.js, test3.mjs ONLY; build3.py untouched)

- **`world.js`** — exactly per the EE 1497 design:
  - Fight tables: FIGHT_STAGE_TICKS withe **[7, 18]**; FIGHT_STAGE_NAMES
    **[Hung, Loosed, Fallen]**; MONSTER_ACTIONS **[lunge, guard, spit]** (the only
    unused lunge-led generic permutation); FIGHT_ACTION_BASE_TICKS withe **6**.
  - MONSTER_ACCEL: added `withe: 2.0` (the flicker's spool value; NO burst/stop
    clock, no hunt-tick flicker branch).
  - Spawn: `witheRises` beside thicketRises —
    `kernels.hash(\`${seed}|withe|${sx},${sy}\`) % 4 === 0` (1-in-4); riseKind chain
    in `_createScroll` gains the Best Willow branch (`realmId === "willow"`),
    placed after the thicket branch; local hunt rise unchanged (surface only).
  - spawnMonster: hp **3**; role **"hunter"** always (never stalker).
  - **SOLITARY** (stratum precedent): withe added to NO pack list — strike-share
    outer/recipient lists untouched, `_noteSeen` recipient list untouched, NO
    `_noteSeen` call-site for withe (asserted in the build script).
  - Generic hunt lists (stratum precedent): withe added to the reengage-hysteresis,
    engage, disengage-check, local-rise guard (negative list), reaper,
    `_realmSurfaceCount` (cap-counted), and login-guard lists.
  - `_fightTick` spit range: ternary extended to
    `(m.kind === "husk" || m.kind === "withe") ? 9 : 11` — spit range **9**.
  - Naming ternaries (braces / struck / morph dark-thing chains ×3) name "withe";
    strikeMonster scar kind list gains `withe` + the scar inner ternary names
    "withe", so a carried withe killed abroad names **Best Willow** in its scar line.
  - Snare: no branch (normal — generic snared pace ×0.5; only the husk is deaf).
    Visibility: no branch (phase 0 only, surface default). Carriable by default
    (carryMonster excludes only wisp/guardian).
- **`game3.js`** — MONSTER_INTROS `withe` ("THE WITHE", lunge-first/short-spit
  epithet) + `introKindKey` branch; buildMonsterMesh withe branch — dark body
  drawn into six long hanging strand boxes (willow-withe shades, varying lengths),
  shared eye pair recolored 0xb8c8a0 / flare 1.3 sitting low in the strands,
  **NO PointLight of its own**; monsterHurt withe branch (strand-snap/sigh,
  following the thicket precedent) + monsterMorph kind values (128 / 520);
  rift-carry view lists (computeCarried / crossThroughRift, ×2) include withe.
- **`test3.mjs`** — import `witheRises`; new per-kind `== THE WITHE ==` section
  patterned on the stratum (solitary) section with **39 checks** named `withe:`
  pinning every design number: rise determinism + 1-in-4 density, Best-Willow-only
  scroll spawning (none in Nova/Elven), cap-counted incl. full-realm cap, hp 3 /
  hunter-only, sword ×3 / Lance ×2, tables [7,18] Hung/Loosed/Fallen,
  actions [lunge, guard, spit] base 6 (intervals 6/…/4), first action lunge,
  morph Fallen at 18, MONSTER_ACCEL 2.0 + no burst clock, spit reaches 9 not 10,
  solitary in both directions (strike-share + _noteSeen + kin), guard glance
  shared rule incl. rear strike, hunter normal pace (thicket lane gx 18),
  snare standard factor (gx 24), flute body does not skip it, phase-0-only
  visibility, carriable + nativeRealmId kept, scar-only death + carried scar
  names Best Willow, intro card pin, mesh strand branch with no PointLight.
- Regenerated via `python3 build3.py --lite` (build3.py untouched): index.html /
  lite.html / _built_module3.mjs / assets/1494. `diff -rq demo95 demo96` differs
  in exactly: world.js, game3.js, test3.mjs + those regenerated outputs.

## Build + unit evidence

- Build log (demo96-build.log): exit 0 —
  `narration: 35 beats embedded, 25 in manifest, 10 banter takes hooked as JOY-###`
  ✔ (NOT degraded); `intro film: NOT EMBEDDED` (expected, EE 1232);
  `index.html (Full): 6263236 bytes`.
- demo96 `index.html` on disk: **6,266,989 bytes**, sha256
  `09fd4595155197a08b4731da5a198eed8b2a5af1ed904a8447085f387c908e46`,
  exactly **1× NF_SHIP_EE:1494** — stamp unchanged, producer did not stamp. ✔
- `node --check`: world.js OK, game3.js OK, test3.mjs OK, _built_module3.mjs OK.
- Unit (`node test3.mjs`, demo96-unit.log): **1736 passed, 0 failed, exit 0** =
  baseline 1697 + 39 new withe checks. Re-verified on the committed tree
  (commit.out): **1736 passed, 0 failed**.

## Commit + push

- Build/unit logs were copied to this evidence dir, then removed from the tree
  before staging (precedent trees carry no logs), so **one build commit, no
  cleanup commit needed**:
  **`2534bfef98af0fa06649786043af8390b479f1fe`** —
  "demo96: THE WITHE (monster stream) — build, unit 1736/0"
  — 1069 files, **all under `builds/demo96/`** (staged_outside=0; commit-scope
  re-check in verify.out: 0 files outside).
- Push: `22f0e0a..2534bfe exo -> exo`, exit 0, never forced.
- Final state: HEAD == ls-remote == `2534bfef98af0fa06649786043af8390b479f1fe`,
  tracked-dirty **0**. (Pre-existing untracked items on the hub — builds/demo28,
  demo74, demo75, demo76, hub-verify-ee1080-readonly.sh — were present before this
  build, untouched, not swept in.)

## Deviations

- **None** from the design. Every count-asserted edit applied on the first pass;
  the first full unit run was already 1736/0 (no test corrections).
- Rulings preserved: Lance unruled/dormant, token (n)/(o) draft behaviour,
  $6 via Gumroad only — none touched. No new verbs, physics, gravity coupling,
  flee behaviour, or drop system; no existing kind's numbers changed.

## Explicit confirmations

- **No staging, no stamp** (NF_SHIP_EE:1494 stands exactly once, unchanged),
  **no awsbox contact, no Jenkins trigger, no e2e run** (TEST stage runs e2e via
  Jenkins only). **demo95 untouched** (sha256 re-verified identical after build).

## Files in this directory

RESULT.md (this file); hub-precheck.sh / precheck.out (preconditions);
hub-recon.sh / recon.out, hub-recon2.sh / recon2.out, hub-recon3.sh / recon3.out,
hub-recon4.sh / recon4.out (code recon); hub-build.sh / build.out (copy +
world/game3/import edits + syntax); hub-tests.sh / tests-add.out (test section,
39 checks); hub-test.sh / test.out (regeneration + first unit run 1736/0);
demo96-build.log, demo96-unit.log (hub logs); hub-commit.sh / commit.out
(commit/push/re-verify); hub-verify.sh / verify.out (commit scope + tree diff).

**Next stage: TEST** — unit already green at build; e2e via Jenkins only
(nova-fox-e2e, parameterized by demo96 / 2534bfe), per the loop.
