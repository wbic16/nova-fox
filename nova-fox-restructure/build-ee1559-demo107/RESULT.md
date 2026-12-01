# Build EE 1559 — demo107 producer harness BUILD (EE 1558 diagnosis of Jenkins #113) — RESULT

## Verdict
- **BUILD COMPLETE, committed + pushed.** Fresh tree demo107 copied from demo105 on exo head `6e951a0`; harness-only edits to `builds/demo107/cdp_test3.mjs` — exactly the three changes named in the EE 1558 diagnosis §6. No game-code changes. Unit hub-side **1915 passed / 0 failed** (as expected). Committed on exo as `a113631e1fac5da16d81fc7a3fce65d764c21bdb` and pushed (never forced); ls-remote read-back matches.
- **No e2e / no Jenkins trigger this tick** (BUILD tick pattern), no consumer re-gate, no staging, no NF_SHIP_EE stamp. Next step per diagnosis §6: the item returns to TEST / CONSUMER RE-GATE with ONE Jenkins trigger on demo107.
- Queue untouched: THE PILLAR + F-GAME-85/86 + F-GAME-83 MRs remain PENDING SHIP; F-GAME-87 MR queues after them. demo106 was NOT reused (it exists only on branch ee1555-hum-cue `ebe0ef4`).
- Evidence class: read-back (hub files, hashes, unit output, git push + ls-remote). Scripts/outputs in this directory: hub-recon.sh/recon.out, hub-inspect*.sh/inspect*.out, hub-build.sh/build.out, hub-verify.sh/verify.out, hub-unit.sh/unit.out, hub-commit.sh/commit.out (each with its run-*.sh wrapper).
- Timing: recon + edits executed EE 1559 (hub clock 2026-11-29T13:48:58–13:50:59-06:00); the unit run crossed into EE 1560 and the commit landed EE 1560 (hub clock 13:55:53) — recorded plainly, no re-stamp implied.

## 1. Recon (hub-side, aletheia-core, recon.out) — ALL MATCH, no stop condition
- Fetch exit 0; branch `exo`; HEAD == origin/exo == ls-remote == `6e951a050e5b9fbe7647d7ca6b957c141596c9f4` — matches expected head exactly.
- Tracked dirty: **0** (untracked only the pre-existing set: builds/demo28/, demo74/, demo75/, demo76/, hub-verify-ee1080-readonly.sh).
- REBASE-NEEDED grep across top-level *.md in ~/nf-repo: **0 total** (BUILD-QUEUE.md, JOY-BANTER-DRAFT-EMISE.md, JOY-BANTER.md, MR-ENTRY.md, README.md — each 0).
- demo107: NOT on exo HEAD (`git ls-tree`), directory did not exist. demo106: NOT on exo HEAD; branch `ee1555-hum-cue` present at `ebe0ef45d4e58e3be7cb693d0ce72f09caf4da3a` — not reused.
- demo105/index.html: 6,380,274 bytes, sha256 `9d75ed75b244ef63c39cee12096d2675cedebf6bf59f9a15f93c33952d59a8af` — matches the consumer/diagnosis record; valued `NF_SHIP_EE:1532` exactly 1×.

## 2. The three edits — builds/demo107/cdp_test3.mjs ONLY (build.out, verify.out)
Each replacement matched exactly 1 occurrence before applying (python, abort-on-mismatch). Unified diff demo105→demo107: 58 lines total, grep counts `^+` = 28 / `^-` = 6 (including the +++/--- header lines; content: +27 / −5 lines across 3 hunks).

1. **Narration leg (demo105 L387–389 → demo107 L387–389):** check name "all 25 Joy beats ready" → "all **27** Joy beats ready"; `manifest().length === 25` → `=== 27`; ready conjunct extended with `ready('BEAT-wash') && ready('BEAT-sandmelt')` (appended to the N-01/BEAT-quest conjunct). Fixes failure (1) deterministically; 27 is the new exact count enforced build-side.
2. **Beyond-range fox-vision leg (demo105 L1816–1818 → demo107 L1816–1831):** the two-evaluate unpinned read replaced by ONE synchronous evaluate following the EE 1550/EE1551 out-of-phase idiom in the same file: find far monster by `farId` → `m.phase = 1` → read `monsterVisible` + `familiarSeen` in the same evaluate, returning `{phase, engaged, vis, fam, visionReveals: fam && !vis, pass: fam === false}`. The check asserts `farDiag.pass === true` — i.e. the identical condition `familiarSeen(farId) === false`, verified atomically under the pin; detail string added: `phase=… engaged=… monsterVisible=… familiarSeen=… visionReveals=…`. (Diagnosis §6 named phase/engaged/monsterVisible/visionReveals for the detail; `visionReveals` is not exposed on NOVA_FOX3, so it is derived as `fam && !vis` and `familiarSeen` is recorded alongside — named here plainly, not smoothed over. The pin sets phase only, per diagnosis §6's literal wording for this leg; engaged is read for the detail, not cleared.)
3. **Slope-probe leg (demo105 L2120–2122 → demo107 L2133–2145):** assertion UNCHANGED (`/PASS\s+crossed/.test(slopeOut)`). Before the check, one read-only evaluate captures `slopeSnap` from `NOVA_FOX3.state` (pos x/y/z, hp/maxHp, dead, velY, onGround, realm); the failure detail is now `slopeOut.trim()` + ` | foxSnap pos=… hp=…/… dead=… velY=… onGround=… realm=… wentDown=…` (wentDown = slopeOut contains "went down mid-probe"). Deviation named plainly: no dead-cause / last-damage-source / fall-distance field exists on the exposed state (`hurtPlayer` in game3.js records none — verified inspect.out/inspect2.out), so the snapshot records the available dead-cause window (pos/health/dead + velY/onGround fall state + the probe's own went-down line), exactly the harness-leg detail-string instrumentation diagnosis §4 named as the settling evidence.

No other harness changes. No assertion weakened anywhere: (1) count raised to the new exact value + two added ready conjuncts (stronger), (2) same condition under an atomic pin, (3) detail-only.

## 3. Byte-identity evidence (verify.out)
- `diff -rq builds/demo105 builds/demo107`: **only cdp_test3.mjs differs**.
- sha256 identical demo105 vs demo107: game3.js `cdf83912b7e3409cb5acac5256a0e10d8279a8a82d7622da43ec49fdce298ac0`, world.js `0e2397e7c25969e87e5fcf906f7614c4e28a019dbddf07db50124d1f2ee627e7`, test3.mjs `a214cdbf8d50cc0b7de8861ea98641b272b9518998a782d2a798cbe98f80008b`, build3.py `d5e51a79f13fe7e181d1afae24ecb8f6afc5b13f07b3c2d73d3711cef605b772`, index.html `9d75ed75b244ef63c39cee12096d2675cedebf6bf59f9a15f93c33952d59a8af`, page3.html `742de22d6257e7f324e25cde8504b1b04ea46bf195100e03bb331391d29ff1fb`.
- `node --check builds/demo107/cdp_test3.mjs`: exit 0, clean.

## 4. Unit (hub-side, demo107, unit.out)
- `node test3.mjs` exit 0 — **1915 passed, 0 failed** (expected 1915/0 for a harness-only build; tail shows the F-GAME-85/86 pins green).

## 5. Commit + push (commit.out)
- `git add builds/demo107` — 1283 files staged, 0 files outside builds/demo107/.
- Commit: `a113631e1fac5da16d81fc7a3fce65d764c21bdb` — "demo107: producer harness build EE1559 - narration 27 beats, beyond-range single-evaluate pin, slope fox snapshot (EE1558 diagnosis of Jenkins #113)" (1283 files changed, 2,041,322 insertions — the new tree, same shape as demo101/102/103 harness-build commits 615cbf1/f3aaf6d/2bb1abd).
- Push: `6e951a0..a113631 exo -> exo`, push_exit=0, never forced. ls-remote read-back: `a113631e1fac5da16d81fc7a3fce65d764c21bdb refs/heads/exo` == HEAD. Tracked dirty after: 0.

## 6. NF_SHIP_EE (verify.out)
- demo107/index.html is byte-identical to demo105's (sha above); valued token `NF_SHIP_EE:1532` occurs exactly **1×**, value **1532**, unchanged — not stamped this tick. (Bare string "NF_SHIP_EE" appears on 3 lines in the page including code references; the valued ship token is the single `NF_SHIP_EE:1532`.)

## 7. Not done, by design
- No Jenkins trigger, no e2e, no consumer re-gate, no staging, no awsbox contact, no webroot install, no PR merges. Rulings preserved: the Lance stays unruled/dormant, token parameters (n)/(o) keep draft behavior, price is $6 via Gumroad only — nothing here touches them.
