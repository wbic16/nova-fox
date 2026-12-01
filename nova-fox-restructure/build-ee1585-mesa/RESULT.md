# BUILD EE 1585 — THE MESA (monster stream) — demo116 — DONE, unit green, pushed

Evidence class: hub-side execution on aletheia-core (~/nf-repo), read-back verified. Scripts + outputs in this dir: precheck.sh/.out, recon2/3/5.out, build1.out (baseline + degradation probe), build2.out (edits + build), build3.out (first unit run), diag.sh, fix1.sh/.out (fixes + green unit), verify-commit.out (demo114 hashes, diff, commit, push).

## Prechecks — ALL PASS (no abort)
- Fetch exit 0. HEAD == origin/exo == ls-remote == `dd3e97fdecd70805c20e58300d44e32f2e58b694` ("demo114: stamp NF_SHIP_EE:1581") — head unmoved, no re-grounding needed.
- REBASE-NEEDED total **0** across top-level *.md in ~/nf-repo.
- demo116 absent on exo head and on disk before the build.
- demo114 index.html sha256 `3113f6d451500a9a80e508532f670906ee46c2acbd7e9362d81d8ef3d56d056e`, 6,442,966 B, exactly 1× NF_SHIP_EE:1581. Tracked-dirty 0.

## Build — fresh demo116 = cp -a of builds/demo114, hub-side
Implemented THE MESA exactly per DEV-LOOP-LOG EE 1584 + design-ee1584-monster/RESULT.md §5:
- **world.js** (4940 → 4953 lines, 14 asserted edits): FIGHT_STAGE_TICKS mesa [8,18]; FIGHT_STAGE_NAMES [Sanded, Stepped, Tabled]; MONSTER_ACTIONS [guard,lunge,spit] (stratum/pillar reuse); FIGHT_ACTION_BASE_TICKS mesa 6; NO MONSTER_ACCEL entry; `mesaRises` (`hash(seed|mesa|sx,sy) %4===0`) after pillarRises; riseKind chain — new `realmId === "logos" && mesaRises` branch placed after pillar and **before the bracehold branch** (Logos bracehold effective 3/16, Ni-Knight unchanged at its pillar-set 3/16); hp chain mesa 2; role chain mesa hunter only; shared kind lists L1784/L1797/L1830/L1982(negated)/L2013/L2301 + _realmSurfaceCount L2243 gain mesa; scar ternary (outer list + inner name) gains mesa → Logos Prime; guard/strike/morph log-name ternaries gain mesa; _fightTick spit ternary extended with mesa (range 9); monsterVisible **untouched** (phase 0 only, no new branch); no pack list / no _noteSeen (solitary).
- **game3.js** (13597 → 13622 lines, 9 asserted edits): mesh branch after pillar — body 0x120e08, scale (1.5,0.6,1.3), y 0.62, cap slabs BoxGeometry(1.6,0.16,1.4) in gold shades [0x9a7a44,0x8a6a38,0xa8894f,0x7a5c30], no PointLight; eye ternary mesa 0xd9a441 @1.4; hurt branch after pillar tone 132 / noise 560; morph ternaries tone 136 / noise 550; MONSTER_INTROS mesa entry with the §5 epithet verbatim; introKindKey returns "mesa"; both rift-carry view lists gain mesa.
- **test3.mjs** (12101 → 12355 lines): import gains mesaRises; new per-kind `mesa:` section (45 checks) patterned on the pillar section — rise hash/rate, Logos rise-chain ordering pin (mesa before bracehold; Logos bracehold effective 3/16; Ni-Knight bracehold unchanged 3/16), live-scroll placement, cap counting + cap-full, hp 2 / hunter, sword ×2, Lance ×1, fight tables/intervals, no-accel pin, spit-ternary-extended pin, no-monsterVisible-branch pin, first action guard, morph Tabled at 18, spit reaches 9 not 10, solitary both directions + _noteSeen pins, guard glance (incl. rear), hunter pace + snare standard factor, flute not deaf, phase-0-only visibility, rift carry + scar naming Logos Prime, intro/mesh/sound source pins.
- **build3.py untouched** — byte-identical to demo114 (sha256 `874cfcc8457768e470e3afff7019ff78d8953c1bc849db2757b028850952ff3c` both).

## Build log / narration check — NOT degraded
Pre-edit probe in demo116 reproduced demo114's index byte-identically (sha 3113f6d4…). Post-edit `python3 build3.py` exit 0: "narration: 38 beats embedded, 28 in manifest, 10 banter takes hooked" — the EE 969 degradation (0 beats) did NOT occur; "intro film: NOT EMBEDDED — video dropped per Play 1, EE1232" is the lineage's normal state, identical in the probe. No restore needed.

## Unit — FULLY GREEN
- Baseline (demo114, hub-side, this tick): **1980 passed, 0 failed**.
- First demo116 run: 2019 passed / 6 failed — all 6 diagnosed, none absorbed (see Deviations).
- Final demo116 run: **2025 passed, 0 failed**, exit 0 (1980 baseline + 45 new mesa checks). `node --check` clean on world.js / game3.js / test3.mjs.

## Deviations (named, none silent)
1. **Four pre-existing spit-ternary pins re-pinned** (bloom/reach/pale/pillar sections of test3.mjs): they asserted the exact pre-mesa ternary string; the design mandates extending that ternary with mesa (reach precedent), so the pins were updated to the new exact string and their labels now name mesa in the range-9 set. No assertion weakened — bloom/pale/pillar still pin that their own kind is absent and their spit stays 11 (verified behaviorally in their sections, all green).
2. **Mesa live-scroll checks use realm seed `"logos-prime"`**, not `"logos"`: Logos's realm id is `logos` but its seed is `logos-prime` (world.js REALMS L90; the bracehold section's own precedent). My first-pass checks used the id as seed and failed; corrected to the seed, both pass. The game code itself was correct throughout (it reads r.seed).
3. Cap-slab rendering: the four gold shades are rendered as four stacked cap slabs of the specified 1.6×0.16×1.4 geometry (pillar-capital precedent), rather than one slab with four materials — same specified geometry/colors, layered-step read.

## Index / stamp / demo114 integrity
- demo116 index.html: sha256 `f0fbb2239902cbf01387bb4383229ce3d8a5f737a268876493a7a091c9e8b9fd`, 6,446,350 bytes, exactly **1× NF_SHIP_EE:1581** (stamp UNCHANGED — producer never stamps).
- demo114 untouched: index/world/game3/test/build3 hashes all identical to the precheck values; `diff -rq` demo114 vs demo116 shows only world.js, game3.js, test3.mjs, _built_module3.mjs, index.html differ.

## Commit + push
- Commit `e80a801fff42f893792ab9974c368d66479e51d4` — "demo116: THE MESA (monster stream) — build, unit 2025/0"; 1452 files, **all under builds/demo116/, 0 files outside**.
- Push to exo exit 0 (dd3e97f..e80a801, never force). Final HEAD == origin/exo == ls-remote == `e80a801fff42f893792ab9974c368d66479e51d4`; tracked-dirty 0.

## Forbidden actions — none taken
No awsbox staging, no stamp change, no Jenkins trigger, no e2e run (TEST stage's job), no PR merge, no edit to demo114 or any staged/live tree, no force-push.

**Next stage: TEST** — unit is green at the BUILD stage's own check; the loop's TEST tick runs the full gates (incl. Jenkins e2e) against demo116 @ e80a801.
