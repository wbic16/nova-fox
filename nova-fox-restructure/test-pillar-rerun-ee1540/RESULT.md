# TEST (re-run) — THE PILLAR (monster stream) — demo100 — RESULT

TEST stage only (re-run resting on the EE 1539–1540 fox-vision diagnosis), hub-side only on aletheia-core in ~/nf-repo (wbic16/nova-fox@exo).
No code edits, no commits/pushes, no merge, no stamp, no staging, no awsbox contact, no PR merges, nothing forced.
E2E via Jenkins only — cdp_test3.mjs was never run directly. Jenkins triggered exactly once; no retry.
Evidence dir: ~/workspace/nova-fox-restructure/test-pillar-rerun-ee1540/
Evidence files: verify.out, trigger.out, poll.out; hub-verify.sh / hub-trigger.sh / hub-poll.sh / run.sh are the exact scripts used (adapted from test-pillar/, tmp-file prefixes nf-pillar2-*; token value never recorded, only TOKEN_LEN:34 in trigger.out).
Feature commit: 0cc9027b9e1162e278384f63aa605745214ad86e.
EE at start: **1540** (unix 1795973777 at task start; hub verify recorded EE_NOW=1540 at 2026-11-29T11:37:00-06:00).
EE at completion: **1541** (poll end: unix 1795974225, EE_NOW=1541 at 2026-11-29T11:43:45-06:00; floor((1795974225−1795327200)/420)+1 = 1541).

## Prior context this re-run rests on
- Previous TEST (EE 1538–1539, test-pillar/RESULT.md): unit 1896/0 green; Jenkins nova-fox-e2e #108 FAILURE, 264 passed / 1 failed, one new failure name: `fox vision: a familiar beyond subspace range stays dark`.
- Diagnosis (EE 1539–1540, ~/workspace/nova-fox-restructure/diagnosis-ee1539-foxvision108/RESULT.md): harness-premise timing flake established (unpinned spawn phase raced by 650ms subspace tick), deterministic regression excluded, THE PILLAR not on the code path. This re-run was therefore not blind.

## 1. Hub verification (verify.out, hub 2026-11-29T11:37:00-06:00, EE_NOW=1540)
- Fetch exit 0; branch exo.
- HEAD == origin/exo == ls-remote == `0cc9027b9e1162e278384f63aa605745214ad86e` ("demo100: THE PILLAR (monster stream) — build, unit 1896/0") — MATCH. HEAD has NOT moved beyond the feature commit.
- Diff `0cc9027..HEAD -- builds/demo100/` is empty (diff_exit=0, no file names) — demo100 as committed at 0cc9027 is what was tested. The STOP condition (demo100 differing from the feature commit) did NOT trigger, so Jenkins was triggered.
- Tracked dirty: **0** (untracked only: pre-existing demo28/74/75/76, hub-verify-ee1080-readonly.sh).
- builds/demo100 present — MATCH.
- demo100 index.html: **6,280,784 bytes**, sha256 `8941428b72735f8a70f60e0b1bb8883dd82da827eed3dc50f9fb48fa7cac7fe5` — MATCH to expected.
- `NF_SHIP_EE:1532` exactly **once** (stamp_count=1; stamp_all shows only NF_SHIP_EE:1532) — MATCH.
- REBASE-NEEDED: grep across top-level *.md in ~/nf-repo — total **0** (expected 0).
- Ports 9596–9615: all FREE in verify.out.

## 2. Unit (hub-side, builds/demo100, in verify.out)
- Command: `node test3.mjs`
- Result: **1896 passed, 0 failed**, exit code **0** — fully green, matching expected counts. Includes **43 pillar: checks**, all ok.

## 3. Jenkins e2e (Jenkins only, via REST, hub-side — triggered exactly once)
- Job: **nova-fox-e2e**, build **#109**, queue item **747**, trigger HTTP **201**.
- Auth: as `builders`, token read hub-side from `builders_api_token:` in /root/ldap-credentials.txt (token value never recorded; TOKEN_LEN:34).
- Jenkins base: `http://100.88.154.1:8080`.
- Params: TREE=builds/demo100, HARNESS=cdp_test3.mjs, PORT=**9596** (verified FREE for the full 9596–9615 range in verify.out, and re-verified FREE_SELECTED in trigger.out — first free port in range; build params in poll.out confirm PORT 9596).
- Pre-trigger job state: lastBuild 108, lastCompleted 108.
- Final result: **FAILURE**, duration **321,719 ms**.
- E2E-SUMMARY: **263 passed, 2 failed**.
- FAIL failure names (full list, from poll.out consoleText):
  1. `menu: a new game asks first — nothing is wiped yet`
  2. `menu: keeping playing disarms the gate, record intact`

## 4. Baseline comparison
- Lineage baseline: Jenkins nova-fox-e2e #107, **SUCCESS, 265 passed / 0 failed**, empty failure set.
- Previous run #108: **FAILURE, 264 passed / 1 failed**, failure set = {`fox vision: a familiar beyond subspace range stays dark`}.
- This re-run #109: **FAILURE, 263 passed / 2 failed**, failure set = {`menu: a new game asks first — nothing is wiped yet`, `menu: keeping playing disarms the gate, record intact`}.
- **The fox-vision name did NOT recur in #109** — it is absent from the #109 failure set. That is consistent with the EE 1539–1540 diagnosis (timing flake, not a deterministic regression). The conditional in the task brief — "if the same fox-vision name fails again, this is the item's SECOND TEST failure and the next step is an instrumentation BUILD" — did **not** trigger, and no instrumentation build was done (and none is prescribed here for these different names).
- New failure names vs baseline #107 (empty set): **2** — both `menu:` names above. Neither name was in #108's failure set either; they are new names in this run.
- Per the verdict rule (TEST GREEN only if unit fully green AND Jenkins SUCCESS with no new failure names vs baseline), any new failure name = TEST NOT GREEN. The failures are named here, not absorbed.

## Verdict

**TEST: NOT GREEN**

- Hub verification: all MATCH, HEAD unchanged at 0cc9027, demo100 diff vs HEAD empty, tracked dirty 0, REBASE-NEEDED 0, demo100 sha/size/stamp all match.
- Unit: 1896 passed / 0 failed, exit 0, including 43 pillar: checks — green.
- Jenkins nova-fox-e2e #109: FAILURE, 263 passed / 2 failed, duration 321,719 ms, queue 747, HTTP 201, PORT 9596.
- Blocking failures (new vs the #107 empty baseline): `menu: a new game asks first — nothing is wiped yet` and `menu: keeping playing disarms the gate, record intact`.
- The #108 fox-vision failure did not recur, supporting the flake diagnosis; but this re-run introduces two different new failure names, so THE PILLAR's TEST stage does not pass on this run either. This is the second consecutive TEST run for THE PILLAR that is not green, though with a different failure set than the first. Jenkins was triggered exactly once; no retry was made. Diagnosis/fix of the `menu:` failures is the coordinator's/next tick's work, not done here.
- EE at completion: **1541**.
