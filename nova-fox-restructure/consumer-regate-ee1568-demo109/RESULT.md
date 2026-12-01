# Consumer re-gate EE 1568 (demo109) — RESULT: FAIL — NOT SHIPPED

## Verdict
**FAIL — demo109 consumer build did NOT ship.** Unit gate passed fully, but the Jenkins e2e introduced a NEW failure name versus the lineage baseline (#107/#112/#114 = 265/0, empty failure-name set), so the Consumer Gate Standard (EE 1088) is not met. Per the fail path: nothing was stamped, nothing was staged, nothing was pushed; awsbox staging and webroot are verified unchanged. **The failure is charged to the demo109 consumer build, NOT to F-GAME-87** (the hum cue "dance. music." itself is not implicated — the failure is the slope-probe carve check). F-GAME-87's merge request remains pending ship; demo109 (or its successor harness build) needs a producer diagnosis of the slope-probe failure before the next consumer re-gate.

- Unit: **1938 passed / 0 failed** (demo109, hub-side `node test3.mjs`, exit 0) — matches expectation.
- Jenkins: **nova-fox-e2e #116 — FAILURE**, queue item **761**, triggered exactly once via builders-token REST hub-side (token read hub-side from /root/ldap-credentials.txt, never printed/logged/recorded; length 34 only), params TREE=builds/demo109, HARNESS=cdp_test3.mjs, PORT=9605 (verified free), duration **366,940 ms**.
- E2E: **264 passed / 1 failed** (E2E-SUMMARY). Failure name (verbatim):
  - `console: slope probe crosses on a standable rise (the carve) > rift-slope` — detail: `the fox went down mid-probe — no crossing measured.`
  This name is absent from the baseline set (empty) → NEW failure name → gate FAIL. Note: demo109's head commit (e5c75c2) was itself the EE1566-diagnosis harness build for Jenkins #115 ("slope foxSnapBefore entry-hp snapshot"); the carve probe still failed in #116 with the fox going down mid-probe.
- **No stamp, no ship EE, no commit, no push, no stage.** No new ship worktree was created (latest on hub remains nf-ship-ee1562 from the prior consumer).

## 1. Recon (recon.out) — PASS
- ~/nf-repo HEAD == origin/exo == ls-remote == e5c75c2c74b419b3a4688e62c2635675e258c22a, branch exo, tracked-dirty 0 (pre-existing untracked only: demo28/74/75/76, hub-verify script). Head is "demo109: producer harness build EE1567 — narration 28 beats (BEAT-dance), slope foxSnapBefore entry-hp snapshot (EE1566 diagnosis of Jenkins #115)" on 87bcf82 (demo108 consumer merge EE1563 — F-GAME-87 hum cue ebe0ef4).
- REBASE-NEEDED total across top-level *.md: **0**.
- demo109/index.html sha256 == 4bcd3c323545c9654a18f13a04a636f125dfb0100f00e4c34e249e97bceb4213, **byte-identical to demo108** (cmp YES, same sha), exactly 1× NF_SHIP_EE:1562, title "Nova Fox (EE1562)" — carried unstamped, as expected.
- Jenkins idle (busy 0, queue 0), lastBuild #115, next 116. Port 9605 free (9605–9612 all free; 9605 chosen).
- Awsbox BEFORE: staging index f371a82f2e34036dcfb031f3e2f11490b5eb5ae7e7db5a01a4afd169ce7890fb, full 248e3d16eb1236b82b1002d5682122a081bd95cfd218a7d997341634d992f75a, cover 4509036b850d4d94970b4838e9b61b0a8cef2417e2bc83426f5c6584ce82faeb (the EE1562 ship; assets top 1562, NF_SHIP_EE:1562 ×1). Webroot BEFORE: index b40a1b7a7b38f07794041480381b97fd7e88793053329c2cb33c51982c39739c, full b21f58f51f1e7133c52acfebb29341280b750cca23b0f091e3a931f5c9cd60bd, assets top 1532.

## 2. Gates (gates.out, poll.out) — UNIT PASS / E2E FAIL
- Unit on demo109 as-is: **1938/0**, exit 0.
- Jenkins #116 FAILURE, **264/1**, failure set = {slope probe carve} → new vs baseline → Consumer Gate Standard (EE 1088) NOT met. Triggered exactly once; not re-triggered.

## 3. Fail-path verification (verify.out) — nothing changed
- Hub: HEAD == origin/exo == ls-remote == e5c75c2c74b419b3a4688e62c2635675e258c22a, tracked-dirty 0, demo109 still exactly 1× NF_SHIP_EE:1562 (unstamped). No nf-ship-ee<new> worktree exists.
- Awsbox AFTER == BEFORE: staging index f371a82f…90fb, full 248e3d16…75a, cover 4509036b…aeb, NF_SHIP_EE:1562 ×1, assets top 1562. **Webroot NOT written**: index b40a1b7a…39c, full b21f58f5…0bd, assets top 1532 — identical before/after.

## Next step (for coordinator / producer)
Producer diagnosis of the slope-probe carve failure on the demo109 lineage ("fox went down mid-probe — no crossing measured"), a new harness build, then a fresh consumer re-gate. F-GAME-87 stays MR-pending-ship; it is not charged with this failure.

## Evidence files (this directory)
RESULT.md, recon.out, gates.out, poll.out, verify.out, hub-*.sh (incl. hub-failverify.sh), run-*.sh (incl. run-failverify.sh). No stamp.out/commit.out/stage.out — those steps never ran. Hub-side: /tmp/e2e116-console.txt, /tmp/unit-ee1568.log.
