# TEST EE1367–1368 — THE FLICKER (demo74) — RESULT: PASS (GREEN)

- Tick: EE 1367 start (2026-11-28 15:25:33 CST hub time, EE_NOW=1367 in verify-place.out); Jenkins build completed 2026-11-28T21:32:55Z. This is the continuation of EE 1366 TEST, whose Jenkins leg (#58) failed on placement infra only (demo74 missing under ~/nf-repo/builds/) with no game checks executed and no failure names charged to the item.

## 1. Verification — ~/nf-flicker (verify-place.out)
- Branch: flicker-build ✓
- HEAD: 22cac02b9832c3608c5ee20d4059aeb02b9f0f79 ✓ (matches brief exactly)
- Worktree: clean (status_lines=0) ✓
- builds/demo74 present ✓
- ~/nf-repo: HEAD ebd9b62870ca8fa9e9beb96afdc8ff7fee677707 on exo; builds/ topped out at demo73; builds/demo74 was ABSENT there before placement.

## 2. Placement under ~/nf-repo/builds/ (verify-place.out)
- Copied byte-identically: `cp -a ~/nf-flicker/builds/demo74 ~/nf-repo/builds/demo74` (cp_exit=0). No commit, push, or merge in nf-repo; no file content edited. After placement, nf-repo git status shows only `?? builds/demo74/` (untracked, as intended for this tick).
- Byte-identity verification AFTER copy:
  - `diff -r` flicker vs nf-repo demo74: diff_exit=0, 0 diff lines.
  - Recursive sha256 comparison: 538 files at both ends, sha_diff_exit=0, 0 differing lines.
  - Verdict: BYTE_IDENTITY=IDENTICAL. No stop condition triggered.

## 3. Unit
- NOT re-run in the placed tree — bytes are identical to the EE 1366 tree, so per task instruction the unit evidence stands: **1302 passed / 0 failed** from EE 1366 (hub-side, ~/nf-flicker/builds/demo74, `node test3.mjs`, exit 0).

## 4. Jenkins e2e — EXACTLY ONE trigger (Jenkins only; cdp_test3.mjs never run directly)
- Pre-check (precheck.out / precheck2.out): queue_count 0, busyExecutors 0, job inQueue=false, lastBuild #58 (the EE 1366 placement-failed build, building=false, result FAILURE, TREE=builds/demo74 PORT=9541). No demo74 build queued or running — no duplicate risk.
- Trigger (trigger.out): HTTP 201, queue item **637**, token read hub-side from builders_api_token in /root/ldap-credentials.txt (length 34; value never recorded).
- Build: job **nova-fox-e2e**, build **#59**, parameters TREE=builds/demo74, PORT=9542, HARNESS=cdp_test3.mjs (default).
- Result (poll.out): **SUCCESS**, duration **381824 ms** (~6m22s), timestamp 1795901194073.
- Console (298 lines, fetched via consoleText hub-side): **E2E-SUMMARY: 265 passed, 0 failed**.
- FAIL check names verbatim: **NONE** — `grep FAIL` returned no lines (fail_grep_exit=1).

## 5. Verdict vs lineage baseline
- Baseline Jenkins #57 (demo73): 265 passed / 0 failed, failed-name set EMPTY.
- This run (#59, demo74): 265 passed / 0 failed, failed-name set EMPTY.
- New failure names vs baseline: NONE.
- **VERDICT: PASS** — no new failure names; e2e counts match the baseline exactly. Unit 1302/0 (standing) + e2e 265/0 = THE FLICKER is GREEN at TEST.
- Failure-count note: this is NOT a TEST failure (neither first nor second) — it passed on its merits. The EE 1366 #58 failure remains charged to build placement infra, not to the item, as recorded there.

## Hard limits observed
No code edits, no git commit/push/merge in any repo, no NF_SHIP_EE stamp, no staging to awsbox, no Jenkins restart/reload/install, exactly one Jenkins trigger.

## Evidence files in this directory
verify-place.out, precheck.out, precheck2.out, trigger.out, poll.out, hub-*.sh, run-*.sh.
Hub-side console copy: /tmp/nf1367-59-console.txt on aletheia-core; sha lists /tmp/sha-flicker1367.txt and /tmp/sha-nfrepo1367.txt (538 lines each, identical).
