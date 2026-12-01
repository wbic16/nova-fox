# TEST — THE MESA (monster stream) — demo116 — RESULT

TEST stage only, hub-side only on aletheia-core in ~/nf-repo (wbic16/nova-fox@exo).
No code edits, no commits/pushes, no merge, no stamp, no staging, no awsbox contact, no PR merges, nothing forced.
E2E via Jenkins only — cdp_test3.mjs was never run directly. Jenkins triggered exactly once; no retry.
Evidence dir: ~/workspace/nova-fox-restructure/test-mesa-demo116-ee1587/
Evidence files: verify.out, trigger.out, poll.out; hub-verify.sh / hub-trigger.sh / hub-poll.sh / run.sh are the exact scripts used (adapted from test-pillar-demo103-ee1552/, tmp-file prefixes nf-mesa116-*; token value never recorded, only TOKEN_LEN:34 in trigger.out).
Feature commit: e80a801fff42f893792ab9974c368d66479e51d4 ("demo116: THE MESA (monster stream) — build, unit 2025/0").
Tick: EE 1587 (scheduled 2026-11-29 17:01 CST). EE at hub verify: **1588** (2026-11-29T17:11:01-06:00, unix 1795993861; floor((1795993861−1795327200)/420)+1 = 1588).
EE at completion: **1589** (poll end: unix 1795994446, EE_NOW=1589 at 2026-11-29T17:20:46-06:00).

## 1. Hub recon (verify.out, hub 2026-11-29T17:11:01-06:00, EE_NOW=1588)
- Fetch exit 0; branch exo.
- HEAD == origin/exo == ls-remote == `e80a801fff42f893792ab9974c368d66479e51d4` — MATCH. HEAD is exactly the expected commit.
- Tracked dirty: **0** (untracked only: pre-existing demo28/74/75/76, hub-verify-ee1080-readonly.sh). demo116 git status clean.
- builds/demo116 present — MATCH.
- demo116 index.html: **6,446,350 bytes**, sha256 `f0fbb2239902cbf01387bb4383229ce3d8a5f737a268876493a7a091c9e8b9fd` — MATCH to expected.
- `NF_SHIP_EE:1581` exactly **once** (stamp_count=1; stamp_all shows only NF_SHIP_EE:1581; stamp_total_valued=1) — MATCH (inherited, producer tree, NOT stamped by this test).
- REBASE-NEEDED: grep across top-level *.md in ~/nf-repo — total **0** (expected 0).
- Ports 9596–9615: all FREE in verify.out.
- No recon mismatch — STOP condition did NOT trigger, so Jenkins was triggered.

## 2. Unit (hub-side, builds/demo116, in verify.out)
- Command: `node test3.mjs`
- Result: **2025 passed, 0 failed**, exit code **0** — fully green, matching expected counts. Includes **45 mesa: checks**.

## 3. Jenkins e2e (Jenkins only, via REST, hub-side — triggered exactly once)
- Job: **nova-fox-e2e**, build **#120**, queue item **769**, trigger HTTP **201**.
- Auth: as `builders`, token read hub-side from `builders_api_token:` in /root/ldap-credentials.txt (token value never recorded; TOKEN_LEN:34).
- Jenkins base: `http://100.88.154.1:8080`.
- Params: TREE=builds/demo116, HARNESS=cdp_test3.mjs, PORT=**9596** (verified FREE for the full 9596–9615 range in verify.out, and re-verified FREE_SELECTED in trigger.out — first free port in range; build params in poll.out confirm PORT 9596).
- Pre-trigger job state: lastBuild 119, lastCompleted 119.
- Final result: **SUCCESS**, duration **412,285 ms**.
- E2E-SUMMARY: **265 passed, 0 failed**.
- FAIL failure names: **none** — the FAIL grep over the full consoleText returned no lines (fail_grep_exit=1, empty set).
- Poll: single poll invocation ran to completion against build #120 (28 building polls); no re-trigger.

## 4. Baseline comparison
- Lineage baseline: Jenkins nova-fox-e2e #119, **SUCCESS, 265 passed / 0 failed**, empty failure set (also #118 and #114 were 265/0).
- This run #120: **SUCCESS, 265 passed / 0 failed**, empty failure set.
- New failure names vs baseline #119 (empty set): **0** — none.
- Per the verdict rule (TEST GREEN only if unit fully green AND Jenkins SUCCESS with zero new failure names vs baseline), all conditions are met.

## Verdict

**TEST: GREEN**

- Hub recon: all MATCH, HEAD == origin/exo == ls-remote == e80a801fff42f893792ab9974c368d66479e51d4, tracked dirty 0, REBASE-NEEDED 0, demo116 index sha/size/stamp all match.
- Unit: 2025 passed / 0 failed, exit 0, including 45 mesa: checks — green.
- Jenkins nova-fox-e2e #120: SUCCESS, 265 passed / 0 failed, duration 412,285 ms, queue 769, HTTP 201, PORT 9596 — zero new failure names vs the #119 baseline (empty set vs empty set).
- Jenkins was triggered exactly once; no retry was made.
- EE at completion: **1589**.
- Next stage (producer): MERGE-READY for THE MESA / demo116.
