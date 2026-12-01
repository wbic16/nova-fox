# BUILD EE 1482 — THE THICKET (monster stream) — demo94 — RESULT

## Preconditions verified (verify.out)
- Hub ~/nf-repo on aletheia-core: HEAD == origin/exo == ls-remote == `bbd9f323ef4240afae909982fa662651f3235e8e` (demo93 stamp NF_SHIP_EE:1477), branch `exo`, tracked dirty 0 (fetch first).
- REBASE-NEEDED grep total **0** across top-level *.md in ~/nf-repo (BUILD-QUEUE / JOY-BANTER-DRAFT-EMISE / JOY-BANTER / MR-ENTRY / README all 0).
- demo94 did NOT exist; demo93 never edited — build copied `cp -a builds/demo93 builds/demo94`, all work in demo94 only.
- demo93 baseline: index.html 6,259,230 bytes, sha256 `bfaf6c0126859a1cb54ffa76ab6968b74b0cf65a4952a3e9732b362255658603`, exactly 1 × NF_SHIP_EE:1477; unit baseline 1644/0.

## Design-to-code mapping (EE 1481 DESIGN, binding)
- **world.js**: FIGHT_STAGE_TICKS thicket [6,16]; FIGHT_STAGE_NAMES [Shaded, Canopied, Crowned]; MONSTER_ACTIONS [guard, spit, lunge] (the last unused generic sequence); FIGHT_ACTION_BASE_TICKS thicket 5 (spit range 11 falls out of the shared range rule — guardian 12 / husk 9 / else 11, untouched). `thicketRises` beside stratumRises: `kernels.hash(`${seed}|thicket|${sx},${sy}`) % 4 === 0`; riseKind chain in _createScroll for realm "elven" only; local hunt rise unchanged (surface only). spawnMonster: hp 3, role "hunter" (always, never stalker). **PACK kind (undercut precedent exactly)**: added to strike-share outer list + strike-share recipient list + _noteSeen recipient list + pack-search list, plus its own hunt-tick `_noteSeen` call-site. Added to the generic hunt lists (reengage / engage / disengage-check / local-count / reaper / login-guard) and _realmSurfaceCount (cap-counted). Strike/scar/morph/braces naming ternaries name "thicket"; `thicket` added to the strikeMonster scar kind list, so a carried thicket killed abroad names Elven Path. NO MONSTER_ACCEL entry (asserted in build; default 1.0). monsterVisible: no branch — phase 0 default. Snare: no change — generic snared branch (pace ×0.5; only husk is deaf). Carriable by default (carryMonster excludes only wisp/guardian).
- **game3.js**: MONSTER_INTROS thicket ("THE THICKET", guard-first/pack epithet) + introKindKey branch; buildMonsterMesh thicket branch — dark body broken into five close vertical stem strokes (thin tall boxes in green shades), shared eye pair recolored 0xa8c686 / flare 1.5 sitting low in the stems, NO PointLight of its own; monsterHurt thicket branch (dry rustle/snap) + monsterMorph kind values (112 / 460); rift-carry view lists (computeCarried / crossThroughRift, ×2) include thicket.
- **test3.mjs**: import `thicketRises`; new per-kind `== THE THICKET ==` section patterned on the stratum section + undercut pack precedents, with **39 checks** named `thicket:` pinning every design number/behavior: rise hash determinism + 1-in-4 density, elven-only scroll spawning (none in Nova/Trust), cap-counted incl. full-realm cap, hp 3 / hunter-only, sword ×3 / Lance ×2, fight tables [6,16] Shaded/Canopied/Crowned, actions [guard,spit,lunge] base 5 (intervals 5/…/3), first action guard, morph Crowned at 16, spit reaches 11 not 12 (actionSeq 1 — spit is index 1 in this kind's cycle), pack strike-share both directions + thicket-kin, pack memory both directions + hunt-tick _noteSeen call-site source pin, guard glance shared rule incl. rear strike, normal pace (delta-staged, undercut lane: gx 18 unsnared), snare standard factor (gx 24), flute body does not skip it, phase-0-only visibility, carriable + nativeRealmId kept, scar-only death + carried scar names Elven Path, intro card pin, mesh stem branch with no PointLight.
- Regenerated via `build3.py --lite` (build3.py untouched): index.html / lite.html / _built_module3.mjs. Narration: **35 beats embedded** (build-lite log line: "narration: 35 beats embedded, 25 in manifest, 10 banter takes hooked as JOY-###"); intro film NOT EMBEDDED — expected shipped behavior per EE 1232, same as demo93.

## Tests (builder's own checks — TEST stage verdict is separate)
- node --check: OK on world.js, game3.js, test3.mjs, _built_module3.mjs.
- Unit hub-side in demo94: **1683 passed, 0 failed**, exit 0 — fully green (demo93 baseline 1644 + 39 new thicket checks). Re-confirmed after the cleanup commit: 1683/0.
- E2E: NOT run — TEST stage runs it via Jenkins only. No Jenkins trigger by this build.

## Index / stamp
- index.html: **6,262,406 bytes**, sha256 `324794289c36a462419a33c636822197b9b2681e341b29cf50dfb057346a7846`.
- NF_SHIP_EE token: exactly once in index.html and once in lite.html, value **1477 unchanged** (producer tree — NO stamp applied). No staging, no awsbox contact, no Jenkins, no e2e, no merge.

## Git (hub)
- Build commit `1593c00eb9c474118cd02548f9a33f8093adb7d7` — "demo94: THE THICKET (monster stream) — build, unit 1683/0" (965 files, the new demo94 tree; **0 files outside builds/demo94/**). Push `bbd9f32..1593c00 exo -> exo`, exit 0, never forced.
- Cleanup commit `07965ff7449bb439004b035b0ac3e3a350223a30` — removes build-lite.log + unit.log swept into the build commit (precedent trees demo92/demo93 carry no logs). Push `1593c00..07965ff`, exit 0. Unit re-verified 1683/0 after cleanup.
- Final: HEAD == ls-remote == `07965ff7449bb439004b035b0ac3e3a350223a30`, tracked dirty 0.

## Deviations / notes
- One build-hygiene cleanup only (no design deviation, no test correction needed — first full unit run was already 1683/0): the build/unit log files written inside demo94 during verification were committed with the tree and removed in the cleanup commit above, matching the stratum precedent's scratch-removal pattern.
- Pace/snare checks are staged in Delta Wood (a placed thicket), following the undercut precedent lane — the movement discipline is realm-independent; values matched the undercut pins exactly (unsnared gx 18, snared gx 24 over 12 ticks from gx 30).
- Rulings untouched: Lance dormant/unruled, token (n)/(o) draft behavior, $6 Gumroad only; no new verbs/physics/gravity/flee/drop system; no existing kind's numbers changed.

## Evidence files (this dir)
verify.out (preconditions), recon.out / recon2.out / recon3.out / dump.out (code recon), build.out (world/game3/import edits + syntax), tests-add.out (test section, 39 checks), test.out (build3.py --lite + first unit run 1683/0), commit.out (build commit/push), checklogs.out, cleanup.out (log removal + re-verify 1683/0 + final hashes), hub-*.sh (exact scripts).
