# Producer EE 1617 — F-GAME-92 (Joy's hum bound) REBASE — RESULT: REBASE DONE, MERGE-READY

## Verdict
**REBASE DONE + MR-ready.** The demo128 HUM delta was three-way merged onto demo131 in a fresh producer tree **demo134** (demo132/demo133 were taken — see supersede note). The single prescribed conflict (test3.mjs world.js import line) was resolved by the producer as its own rebase work: the resolved line carries BOTH the PRESENCE names and the three HUM names, exactly once each. No other conflict appeared. Unit is exactly **2194 passed / 0 failed**. Committed and pushed as new producer branch `ee1617-hum-bound-rebase` — NOT landed on exo (consumer lands it), NOT stamped (NF_SHIP_EE stays 1616), NOT staged, no Jenkins/e2e triggered.

## 1. Recon (recon.out, scan.out) — PASS, one tree-number supersede
- ls-remote exo == **e63b21e324195fe35b9f1d90caf21d25129c533e** — exactly the expected head (demo131 stamp NF_SHIP_EE:1616; land f726509). Head had NOT moved at recon, merge, or push time (re-verified at push: ls-remote exo still e63b21e).
- ls-remote `ee1611-hum-bound` == **55480d04ba067d5fe6228c5c4108ce4c15ac4175**; `ee1608-moss` == **58215d2bea0c8df92a6dcf014c529081948ba3db** — both exactly as briefed.
- demo131 in origin/exo tree: NF_SHIP_EE:1616 exactly **1×**; index.html sha256 45eb0077bcaa94cc1efd4b74509ecc736feed732a2863a340a700aff7ba1f66b (matches consumer EE1614 stamp record). Unit baseline expectation 2177/0 (consumer-verified).
- ~/nf-repo untouched: still on diverged producer branch ee1613-recoil-aggression @ b3de164, tracked-dirty 0. All work in fresh worktree **~/nf-producer-ee1617-hum** at origin/exo.
- **Tree-number supersede (plain): expected demo132 was TAKEN** — untracked producer tree in ~/nf-threat-ee1616 (branch ee1616-threat-presentation @ e63b21e); demo133 likewise taken by ~/nf-portal-ee1617 (ee1617-portal-arrival). **demo134 verified FREE everywhere** (all hub worktrees, ~/nf-repo/builds, every remote branch, origin/exo tree) and used.

## 2. Merge (merge.out, resolve.out)
Fresh worktree at e63b21e, branch ee1617-hum-bound-rebase; demo134 = copy of builds/demo131 (1620 files). Three-way `git merge-file` per file (current = demo131 files, base = demo127-moss @58215d2, other = demo128 @55480d0):
- `world.js` — rc=0, **clean**, 0 conflict markers.
- `game3.js` — rc=0, **clean**, 0 conflict markers.
- `test3.mjs` — rc=1, **exactly 1 conflict hunk**, solely the world.js import segment (lines 16–20): current side carries PRESENCE names, other side carries the HUM names without PRESENCE. No other conflict anywhere — the rest of the HUM test delta (17 F-GAME-92 pins) applied as the delta itself.
- **Resolved import line (verbatim, test3.mjs line 17):**
  `REALM_TERRAIN, deltaRiver, riverEntryStep, SAND_MELT_CUE_CAP, sandMeltCueAllowed, THERMAL_RADIUS, THERMAL_FORGET_RADIUS, THERMAL_WARM_PER_TICK, THERMAL_COOL_PER_TICK, THERMAL_AMBIENT_CAP, THERMAL_MELT_AT, thermalStateOf, isSandBearingAt, warmTintFor, thermalWarmMultiplier, THERMAL_ACCENT_LEAN, THERMAL_LIFT, THERMAL_HEAT_TINT, THERMAL_HEAT_LEAN, THERMAL_HEAT_LIFT, newThermalField, thermalWarmthAt, thermalTick, SAND_SKILL_NAME, newSandSkill, sandSkillGainOnCharge, MELT_RADIUS, MELT_MAX_DELTA, MELT_BOOST, MELT_WADE_FACTOR, meltExcluded, meltRefusal, newMeltLayer, meltDeltaAt, meltGroundHeightAt, foxInMelt, meltWouldFlow, applyMelt, ITEM_SPOTS, ARRIVAL, HUM_ROOT_HZ, HUM_SCALE_SEMITONES, HUM_DELTA_MIN_MS, HUM_DELTA_MAX_MS, HUM_DANCE_ACTIONS, DANCE_CUE_CAP, humNoteHz, humMedianDeltaMs, humPhraseStep, humGateAllowed, danceCueAllowed, HUM_EPISODE_NOTE_CAP, HUM_SESSION_NOTE_CAP, humBudgetAllowed,`
  Verified counts in the import block: THERMAL_ACCENT_LEAN 1, THERMAL_LIFT 1, THERMAL_HEAT_TINT 1, THERMAL_HEAT_LEAN 1, THERMAL_HEAT_LIFT 1, meltWouldFlow 1, HUM_EPISODE_NOTE_CAP 1, HUM_SESSION_NOTE_CAP 1, humBudgetAllowed 1.
- `node --check` clean on world.js, game3.js, test3.mjs.

## 3. Build + unit (resolve.out)
- Build hub-side, `python3 build3.py` full mode in demo134: exit 0, narration healthy — **"38 beats embedded, 28 in manifest"** (10 banter takes hooked, 0 unrecognized; intro film NOT EMBEDDED as expected). index.html 6,493,160 bytes, sha256 80e8112ff4164c418706d637e39a1efacb318311ef8febf1dec35c327f1a59f1, NF_SHIP_EE:1616 exactly 1× (inherited, not stamped).
- Unit hub-side, `node test3.mjs` in demo134: **2194 passed, 0 failed**, exit 0 — exactly 2177 (demo131) + 17 (F-GAME-92). No assertion weakened.

## 4. Commit + push (push.out)
- Commit **bef2770a5241b0f848627909b716ab8d47e9516c** — ONLY builds/demo134/ (1620 files, 0 files outside the tree), on branch **ee1617-hum-bound-rebase**, pushed as a NEW branch, never forced. ls-remote read-back: `bef2770a5241b0f848627909b716ab8d47e9516c refs/heads/ee1617-hum-bound-rebase` — matches. exo unchanged at e63b21e. Worktree clean after push.

## 5. Delta footprint (vs demo131, intent-to-ship broadcast)
Differing files: **world.js, game3.js, test3.mjs** (hand-edited HUM delta, rebased) + built **index.html, _built_module3.mjs**. Nothing else differs.

## 6. Confirmations
- demo131 and demo128 were NOT edited (demo134 is a copy; producer worktree status before commit showed only `?? builds/demo134/`).
- Nothing stamped (NF_SHIP_EE remains 1616, exactly 1 valued occurrence), nothing staged to awsbox, no Jenkins/e2e triggered, webroot untouched, no force-push, no PR merged.
- Rulings preserved: Lance unruled/dormant, token (n)/(o) draft behavior, $6 via Gumroad only.

## 7. Merge request (for the consumer / DEV-LOOP-LOG)
- **MR (re-recorded, supersedes the EE1611 MR's tree/branch):** F-GAME-92 hum bound — tree **demo134**, branch **ee1617-hum-bound-rebase @ bef2770a5241b0f848627909b716ab8d47e9516c**, delta base demo131 @ e63b21e (stack head; PRESENCE now below it). Delta footprint: builds/demo134/{world.js, game3.js, test3.mjs, index.html, _built_module3.mjs} vs demo131. Test evidence: unit **2194/0** hub-side (producer-run; consumer gates still owed: unit + Jenkins e2e at the merge window). REBASE-NEEDED flag on F-GAME-92 is answered by this rebase.

## Evidence files (this directory)
RESULT.md, recon.out, scan.out, merge.out, resolve.out, push.out, hub-recon.sh, hub-scan.sh, hub-merge.sh, hub-resolve.sh, hub-push.sh, runner.sh. Hub-side: ~/nf-producer-ee1617-hum (worktree, clean), /tmp/ee1617/ (base/other/current + merged test3), /tmp/ee1617-build.log, /tmp/ee1617-unit.log.
