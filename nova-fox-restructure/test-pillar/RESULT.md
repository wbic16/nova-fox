# TEST — THE PILLAR (monster stream) — demo100 — RESULT

TEST stage only, hub-side only on aletheia-core in ~/nf-repo (wbic16/nova-fox@exo).
No build/edit, no stamp, no staging, no merge/push, no awsbox contact.
E2E via Jenkins only — cdp_test3.mjs was never run directly.
Evidence dir: ~/workspace/nova-fox-restructure/test-pillar/
Evidence files: verify.out, trigger.out, poll.out; hub-verify.sh / hub-trigger.sh / hub-poll.sh / run.sh are the exact scripts used (token value never recorded; only TOKEN_LEN:34 in trigger.out).
Feature commit: 0cc9027b9e1162e278384f63aa605745214ad86e; parent delta base: 0e48400902ca24066a3734a2876c165d091dbf56.

## 1. Hub verification (verify.out, hub 2026-11-29T11:19:44-06:00, EE_NOW=1538)
- Fetch exit 0; branch exo.
- HEAD == origin/exo == ls-remote == `0cc9027b9e1162e278384f63aa605745214ad86e` ("demo100: THE PILLAR (monster stream) — build, unit 1896/0") — MATCH.
- HEAD did NOT move: no CLAIMED-BY-CHAT advance beyond 0cc9027 was observed at verification time. Diff `0cc9027..HEAD -- builds/demo100/` is empty (diff_exit=0, no file names) — demo100 as committed at 0cc9027 is what was tested.
- Tracked dirty: **0** (untracked only: pre-existing demo28/74/75/76, hub-verify-ee1080-readonly.sh).
- builds/demo100 present — MATCH.
- demo100 index.html: **6,280,784 bytes**, sha256 `8941428b72735f8a70f60e0b1bb8883dd82da827eed3dc50f9fb48fa7cac7fe5` — MATCH to expected.
- `NF_SHIP_EE:1532` exactly **once** in demo100 index.html — MATCH (stamp_all shows only NF_SHIP_EE:1532).
- REBASE-NEEDED: grep across top-level *.md in ~/nf-repo — total **0** (expected 0).
- Ports 9596–9615: all FREE in verify.out.

## 2. Unit (hub-side, builds/demo100, in verify.out)
- Command: `node test3.mjs`
- Result: **1896 passed, 0 failed**, exit code **0** — fully green, matching expected counts. Includes **43 pillar: checks**, all ok.

## 3. Jenkins e2e (Jenkins only, via REST, hub-side — triggered exactly once)
- Job: **nova-fox-e2e**, build **#108**, queue item **745**, trigger HTTP **201**.
- Auth: as `builders`, token read hub-side from `builders_api_token:` in /root/ldap-credentials.txt (token value never recorded; TOKEN_LEN:34).
- Jenkins base: `http://100.88.154.1:8080` (same base hub-japi.sh uses, per prior tick pattern in test-ee1526-pale/).
- Params: TREE=builds/demo100, HARNESS=cdp_test3.mjs, PORT=**9596** (verified FREE in verify.out for the full 9596–9615 range, and re-verified FREE_SELECTED in trigger.out — first free port in range).
- Pre-trigger job state: lastBuild 107, lastCompleted 107.
- Final result: **FAILURE**, duration **321,720 ms**.
- E2E-SUMMARY: **264 passed, 1 failed**.
- FAIL failure names (full list, from poll.out console):
  1. `fox vision: a familiar beyond subspace range stays dark`

## 4. Baseline comparison
- Lineage baseline: Jenkins nova-fox-e2e #107, **SUCCESS, 265 passed / 0 failed**, empty failure set.
- This run (#108): **264 passed / 1 failed** — FAIL list contains one name.
- New failure names vs baseline: **1** — `fox vision: a familiar beyond subspace range stays dark` (not in the empty baseline set).
- Per the task rule, any new failure name = TEST NOT GREEN.

## Verdict

**TEST: NOT GREEN**

- Hub verification: all MATCH, HEAD unchanged at 0cc9027, tracked dirty 0, REBASE-NEEDED 0, demo100 sha/size/stamp all match.
- Unit: 1896 passed / 0 failed, exit 0, including 43 pillar: checks — green.
- Jenkins nova-fox-e2e #108: FAILURE, 264 passed / 1 failed, duration 321,720 ms, queue 745, HTTP 201, PORT 9596.
- Blocking failure: `fox vision: a familiar beyond subspace range stays dark` — a NEW failure name vs the #107 baseline (265/0, empty set). The failure is named here, not absorbed; the item returns to BUILD or is parked per the dev loop (that decision is the coordinator's/next tick's work, not done here). Jenkins was triggered exactly once; no retry was made.
- EE at completion: **1539** (computed floor((1795973196−1795327200)/420)+1 = 1539; poll end also recorded EE_NOW=1539 at 2026-11-29T11:26:31-06:00).
