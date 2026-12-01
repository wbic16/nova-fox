# TEST — THE MOSS (monster stream) — demo127 — RESULT

TEST stage only, hub-side only on aletheia-core. Producer worktree ~/nf-moss-ee1608 (branch ee1608-moss); ~/nf-repo (wbic16/nova-fox@exo) used only as the Jenkins runner's tree root via a temporary untracked copy.
No code edits, no commits, no pushes (any branch), no merge, no NF_SHIP_EE stamp, no awsbox contact, no staging, no PR merges, nothing forced.
E2E via Jenkins only — cdp_test3.mjs was never run directly. Jenkins triggered exactly once; no retry.
Evidence dir: ~/workspace/nova-fox-restructure/test-ee1611-moss/
Evidence files: verify.out, materialize.out, trigger.out, poll.out, cleanup.out (plus coordinator recon: hub-jobconfig.sh, hub-runner.sh, jobconfig.out). Scripts used: hub-verify.sh / hub-materialize.sh / hub-trigger.sh / hub-poll.sh / hub-cleanup.sh / run.sh (adapted from test-mesa-demo116-ee1587/, tmp-file prefixes nf-moss127-*; token value never recorded, only TOKEN_LEN:34 in trigger.out).
Producer commit: 58215d2bea0c8df92a6dcf014c529081948ba3db on branch ee1608-moss ONLY (exo NOT pushed).
Tick: EE ~1611 (scheduled 2026-11-29 19:42 CST). EE at hub verify start: **1611** (2026-11-29T19:52:09-06:00, unix 1796003529; floor((1796003529−1795327200)/420)+1 = 1611).
EE at completion: **1612** (poll end 2026-11-29T20:02:00-06:00, unix 1796004120, EE_NOW=1612; cleanup also EE 1612).

## 1. Hub recon (verify.out, hub 2026-11-29T19:52:09-06:00, EE_NOW=1611)
Producer worktree ~/nf-moss-ee1608:
- Branch `ee1608-moss` — MATCH. HEAD == `58215d2bea0c8df92a6dcf014c529081948ba3db` — MATCH.
- Tracked dirty: **0**.
- builds/demo127 present — MATCH.
- demo127 index.html: **6,488,951 bytes**, sha256 `69ffeeb7e6e27aec1cc11a5f554853d1eaa355f29a7eb83e56bf55dcd9aa57cc` — MATCH to expected.
- `NF_SHIP_EE:1603` exactly **once** (stamp_count=1; stamp_all shows only NF_SHIP_EE:1603; stamp_total_valued=1) — MATCH (inherited, unstamped producer tree).

~/nf-repo:
- Fetch exit 0; branch exo.
- HEAD == origin/exo == ls-remote == `e0d4a6702e30dc715cc02b3fa868ee9129982868` — MATCH.
- Tracked dirty: **0** (untracked only: pre-existing demo28/74/75/76, hub-verify-ee1080-readonly.sh).
- builds/demo127 absent before materialization — MATCH (expected; ~/nf-repo does not contain builds/demo127).
- REBASE-NEEDED: grep across top-level *.md in ~/nf-repo — total **0** (expected 0).
- Ports 9596–9615: all FREE in verify.out.
- No recon mismatch — STOP condition did NOT trigger, so Jenkins was triggered.

## 2. Unit (hub-side, producer worktree builds/demo127, in verify.out)
- Command: `node test3.mjs`
- Result: **2164 passed, 0 failed**, exit code **0** — fully green, matching expected counts. Includes **43 moss: checks**.

## 3. Materialization (materialize.out, EE 1611)
- `cp -a ~/nf-moss-ee1608/builds/demo127 ~/nf-repo/builds/demo127` — cp_exit=0. Test materialization only — NOT a merge, NOT a push, NOT staging.
- Copy re-verified: index sha256 `69ffeeb7e6e27aec1cc11a5f554853d1eaa355f29a7eb83e56bf55dcd9aa57cc`, size **6,488,951**, `NF_SHIP_EE:1603` exactly once — all MATCH.
- ~/nf-repo HEAD unchanged e0d4a67, tracked dirty 0; demo127 present only as untracked (`?? builds/demo127/`).

## 4. Jenkins e2e (Jenkins only, via REST, hub-side — triggered exactly once)
- Job: **nova-fox-e2e**, build **#124**, queue item **779**, trigger HTTP **201**.
- Auth: as `builders`, token read hub-side from `builders_api_token:` in /root/ldap-credentials.txt (token value never recorded; TOKEN_LEN:34).
- Jenkins base: `http://100.88.154.1:8080`.
- Params: TREE=builds/demo127, HARNESS=cdp_test3.mjs, PORT=**9596** (verified FREE for the full 9596–9615 range in verify.out, and re-verified FREE_SELECTED in trigger.out — first free port in range; build params in poll.out confirm PORT 9596).
- Pre-trigger job state: lastBuild 123, lastCompleted 123.
- Final result: **SUCCESS**, duration **397,404 ms**.
- E2E-SUMMARY: **265 passed, 0 failed**.
- FAIL failure names: **none** — the FAIL grep over the full consoleText returned no lines (fail_grep_exit=1, empty set).
- Poll: single poll invocation ran to completion against build #124 (27 building polls); no re-trigger.

## 5. Cleanup (cleanup.out, EE 1612)
- `rm -rf ~/nf-repo/builds/demo127` — rm_exit=0; builds/demo127 confirmed absent afterwards.
- ~/nf-repo HEAD still `e0d4a6702e30dc715cc02b3fa868ee9129982868`, tracked dirty **0** (untracked set back to the pre-existing demo28/74/75/76 + hub-verify-ee1080-readonly.sh).
- Producer worktree untouched: HEAD 58215d2, tracked dirty 0.

## 6. Baseline comparison
- Lineage baseline: Jenkins nova-fox-e2e #123, **SUCCESS, 265 passed / 0 failed**, empty failure-name set (demo126 lineage).
- This run #124: **SUCCESS, 265 passed / 0 failed**, empty failure set.
- New failure names vs baseline #123 (empty set): **0** — none.
- Per the verdict rule (TEST GREEN only if unit fully green AND Jenkins SUCCESS with zero new failure names vs baseline), all conditions are met.

## Verdict

**TEST: GREEN**

- Hub recon: all MATCH — producer HEAD 58215d2 on ee1608-moss, tracked dirty 0, demo127 index sha/size/stamp all match; ~/nf-repo HEAD == origin/exo == ls-remote == e0d4a6702e30dc715cc02b3fa868ee9129982868, tracked dirty 0, REBASE-NEEDED 0.
- Unit: 2164 passed / 0 failed, exit 0, including 43 moss: checks — green.
- Jenkins nova-fox-e2e #124: SUCCESS, 265 passed / 0 failed, duration 397,404 ms, queue 779, HTTP 201, PORT 9596 — zero new failure names vs the #123 baseline (empty set vs empty set).
- Jenkins was triggered exactly once; no retry was made. The untracked demo127 copy in ~/nf-repo was removed after the run; ~/nf-repo verified clean (tracked dirty 0, HEAD unchanged).
- EE at start: **1611**. EE at completion: **1612**.
- Next stage (producer): MERGE-READY for THE MOSS / demo127.
