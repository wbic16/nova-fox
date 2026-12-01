# BUILD EE 1536 (re-dispatch) — THE PILLAR (monster stream) — demo100 — RESULT2

Builder executed hub-side on aletheia-core only (`~/nf-repo`, wbic16/nova-fox@exo),
via fleet-ssh.sh + scp'd scripts invoked by bare path. Item designed at EE 1535
(~/workspace/nova-fox-restructure/design-ee1535-monster/RESULT.md; DEV-LOOP-LOG EE 1535 DESIGN entry).
First attempt (RESULT.md) stopped at preconditions because exo moved; this re-dispatch
re-grounded on the new head first.

**Verdict: BUILD GREEN — Step 1 passed, demo100 built, unit fully green on first run,
committed and pushed. Producer discipline held: no stamp, no staging, no awsbox contact,
no Jenkins trigger, no e2e, no PR merge, no force-push.**

## Step 1 — Re-ground (reground2.out)

- Before: hub HEAD `ffa651fbcdaa98fec6abb36f869513a3a2e6fb33`, tracked-dirty 0, branch exo.
  Fetch exit 0; origin/exo == ls-remote == `0e48400902ca24066a3734a2876c165d091dbf56` (the brief's new expected head).
- The 4 commits ffa651f..0e48400: `d8a81dd` F-GROK-12 harness (PR #9), `af47254` F-GAME-10
  #nfconsole div (PR #10), merges `9dc2d84` (#9 g12-harness) and `0e48400` (#10 g15-console-div).
- **Net diff ffa651f..0e48400 (git diff --stat / --name-status): 7 files, ALL under
  `builds/demo69/`** — assets/1273/manifest.json, assets/1273/nova-fox.phext,
  assets/1273/nova-fox.phext.gz, cdp_test3.mjs, index.html, lite.html, page3.html
  (13 insertions, 10 deletions). Per-commit stats agree: d8a81dd touches only
  demo69/cdp_test3.mjs; af47254 touches only the 6 demo69 files above. (The merge
  commits' `diff-tree -m` listings in reground2.out show first-parent noise against
  their side branches; the net two-dot diff is the authoritative file list.)
- **KEY QUESTION — demo99 byte-unchanged: YES.** `git diff ffa651f..0e48400 -- builds/demo99/`
  = 0 lines. Blob hashes identical at both heads for builds/demo99/world.js
  (34da597a…), game3.js (7e11696d…), test3.mjs (3f8f6f94…), index.html (35197eb7…),
  build3.py (f89b3231…). The PILLAR design's hot files are unaffected.
- Fast-forward: `git merge --ff-only origin/exo` exit 0 (ffa651f..0e48400, demo69 files only).
  After: HEAD == origin/exo == ls-remote == `0e48400902ca24066a3734a2876c165d091dbf56`,
  tracked-dirty 0, demo100 absent, REBASE-NEEDED total 0 across all 5 top-level *.md,
  demo99 index.html sha256 `b21f58f51f1e7133c52acfebb29341280b750cca23b0f091e3a931f5c9cd60bd`
  with exactly 1× NF_SHIP_EE:1532. Hub EE formula read 1536.

## Step 2 — Build (build2.out, tests2.out, test2.out)

Fresh demo100 = `cp -a builds/demo99 builds/demo100` on the hub at head 0e48400.
Hand-edits in world.js, game3.js, test3.mjs ONLY; build3.py byte-identical to demo99's (verified).

- **world.js** (4867 → 4881 lines, +14) — exactly per EE 1535 design:
  FIGHT_STAGE_TICKS pillar **[10,20]**; FIGHT_STAGE_NAMES **[Flagged, Posted, Pillared]**;
  MONSTER_ACTIONS **[guard, lunge, spit]** (stratum permutation reused);
  FIGHT_ACTION_BASE_TICKS pillar **6**; **NO MONSTER_ACCEL entry** (build-asserted);
  `pillarRises` after paleRises (`hash(seed|pillar|sx,sy) % 4 === 0`); riseKind chain gains
  the Ni-Knight pillar branch **placed BEFORE the bracehold branch** (ordering consequence
  in the branch comment); spawnMonster hp **3**, role **"stalker"** always; **solitary**
  (no pack list, no `_noteSeen` either way — build-asserted); generic hunt lists +
  `_realmSurfaceCount` (cap-counted) gain pillar; monsterVisible pillar branch beside pale
  (**phase≠2**); naming ternaries ×3 + strikeMonster scar list/ternary gain pillar
  (carried scar names **Ni-Knight**); `_fightTick` spit ternary **NOT extended** (spit 11).
- **game3.js** (13367 → 13400 lines, +33): hurt branch after pale (tone **158** sawtooth
  peak 0.17 decay 0.2 slide **−75**, noise peak 0.21 decay 0.2 freq **860** highpass);
  morph ternaries pillar **118 / 490** (between thicket's 112/460 and withe's 128/520);
  eye ternary pillar **0xf0c860 at 1.2**; buildMonsterMesh pillar branch after pale —
  body **0x0e1016**, scale **(0.8, 1.45, 0.8)**, body y 1.05, capital slab
  BoxGeometry(1.0, 0.18, 1.0) at y 1.82 in flag-brick shades [0x2f2a20 + 0x383126/0x272219/0x40382a accents],
  low plinth BoxGeometry(1.1, 0.16, 1.1) at y 0.08 (smaller than bracehold's 1.7×0.22×1.5),
  eyes high under the capital per the branch comment, **no PointLight**;
  MONSTER_INTROS pillar entry (design §4 epithet verbatim) + introKindKey branch;
  rift-carry view lists ×2 gain pillar.
- **test3.mjs** (11626 → 11875 lines, +249): import `pillarRises`; new `== THE PILLAR ==`
  section patterned on pale/reach with **43 checks** named `pillar:` — rise determinism +
  1-in-4 density, **rise-chain ordering pins** (source index pillarRises < braceholdRises;
  hash-grid effective rates: Ni-Knight bracehold 3/16 band, Logos bracehold 1/4 band;
  live-chain braceholds satisfy !pillar && bracehold), Ni-Knight-only spawning (none in
  Logos/Nova/Willow; Logos braceholds still rise), cap-counted incl. full-realm cap,
  hp 3 / stalker-only, sword ×3 / Lance ×2, tables [10,20] Flagged/Posted/Pillared,
  actions [guard,lunge,spit] base 6 (intervals 6/…/4), first action guard, morph Pillared
  at 20, NO MONSTER_ACCEL entry, spit ternary NOT extended + spit reaches 11 not 12,
  solitary both directions + kin, guard glance shared rule incl. rear strike, stalker
  normal pace (stratum/reach lane gx 11), snare standard factor (gx 18), flute does not
  skip it, phase≠2 visibility, carriable + nativeRealmId kept, scar-only death + carried
  scar names Ni-Knight, intro card pin, mesh tall-narrow/capital/plinth/no-PointLight pin.

## Build + unit evidence (test2.out; demo100-build.log / demo100-unit.log in this dir)

- `python3 build3.py --lite` exit 0 — **narration: 35 beats embedded** ✔ (NOT degraded);
  intro film NOT EMBEDDED (expected, EE 1232); index.html (Full) 6,276,951 bytes module-reported.
- demo100 index.html on disk: **6,280,784 bytes**, sha256
  `8941428b72735f8a70f60e0b1bb8883dd82da827eed3dc50f9fb48fa7cac7fe5`,
  exactly **1× valued NF_SHIP_EE:1532** — stamp unchanged, producer did not stamp.
- `node --check` clean: world.js, game3.js, test3.mjs, _built_module3.mjs.
- Unit (`node test3.mjs`): **1896 passed, 0 failed, exit 0** = baseline 1853 + 43 new pillar
  checks — green on the FIRST run, no corrections. Re-verified on the committed tree
  (commit2.out): **1896 passed, 0 failed**.
- `diff -rq demo99 demo100` differs in exactly: world.js, game3.js, test3.mjs +
  regenerated outputs (_built_module3.mjs, index.html, lite.html, assets/1532/manifest.json,
  assets/1532/nova-fox.phext, assets/1532/nova-fox.phext.gz).

## Commit + push (commit2.out)

- Build/unit logs copied to this evidence dir, then removed from the tree before staging:
  one clean build commit **`0cc9027b9e1162e278384f63aa605745214ad86e`** —
  "demo100: THE PILLAR (monster stream) — build, unit 1896/0" — 1281 files,
  all under `builds/demo100/` (staged_outside=0; commit-scope re-check 0 files outside).
- Push: `0e48400..0cc9027 exo -> exo`, exit 0, never forced.
- Final state: HEAD == origin/exo == ls-remote == `0cc9027b9e1162e278384f63aa605745214ad86e`,
  tracked-dirty **0**. demo99 untouched (index.html sha256 b21f58f5… re-verified after build+commit).

## Deviations

- **None from the design.** Every EE 1535 number landed as specified. The only change from
  the original EE 1536 brief is the Step 1 re-grounding itself: hub HEAD fast-forwarded
  ffa651f → 0e48400 after proving demo99 byte-unchanged, per this re-dispatch's instructions.
- Rulings preserved: Lance unruled/dormant, token (n)/(o) draft behaviour, $6 via Gumroad only.
- Next stage per the loop: TEST (unit already green here as builder evidence; e2e via ranch
  Jenkins only, parameterized by demo100 / commit 0cc9027), then MERGE-READY.

## Files in this directory

RESULT.md (first attempt, preserved); RESULT2.md (this file);
hub-reground2.sh / reground2.out (Step 1 diff + ff evidence);
hub-recon2.sh / recon2.out, hub-recon3.sh / recon3.out (demo99 code recon);
hub-build2.sh / build2.out (copy + world/game3/import edits + syntax);
hub-tests2.sh / tests2.out (test section, 43 checks);
hub-test2.sh / test2.out + demo100-build.log / demo100-unit.log (build + green unit run);
hub-commit2.sh / commit2.out (commit/push/re-verify);
hub-precheck.sh / precheck.out, hub-recon-stop.sh / recon-stop.out (first attempt);
run-one.sh (runner).
