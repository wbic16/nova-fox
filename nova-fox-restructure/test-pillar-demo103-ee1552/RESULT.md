# TEST — THE PILLAR (monster stream) — demo103 (harness-only pin build) — RESULT

TEST stage only, hub-side only on aletheia-core in ~/nf-repo (wbic16/nova-fox@exo).
No code edits, no commits/pushes, no merge, no stamp, no staging, no awsbox contact, no PR merges, nothing forced.
E2E via Jenkins only — cdp_test3.mjs was never run directly. Jenkins triggered exactly once; no retry.
Evidence dir: ~/workspace/nova-fox-restructure/test-pillar-demo103-ee1552/
Evidence files: verify.out, trigger.out, poll.out (first poll, interrupted locally by SIGTERM while build still running — see note), poll2.out (completed poll); hub-verify.sh / hub-trigger.sh / hub-poll.sh / run.sh are the exact scripts used (adapted from test-pillar-demo102-ee1548/, tmp-file prefixes nf-pillar103-*; token value never recorded, only TOKEN_LEN:34 in trigger.out).
Feature commit: 2bb1abd5dc7d884f5f117f6d5cc306b073bcd68b (parent f3aaf6d; harness-only: only builds/demo103/cdp_test3.mjs differs from demo102 — fox-vision single-evaluate pin, guard reset dropped, glimpses fold; game bytes identical to demo102).
EE at start: **1552** (hub verify recorded EE_NOW=1552 at 2026-11-29T12:57:35-06:00, unix 1795978655; floor((1795978655−1795327200)/420)+1 = 1552).
EE at completion: **1553** (poll end: unix 1795979378, EE_NOW=1553 at 2026-11-29T13:09:38-06:00).

## Prior context
- Lineage baseline: Jenkins #107 SUCCESS 265/0, empty failure set.
- Jenkins #108 (demo100): FAILURE 264/1 — `fox vision: a familiar beyond subspace range stays dark`.
- Jenkins #109 (demo100): FAILURE 263/2 — both `menu:` names.
- Jenkins #110 (demo101): FAILURE 262/3 — `strike hint: the Shadow falls to the fox's own strike`; `strike hint: the vanquish ends the encounter, and the cap fades`; `fox vision: out of phase, the Keeper is not seen the ordinary way`. Menu names did NOT recur in #110.
- Jenkins #111 (demo102): FAILURE 264/1 — `fox vision: out of phase, the Keeper is not seen the ordinary way` with detail `engaged=true bossState=stalk monsterVisible=true familiarSeen=true`. Strike names did NOT recur; menu names did NOT recur; #108 name did NOT recur.
- This build (demo103) harness changes vs demo102: fox-vision single-evaluate pin, guard reset dropped, glimpses fold (harness-only).

## 1. Hub verification (verify.out, hub 2026-11-29T12:57:35-06:00, EE_NOW=1552)
- Fetch exit 0; branch exo.
- HEAD == origin/exo == ls-remote == `2bb1abd5dc7d884f5f117f6d5cc306b073bcd68b` ("demo103: THE PILLAR — harness pin build (fox-vision single-evaluate pin, drop guard reset, glimpses fold; harness-only, game bytes identical to demo102)") — MATCH. HEAD is exactly the expected commit.
- Diff `HEAD -- builds/demo103/` is empty (diff_exit=0, no file names; demo103 git status clean) — demo103 tree does NOT differ from its committed state at HEAD. STOP condition did NOT trigger, so Jenkins was triggered.
- Tracked dirty: **0** (untracked only: pre-existing demo28/74/75/76, hub-verify-ee1080-readonly.sh).
- builds/demo103 present — MATCH.
- demo103 index.html: **6,280,784 bytes**, sha256 `8941428b72735f8a70f60e0b1bb8883dd82da827eed3dc50f9fb48fa7cac7fe5` — MATCH to expected (byte-identical to demo102).
- `NF_SHIP_EE:1532` exactly **once** (stamp_count=1; stamp_all shows only NF_SHIP_EE:1532) — MATCH (inherited, producer tree, NOT stamped by this test).
- demo103 cdp_test3.mjs sha256 `9b2462eea6606b265ac43e9b8620dbdf59c51d39453bdc17db9472cd62591d3c` — MATCH to expected.
- REBASE-NEEDED: grep across top-level *.md in ~/nf-repo — total **0** (expected 0).
- Ports 9596–9615: all FREE in verify.out.

## 2. Unit (hub-side, builds/demo103, in verify.out)
- Command: `node test3.mjs`
- Result: **1896 passed, 0 failed**, exit code **0** — fully green, matching expected counts. Includes **43 pillar: checks**, all ok.

## 3. Jenkins e2e (Jenkins only, via REST, hub-side — triggered exactly once)
- Job: **nova-fox-e2e**, build **#112**, queue item **753**, trigger HTTP **201**.
- Auth: as `builders`, token read hub-side from `builders_api_token:` in /root/ldap-credentials.txt (token value never recorded; TOKEN_LEN:34).
- Jenkins base: `http://100.88.154.1:8080`.
- Params: TREE=builds/demo103, HARNESS=cdp_test3.mjs, PORT=**9596** (verified FREE for the full 9596–9615 range in verify.out, and re-verified FREE_SELECTED in trigger.out — first free port in range; build params in poll2.out confirm PORT 9596).
- Pre-trigger job state: lastBuild 111, lastCompleted 111.
- Final result: **SUCCESS**, duration **472,485 ms**.
- E2E-SUMMARY: **265 passed, 0 failed**.
- FAIL failure names: **none** — the FAIL grep over the full consoleText returned no lines (fail_grep_exit=1, empty set).
- Poll note: the first poll invocation (poll.out) was killed locally by SIGTERM after ~3.5 min while the build was still running (14 "building True" lines recorded); polling was resumed with the same hub-poll.sh against the same build #112 (poll2.out) — this was a poll continuation only, NOT a second trigger. Jenkins was triggered exactly once.

## 4. Baseline comparison
- Lineage baseline: Jenkins nova-fox-e2e #107, **SUCCESS, 265 passed / 0 failed**, empty failure set.
- This run #112: **SUCCESS, 265 passed / 0 failed**, empty failure set.
- New failure names vs baseline #107 (empty set): **0** — none.
- Recurrence checks against prior failure sets:
  - (a) #111 set {`fox vision: out of phase, the Keeper is not seen the ordinary way`}: **did NOT recur** — the out-of-phase fox-vision check passed in #112.
  - (b) #110 set {`strike hint: the Shadow falls to the fox's own strike`, `strike hint: the vanquish ends the encounter, and the cap fades`, out-of-phase fox-vision}: **none recurred**.
  - (c) Menu names (#109 set): **did NOT recur**.
  - (d) #108 name `fox vision: a familiar beyond subspace range stays dark`: **did NOT recur**.
- Per the verdict rule (TEST GREEN only if unit fully green AND Jenkins SUCCESS with zero new failure names vs baseline), all conditions are met.

## Verdict

**TEST: GREEN**

- Hub verification: all MATCH, HEAD == origin/exo == ls-remote == 2bb1abd5dc7d884f5f117f6d5cc306b073bcd68b, demo103 diff vs HEAD empty, tracked dirty 0, REBASE-NEEDED 0, demo103 index sha/size/stamp and cdp_test3.mjs sha all match.
- Unit: 1896 passed / 0 failed, exit 0, including 43 pillar: checks — green.
- Jenkins nova-fox-e2e #112: SUCCESS, 265 passed / 0 failed, duration 472,485 ms, queue 753, HTTP 201, PORT 9596 — zero new failure names vs the #107 baseline (empty set vs empty set), and no recurrence of the #111, #110, #109, or #108 failure names.
- Jenkins was triggered exactly once; no retry was made.
- EE at completion: **1553**.
