# BUILD EE 1462 — THE STRATUM (monster stream) — demo92 — RESULT

## Preconditions verified (verify.out)
- Hub ~/nf-repo on aletheia-core: HEAD == origin/exo == ls-remote == b31397578673e0af4bd6ffa24adb063d79b65166 (EE 1458 stamp, demo91 lineage), branch exo, tracked dirty 0 (fetch first).
- demo92 free in ~/nf-repo; no ~/nf-* worktree builds/demo92 claim visible (checked nf-ship-ee1456, nf-a2-monster explicitly; worktree list carries no demo92).
- demo91 never edited; build copied cp -a demo91 -> demo92, all work in demo92 only.

## Design-to-code mapping (EE 1461 DESIGN, binding)
- world.js: FIGHT_STAGE_TICKS stratum [8,20]; FIGHT_STAGE_NAMES [Layered, Faulted, Sheer]; MONSTER_ACTIONS [guard, lunge, spit] (guard first); FIGHT_ACTION_BASE_TICKS stratum 6 (spit range 11 falls out of the shared range rule — guardian 12 / husk 9 / else 11, untouched). stratumRises beside undercutRises: kernels.hash(`${seed}|stratum|${sx},${sy}`) % 4 === 0; rise-kind selection in _createScroll for realm "trust" only. spawnMonster: hp 3, role "stalker" (always). Added to the generic hunt lists (reengage/engage/disengage/local-count/reaper/login-guard) and _realmSurfaceCount (counts toward REALM_SURFACE_CAP). NOT added to any pack path: strike-share lists, _noteSeen recipient list, _noteSeen hunt call sites, and the pack-search list all untouched — solitary both directions (bracehold precedent). Guard glance: shared rule untouched (rearArc exception stays bracehold-only). Snare: no change needed — snared = kind !== "husk", pace factor is the generic snared branch (standard x0.5). monsterVisible: no branch — default returns phase === 0. NO MONSTER_ACCEL entry (asserted in build; monsterAccelFor default 1.0). Strike/scar/morph log ternaries name "stratum"; carried scar names Trust Fall via the nativeRealmId scar line.
- game3.js: MONSTER_INTROS stratum ("THE STRATUM", cutoff/guard-first epithet) + introKindKey branch; buildMonsterMesh stratum branch — layered strata-slab: stacked band boxes in three slightly different shades over a slab body, shared eye pair recolored along the top band, NO PointLight of its own; monsterHurt stratum branch (dry layered crack) + monsterMorph kind values; rift-carry lists (computeCarried / crossThroughRift) include stratum (carriable in the view, per precedent).
- test3.mjs: import stratumRises; per-kind "== THE STRATUM ==" section patterned on undercut/bracehold with 37 checks named `stratum:` pinning every acceptance item: rises only in trust at the 1-in-4 hash (58/256 on trust-fall), stalker role, hp 3, stages [8,20] Layered/Faulted/Sheer, actions [guard,lunge,spit] base 6, spit reaches 11 not 12, first action is guard, morph Sheer at 20, solitary strike-share and pack memory both directions, guard glance shared rule incl. rear strike, snare standard factor, no MONSTER_ACCEL entry, realm-cap counted, scar on death + carried scar names Trust Fall, visible phase 0 only, intro card pin, flute body does not skip it.
- Regenerated via build3.py --lite (build3.py untouched): index.html / lite.html / _built_module3.mjs. Narration: 35 beats embedded (not degraded; EE 969 caution clear). Intro film NOT EMBEDDED is the shipped demo91 behavior too (dropped per Play 1, EE 1232).

## Tests (builder's own checks — TEST stage verdict is separate)
- node --check: OK on world.js, game3.js, test3.mjs, _built_module3.mjs.
- Unit hub-side in demo92: 1644 passed, 0 failed, exit 0 — fully green (demo91 baseline 1607 + 37 new stratum checks). Re-confirmed after the cleanup commit: 1644/0.
- E2E: NOT run — TEST stage runs it via Jenkins only.

## Index / stamp
- index.html: 6,259,230 bytes, sha256 eacd0525b6cc90981115a8e9bae9539a4253635fdc3ea421d9e40a456502e725.
- NF_SHIP_EE token: exactly once in index.html and once in lite.html, value 1458 unchanged (producer tree — NO stamp applied). No staging, no awsbox contact, no Jenkins trigger, no merge.

## Git (hub)
- Build commit 6773936c9993aa0fd20a829902d5bd49bed18098 — "demo92: THE STRATUM (monster stream) — build, unit 1644/0" (858 files, the new demo92 tree; 0 files outside builds/demo92/). Push b313975..6773936 exo -> exo, exit 0, never forced.
- Cleanup commit 613185187a4939273710bc6f79c08d1fd0461ac8 — removes the stray probe scratch file (below). Push 6773936..6131851, exit 0.
- Final: HEAD == ls-remote == 613185187a4939273710bc6f79c08d1fd0461ac8, tracked dirty 0.

## Deviations / notes
- One test-authoring correction mid-build (no design deviation): the first solitary-memory check called _noteSeen(stratum) directly, which shares by recipient kind and bypasses the hunt call-site gate — the check was rewritten to the bracehold section's own precedent (source pin on the hunt's _noteSeen call lines). First unit run was 1643/1 on that check alone; after the correction, 1644/0.
- Pace/snare checks are staged in Delta Wood (a placed stratum), because Trust Fall's strata terrain blocks that movement lane for every kind (verified: a surface thing also does not move on it) — the movement discipline is realm-independent; the comment in the test says so. Values probed before pinning: unsnared closes to gx 11 (presses at the fox's side) in 12 ticks; snared gx 18.
- A scratch probe file (probe-stratum-tmp.mjs) left by the pace probe was swept into the build commit; removed in the cleanup commit above and unit re-verified green after removal. No other files affected.
- Rulings untouched: Lance dormant, token (n)/(o) draft behavior, $6 Gumroad only; no new physics, verbs, gravity coupling, flee, or drop system; no existing kind's numbers changed.

## Evidence files (this dir)
verify.out (preconditions), recon*.out (code recon), build.out (world/game3/import edits + syntax), tests-add.out (test section), probe*.out (pace calibration), test.out (first build+unit run, 1643/1), fix1.out (test correction + rebuild + 1644/0), commit.out (diffstat + build commit/push), cleanup.out (scratch removal + re-verify 1644/0), diffstat.out, hub-*.sh / run.sh (exact scripts).
