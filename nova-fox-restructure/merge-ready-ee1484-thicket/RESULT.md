# MERGE-READY EE 1484 — THE THICKET (monster stream) — demo94 — RESULT

Producer MERGE-READY stage only, hub-side only on aletheia-core in ~/nf-repo (wbic16/nova-fox@exo), via the SSH-over-proxy pattern copied from test-ee1483-thicket/run.sh (scp + ssh to wbic16@100.88.154.1, ProxyCommand hatch-egress-proxy:3130).
No DEV-LOOP-LOG.md edit (coordinator appends from this RESULT.md), no staging to awsbox, no NF_SHIP_EE stamp, no install, no PR merge, no force-push, no push at all this tick.
Evidence class: read-back (verify.out, diff.out in this dir; hub-verify.sh, hub-diff.sh, run.sh are the exact scripts used).
Evidence dir: ~/workspace/nova-fox-restructure/merge-ready-ee1484-thicket/

EE note (named plainly, not smoothed over): the task labels this tick EE 1484 (scheduled ~04:53–05:04 CST 2026-11-29). The hub-side formula at run time — EE = floor((unix−1795327200)/420)+1 — returned EE_NOW=1483 at 2026-11-29T04:58:31-06:00 (unix 1795949911) and again at 04:59:58-06:00 (unix 1795949998). All work below was executed in that window; the directory/tick name EE 1484 is kept as assigned.

## 1. Hub recon (verify.out)
- Fetch origin exo: exit 0.
- Branch: exo.
- HEAD == origin/exo == ls-remote == `07965ff7449bb439004b035b0ac3e3a350223a30` — MATCH to expected (THE THICKET cleanup commit).
- Log tip: `07965ff demo94: remove build/unit logs swept into the build commit (precedent trees carry no logs)`, parent `1593c00 demo94: THE THICKET (monster stream) — build, unit 1683/0`, then base `bbd9f32 demo93: stamp NF_SHIP_EE:1477` — MATCH.
- Tracked dirty: **0** (untracked only, pre-existing: builds/demo28/, demo74/, demo75/, demo76/, hub-verify-ee1080-readonly.sh — same as EE 1483).
- builds/demo94 present — MATCH.
- demo94 index.html sha256 `324794289c36a462419a33c636822197b9b2681e341b29cf50dfb057346a7846` — MATCH to expected.
- `NF_SHIP_EE:1477` exactly **once** in demo94 index.html (stamp_all shows only that one stamp) — MATCH.
- No mismatches.

## 2. REBASE-NEEDED / earlier-queue check
- Across top-level `*.md` in ~/nf-repo: **total 0** occurrences of `REBASE-NEEDED` (verify.out, `REBASE_NEEDED_TOTAL_TOPLEVEL_MD 0`).
- DEV-LOOP-LOG tail context as given (read locally before dispatch, tail through the EE 1483 entry): the EE 1483 entry's "Next tick" names this MERGE-READY with "no earlier MR is queued", and no pending merge request ahead of THE THICKET appears in that tail. Checked and stated here as instructed: **no earlier-queued merge request ahead of THE THICKET**.

## 3. Stack / rebase verdict
- Current exo HEAD is still `07965ff7449bb439004b035b0ac3e3a350223a30` — i.e. the feature commits (build 1593c00 + cleanup 07965ff) are already the tip of exo, pushed at BUILD.
- Stack = current exo head + every earlier-queued MR's delta (none — §2). Rebasing the feature onto that stack therefore moves **ZERO bytes**.
- **Bytes moved: 0.** Under the loop rule ("if the rebase moves any byte of the feature, re-run its tests"), no test re-run is required. No rebase was performed (none needed), nothing was pushed.
- Stack-verification unit re-run (run anyway, for thoroughness, hub-side in builds/demo94): `node test3.mjs`, exit **0**, **1683 passed / 0 failed** (verify.out, UNIT section; 1745 lines) — matches the TEST-stage count exactly.
- E2E was NOT re-run: e2e is Jenkins-only, and no byte moved, so the EE 1483 Jenkins evidence stands (below).

## 4. Delta footprint (intent-to-ship broadcast)
Delta base `bbd9f323ef4240afae909982fa662651f3235e8e` → HEAD `07965ff7449bb439004b035b0ac3e3a350223a30`.
Feature commits (bbd9f32..07965ff, in order):
1. `1593c00eb9c474118cd02548f9a33f8093adb7d7` — demo94: THE THICKET (monster stream) — build, unit 1683/0
2. `07965ff7449bb439004b035b0ac3e3a350223a30` — demo94: remove build/unit logs swept into the build commit (precedent trees carry no logs) — deletes only builds/demo94/build-lite.log and builds/demo94/unit.log, both inside demo94 (verified in diff.out).

Git delta (verify.out, `git diff --stat/--name-only/--shortstat bbd9f32..07965ff`):
- **963 files changed, 1,563,259 insertions(+)** — this is the whole new demo94 tree landing as a new directory (build commit listed 965 paths; cleanup removed the 2 log files → 963 net).
- **Files OUTSIDE builds/demo94: NONE** — verified (outside-demo94 grep returned no lines, exit 1 in verify.out).
- Breakdown of the 963: 896 files under builds/demo94/assets/, 67 non-asset files under builds/demo94/ (full name list in verify.out).

Feature-meaningful footprint vs the demo93 lineage tree demo94 was copied from (diff.out, `diff -rq builds/demo93 builds/demo94` — only **9 files differ** in the whole tree; cdp_test3.mjs is byte-identical):
- (a) Source files touched — exactly the expected three, verified:
  - `builds/demo94/world.js` (4799 → 4813 lines; 50 diff lines vs demo93)
  - `builds/demo94/game3.js` (13215 → 13238 lines; 35 diff lines vs demo93)
  - `builds/demo94/test3.mjs` (10399 → 10631 lines; 234 diff lines vs demo93)
- (b) Regenerated outputs — verified present in the delta and differing from demo93:
  - `builds/demo94/index.html` (85 diff lines vs demo93), `builds/demo94/lite.html` (2 diff lines), `builds/demo94/_built_module3.mjs` (85 diff lines)
  - `builds/demo94/assets/1477/manifest.json`, `builds/demo94/assets/1477/nova-fox.phext`, `builds/demo94/assets/1477/nova-fox.phext.gz` (all differ vs demo93)
  - plus the carried-over asset tree under builds/demo94/assets/ (896 files in the git delta, inherited from the lineage copy)
- (c) Outside builds/demo94: **none** (see above).

## 5. Test evidence (carried + re-verified)
- TEST stage (EE 1483, ~/workspace/nova-fox-restructure/test-ee1483-thicket/RESULT.md): unit hub-side **1683 passed / 0 failed**; Jenkins **nova-fox-e2e #93 SUCCESS, 265 passed / 0 failed**, queue 707, no new failure names vs baseline #92.
- This tick (MERGE-READY, stack verification): unit re-run hub-side in demo94 **1683 passed / 0 failed**, exit 0. No e2e re-run (Jenkins-only; zero bytes moved).

## MERGE REQUEST — ready to record

- **Item:** THE THICKET (monster stream)
- **Tree:** builds/demo94
- **Delta base:** bbd9f323ef4240afae909982fa662651f3235e8e (EE 1477 stamp, demo93 lineage)
- **Feature commits:** 1593c00eb9c474118cd02548f9a33f8093adb7d7 (build) + 07965ff7449bb439004b035b0ac3e3a350223a30 (cleanup, HEAD)
- **Stack position:** rebased onto current exo head (= the feature tip itself) + no earlier-queued MRs — **bytes moved: 0**, tests re-verified by unit re-run (see §3/§5)
- **Delta footprint:** git delta = 963 files, all under builds/demo94, 0 outside; feature-meaningful changes vs demo93 = source world.js, game3.js, test3.mjs + regenerated index.html, lite.html, _built_module3.mjs, assets/1477/{manifest.json, nova-fox.phext, nova-fox.phext.gz}
- **Test evidence:** unit 1683 passed / 0 failed (TEST EE 1483, and re-run this tick 1683/0 exit 0); Jenkins nova-fox-e2e #93 SUCCESS, 265 passed / 0 failed, queue 707, no new failure names vs baseline #92
- **Producer state:** WAITING for the consumer merge window. Producer did not stage, did not stamp, did not push, did not touch the awsbox slot.

## Verdict

**MERGE-READY — THE THICKET, demo94.** All recon values matched, REBASE-NEEDED total 0, no earlier MR queued, stack rebase moves 0 bytes, unit re-run 1683/0 green, footprint confined to builds/demo94 with the expected source trio (world.js, game3.js, test3.mjs). The only named irregularity is the EE label: hub formula read EE 1483 during the run window while the tick is assigned EE 1484 (§ header).
