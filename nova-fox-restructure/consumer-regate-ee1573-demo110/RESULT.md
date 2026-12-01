# Consumer re-gate EE 1573 (demo110) — RESULT: FAIL — NOT SHIPPED

## Verdict
**FAIL — demo110 consumer build did NOT ship.** Unit gate passed fully, but the Jenkins e2e introduced a NEW failure name versus the lineage baseline (#107/#112/#114 = 265/0, empty failure-name set), so the Consumer Gate Standard (EE 1088) is not met. Per the fail path: nothing was stamped, nothing was staged, nothing was pushed; awsbox staging and webroot are verified unchanged. **The failure is charged to the demo110 consumer build, NOT to F-GAME-87.** F-GAME-87's merge request remains pending ship.

Notable: the demo110 harness fix did its job — the slope-probe carve check that failed Jenkins #115/#116 **passed** in #117 (`ok console: slope probe crosses on a standable rise (the carve)`). The #117 failure is a different check: the console-close resume check, where the fox's position moved while the console was closed (see below). Whether that is harness flake or a real resume defect is producer diagnosis work — no blind re-gate.

- EE note: the tick was assigned EE ~1573 (directory name kept per instruction); recon and gates actually ran at hub EE **1572** (2026-11-29T15:22-06:00) and fail-verify at EE **1574** — recorded plainly here, following prior ticks' precedent.
- Unit: **1938 passed / 0 failed** (demo110, hub-side `node test3.mjs`, exit 0) — matches expectation.
- Jenkins: **nova-fox-e2e #117 — FAILURE**, queue item **763**, triggered exactly once via builders-token REST hub-side (token read hub-side from /root/ldap-credentials.txt, never printed/logged/recorded; length 34 only), params TREE=builds/demo110, HARNESS=cdp_test3.mjs, PORT=9605 (verified free), duration **427,269 ms**.
- E2E: **264 passed / 1 failed** (E2E-SUMMARY). Failure name (verbatim, console line 248):
  - `console: play resumes unbroken after it closes {"x":8.5,"z":8.5} -> {"x":8.230029203931654,"z":8.82173866610997}`
  This name is absent from the baseline set (empty) → NEW failure name → gate FAIL.
- **No stamp, no ship EE, no commit, no push, no stage.** No new ship worktree was created (latest on hub remains nf-ship-ee1562 from the prior consumer).

## 1. Recon (recon.out) — PASS
- ~/nf-repo HEAD == origin/exo == ls-remote == 75a50f867b8ad130fa1296c87c2ed81366c877ce, branch exo, tracked-dirty 0 (pre-existing untracked only: demo28/74/75/76, hub-verify script). Head is "demo110: producer harness build EE1571 — slope-probe entry hp pin to full before foxSnapBefore (EE1570 diagnosis of Jenkins #116)" on e5c75c2 (demo109) on 87bcf82 (demo108 consumer merge EE1563 — F-GAME-87 hum cue ebe0ef4).
- REBASE-NEEDED total across top-level *.md: **0**.
- demo110/index.html sha256 == 4bcd3c323545c9654a18f13a04a636f125dfb0100f00e4c34e249e97bceb4213, **byte-identical to demo109** (cmp YES, same sha), exactly 1× NF_SHIP_EE:1562, title "Nova Fox (EE1562)" — carried unstamped, as expected.
- Jenkins idle (busy 0, queue 0), lastBuild #116, next 117. Port 9605 free (9605–9612 all free; 9605 chosen).
- Awsbox BEFORE: staging index f371a82f2e34036dcfb031f3e2f11490b5eb5ae7e7db5a01a4afd169ce7890fb, full 248e3d16eb1236b82b1002d5682122a081bd95cfd218a7d997341634d992f75a, cover 4509036b850d4d94970b4838e9b61b0a8cef2417e2bc83426f5c6584ce82faeb (the EE1562 ship; assets top 1562, NF_SHIP_EE:1562 ×1). Webroot BEFORE: index b40a1b7a7b38f07794041480381b97fd7e88793053329c2cb33c51982c39739c, full b21f58f51f1e7133c52acfebb29341280b750cca23b0f091e3a931f5c9cd60bd, assets top 1532.

## 2. Gates (gates.out, poll.out, console117.out) — UNIT PASS / E2E FAIL
- Unit on demo110 as-is: **1938/0**, exit 0.
- Jenkins #117 FAILURE, **264/1**, failure set = {console: play resumes unbroken after it closes} → new vs baseline → Consumer Gate Standard (EE 1088) NOT met. Triggered exactly once; not re-triggered.
- Slope-probe lines in #117 console (all ok): "slope probe runs on a real rise", "slope probe's ring stands on the ring's own ground (anchoring regression)", "slope probe crosses on a standable rise (the carve)", "slope probe tells no pre-carve story (height gate met, no anchoring story)".

## 3. Fail-path verification (verify.out) — nothing changed
- Hub: HEAD == origin/exo == ls-remote == 75a50f867b8ad130fa1296c87c2ed81366c877ce, tracked-dirty 0, demo110 still exactly 1× NF_SHIP_EE:1562 (unstamped). No nf-ship-ee<new> worktree exists.
- Awsbox AFTER == BEFORE: staging index f371a82f…90fb, full 248e3d16…75a, cover 4509036b…aeb, NF_SHIP_EE:1562 ×1, assets top 1562. **Webroot NOT written**: index b40a1b7a…39c, full b21f58f5…0bd, assets top 1532 — identical before/after.

## Next step (for coordinator / producer)
Producer diagnosis of the console-close resume failure on the demo110 lineage ("play resumes unbroken after it closes" — fox position changed from {8.5, 8.5} to {8.230…, 8.821…} across the console close), then a new harness build and a fresh consumer re-gate. No blind re-gate of demo110. F-GAME-87 stays MR-pending-ship; it is not charged with this failure.

## Evidence files (this directory)
RESULT.md, recon.out, gates.out, poll.out, console117.out, verify.out, hub-*.sh (incl. hub-failverify.sh, hub-console117.sh), run-*.sh (incl. run-failverify.sh, run-console117.sh). No stamp.out/commit.out/stage.out — those steps never ran. Hub-side: /tmp/e2e117-console.txt, /tmp/unit-ee1573.log.
