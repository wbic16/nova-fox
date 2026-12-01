# TEST — THE PILLAR (monster stream) — demo101 (menu-gate pin build) — RESULT

TEST stage only, hub-side only on aletheia-core in ~/nf-repo (wbic16/nova-fox@exo).
No code edits, no commits/pushes, no merge, no stamp, no staging, no awsbox contact, no PR merges, nothing forced.
E2E via Jenkins only — cdp_test3.mjs was never run directly. Jenkins triggered exactly once; no retry.
Evidence dir: ~/workspace/nova-fox-restructure/test-pillar-demo101-ee1544/
Evidence files: verify.out, trigger.out, poll.out; hub-verify.sh / hub-trigger.sh / hub-poll.sh / run.sh are the exact scripts used (adapted from test-pillar-rerun-ee1540/, tmp-file prefixes nf-pillar101-*; token value never recorded, only TOKEN_LEN:34 in trigger.out).
Feature commit: 615cbf1b1b7c3a53a1b8b448841a82e0a9c01d37 (parent 0cc9027; harness-only: only cdp_test3.mjs differs from demo100; game bytes identical).
EE at start: **1544** (local sample unix 1795975427 at task start; hub verify recorded EE_NOW=1544 at 2026-11-29T12:04:39-06:00, unix 1795975479).
EE at completion: **1545** (poll end: unix 1795975940, EE_NOW=1545 at 2026-11-29T12:12:20-06:00; floor((1795975940−1795327200)/420)+1 = 1545).

## Prior context
- Jenkins #108 (demo100): FAILURE 264/1 — `fox vision: a familiar beyond subspace range stays dark` (diagnosed EE 1539–1540 as harness-premise timing flake).
- Jenkins #109 (demo100): FAILURE 263/2 — both `menu:` names (diagnosed EE 1542 as the EE 1530 monotonic-recordStandings race against the fixed 4242 pin).
- This build (EE 1543 BUILD): menu-gate premise now sets standings best = scoreNow()+100000 (menuPin) instead of literal 4242; the two menu checks assert against menuPin with diagnostic detail strings (armed/lsBest/memBest/score/pin).
- Lineage baseline: Jenkins #107 SUCCESS 265/0, empty failure set.

## 1. Hub verification (verify.out, hub 2026-11-29T12:04:39-06:00, EE_NOW=1544)
- Fetch exit 0; branch exo.
- HEAD == origin/exo == ls-remote == `615cbf1b1b7c3a53a1b8b448841a82e0a9c01d37` ("demo101: THE PILLAR — menu-gate harness pin/instrumentation build (harness-only, game bytes identical to demo100)") — MATCH. HEAD has NOT moved.
- Diff `615cbf1..HEAD -- builds/demo101/` is empty (diff_exit=0, no file names) — demo101 as committed at 615cbf1 is what was tested. STOP condition did NOT trigger, so Jenkins was triggered.
- Tracked dirty: **0** (untracked only: pre-existing demo28/74/75/76, hub-verify-ee1080-readonly.sh).
- builds/demo101 present — MATCH.
- demo101 index.html: **6,280,784 bytes**, sha256 `8941428b72735f8a70f60e0b1bb8883dd82da827eed3dc50f9fb48fa7cac7fe5` — MATCH to expected.
- `NF_SHIP_EE:1532` exactly **once** (stamp_count=1; stamp_all shows only NF_SHIP_EE:1532) — MATCH (inherited, producer tree, NOT stamped by this build).
- REBASE-NEEDED: grep across top-level *.md in ~/nf-repo — total **0** (expected 0).
- Ports 9596–9615: all FREE in verify.out.

## 2. Unit (hub-side, builds/demo101, in verify.out)
- Command: `node test3.mjs`
- Result: **1896 passed, 0 failed**, exit code **0** — fully green, matching the build-time counts. Includes **43 pillar: checks**, all ok.

## 3. Jenkins e2e (Jenkins only, via REST, hub-side — triggered exactly once)
- Job: **nova-fox-e2e**, build **#110**, queue item **749**, trigger HTTP **201**.
- Auth: as `builders`, token read hub-side from `builders_api_token:` in /root/ldap-credentials.txt (token value never recorded; TOKEN_LEN:34).
- Jenkins base: `http://100.88.154.1:8080`.
- Params: TREE=builds/demo101, HARNESS=cdp_test3.mjs, PORT=**9596** (verified FREE for the full 9596–9615 range in verify.out, and re-verified FREE_SELECTED in trigger.out — first free port in range; build params in poll.out confirm PORT 9596).
- Pre-trigger job state: lastBuild 109, lastCompleted 109.
- Final result: **FAILURE**, duration **366,780 ms**.
- E2E-SUMMARY: **262 passed, 3 failed**.
- FAIL failure names (full list, verbatim from poll.out consoleText):
  1. `strike hint: the Shadow falls to the fox's own strike`
  2. `strike hint: the vanquish ends the encounter, and the cap fades`
  3. `fox vision: out of phase, the Keeper is not seen the ordinary way`
- No `menu:` failure occurred in this run, so no menu diagnostic detail string (armed/lsBest/memBest/score/pin) exists to quote — the menu checks passed.

## 4. Baseline comparison
- Lineage baseline: Jenkins nova-fox-e2e #107, **SUCCESS, 265 passed / 0 failed**, empty failure set.
- This run #110: **FAILURE, 262 passed / 3 failed**, failure set = {`strike hint: the Shadow falls to the fox's own strike`, `strike hint: the vanquish ends the encounter, and the cap fades`, `fox vision: out of phase, the Keeper is not seen the ordinary way`}.
- New failure names vs baseline #107 (empty set): **3** — all three names above.
- (a) Menu recurrence? **No.** Neither `menu:` name (`menu: a new game asks first — nothing is wiped yet`, `menu: keeping playing disarms the gate, record intact`) recurred in #110 despite — consistent with the menuPin fix working for those checks on this run. The menu-gate pin's target failures are absent.
- (b) #108 fox-vision recurrence? **No.** The #108 name `fox vision: a familiar beyond subspace range stays dark` did NOT recur in #110. A different fox-vision name did fail: `fox vision: out of phase, the Keeper is not seen the ordinary way` — that is a distinct name, counted as a new failure name vs baseline, not a recurrence of the #108 name.
- Per the verdict rule (TEST GREEN only if unit fully green AND Jenkins SUCCESS with zero new failure names vs baseline), any new failure name = TEST NOT GREEN. The failures are named here, not absorbed.

## Verdict

**TEST: NOT GREEN**

- Hub verification: all MATCH, HEAD unchanged at 615cbf1, demo101 diff vs HEAD empty, tracked dirty 0, REBASE-NEEDED 0, demo101 sha/size/stamp all match.
- Unit: 1896 passed / 0 failed, exit 0, including 43 pillar: checks — green.
- Jenkins nova-fox-e2e #110: FAILURE, 262 passed / 3 failed, duration 366,780 ms, queue 749, HTTP 201, PORT 9596.
- Blocking failures (new vs the #107 empty baseline): `strike hint: the Shadow falls to the fox's own strike`; `strike hint: the vanquish ends the encounter, and the cap fades`; `fox vision: out of phase, the Keeper is not seen the ordinary way`.
- Positive signals in this run: neither `menu:` name recurred (pin target absent), and the #108 fox-vision name did not recur. Those do not make the run green — three different new failure names block it.
- Jenkins was triggered exactly once; no retry was made. Diagnosis/fix of the strike-hint and out-of-phase fox-vision failures is the coordinator's/next tick's work, not done here.
- EE at completion: **1545**.
