# TEST — THE PILLAR (monster stream) — demo102 (harness pin/instrumentation build) — RESULT

TEST stage only, hub-side only on aletheia-core in ~/nf-repo (wbic16/nova-fox@exo).
No code edits, no commits/pushes, no merge, no stamp, no staging, no awsbox contact, no PR merges, nothing forced.
E2E via Jenkins only — cdp_test3.mjs was never run directly. Jenkins triggered exactly once; no retry.
Evidence dir: ~/workspace/nova-fox-restructure/test-pillar-demo102-ee1548/
Evidence files: verify.out, trigger.out, poll.out; hub-verify.sh / hub-trigger.sh / hub-poll.sh / run.sh are the exact scripts used (adapted from test-pillar-demo101-ee1544/, tmp-file prefixes nf-pillar102-*; token value never recorded, only TOKEN_LEN:34 in trigger.out).
Feature commit: f3aaf6dd530ab4ba20d0cbd69ab45a40de526813 (parent 615cbf1; harness-only pin/instrumentation build: only builds/demo102/cdp_test3.mjs differs from demo101; all other files byte-identical to demo101).
EE at start: **1547** (local sample unix 1795976890 at task start; hub verify recorded EE_NOW=1547 at 2026-11-29T12:28:40-06:00, unix 1795976920).
EE at completion: **1549** (poll end: unix 1795977417, EE_NOW=1549 at 2026-11-29T12:36:57-06:00; floor((1795977417−1795327200)/420)+1 = 1549).

## Prior context
- Lineage baseline: Jenkins #107 SUCCESS 265/0, empty failure set.
- Jenkins #108 (demo100): FAILURE 264/1 — `fox vision: a familiar beyond subspace range stays dark`.
- Jenkins #109 (demo100): FAILURE 263/2 — both `menu:` names.
- Jenkins #110 (demo101): FAILURE 262/3 — `strike hint: the Shadow falls to the fox's own strike`; `strike hint: the vanquish ends the encounter, and the cap fades`; `fox vision: out of phase, the Keeper is not seen the ordinary way`. Menu names did NOT recur in #110.
- This build (demo102) harness changes vs demo101: (1) fox-vision out-of-phase leg premise-pin (engaged=false; aggro=false; phase=1; boss.state="guard") + detail string; (2) strike kill loop iteration counter + detail strings on strike checks 1 and 2.

## 1. Hub verification (verify.out, hub 2026-11-29T12:28:40-06:00, EE_NOW=1547)
- Fetch exit 0; branch exo.
- HEAD == origin/exo == ls-remote == `f3aaf6dd530ab4ba20d0cbd69ab45a40de526813` ("demo102: THE PILLAR — harness pin/instrumentation build (fox-vision engagement pin + strike detail; harness-only, game bytes identical to demo101)") — MATCH. HEAD is exactly the expected commit.
- Diff `HEAD -- builds/demo102/` is empty (diff_exit=0, no file names; demo102 git status clean) — demo102 tree does NOT differ from its committed state at HEAD. STOP condition did NOT trigger, so Jenkins was triggered.
- Tracked dirty: **0** (untracked only: pre-existing demo28/74/75/76, hub-verify-ee1080-readonly.sh).
- builds/demo102 present — MATCH.
- demo102 index.html: **6,280,784 bytes**, sha256 `8941428b72735f8a70f60e0b1bb8883dd82da827eed3dc50f9fb48fa7cac7fe5` — MATCH to expected.
- `NF_SHIP_EE:1532` exactly **once** (stamp_count=1; stamp_all shows only NF_SHIP_EE:1532) — MATCH (inherited, producer tree, NOT stamped by this test).
- demo102 cdp_test3.mjs sha256 `cf05b16a4e770d78db4657a9a5441cfee85aea5dde7812e4192be852c4406df1` — MATCH to expected.
- REBASE-NEEDED: grep across top-level *.md in ~/nf-repo — total **0** (expected 0).
- Ports 9596–9615: all FREE in verify.out.

## 2. Unit (hub-side, builds/demo102, in verify.out)
- Command: `node test3.mjs`
- Result: **1896 passed, 0 failed**, exit code **0** — fully green, matching expected counts. Includes **43 pillar: checks**, all ok.

## 3. Jenkins e2e (Jenkins only, via REST, hub-side — triggered exactly once)
- Job: **nova-fox-e2e**, build **#111**, queue item **751**, trigger HTTP **201**.
- Auth: as `builders`, token read hub-side from `builders_api_token:` in /root/ldap-credentials.txt (token value never recorded; TOKEN_LEN:34).
- Jenkins base: `http://100.88.154.1:8080`.
- Params: TREE=builds/demo102, HARNESS=cdp_test3.mjs, PORT=**9596** (verified FREE for the full 9596–9615 range in verify.out, and re-verified FREE_SELECTED in trigger.out — first free port in range; build params in poll.out confirm PORT 9596).
- Pre-trigger job state: lastBuild 110, lastCompleted 110.
- Final result: **FAILURE**, duration **381,954 ms**.
- E2E-SUMMARY: **264 passed, 1 failed**.
- FAIL failure names (full list, verbatim from poll.out consoleText, including the new instrumentation detail string exactly as printed):
  1. `fox vision: out of phase, the Keeper is not seen the ordinary way engaged=true bossState=stalk monsterVisible=true familiarSeen=true`
  - Failure name proper: `fox vision: out of phase, the Keeper is not seen the ordinary way`
  - Detail string printed on the FAIL line (verbatim): `engaged=true bossState=stalk monsterVisible=true familiarSeen=true`
  - Note on the detail: the demo102 premise-pin intended engaged=false and boss.state="guard" for this leg; the FAIL-line detail instead reports engaged=true and bossState=stalk at check time, with monsterVisible=true and familiarSeen=true. That is what the instrumentation printed; no diagnosis is made in this TEST tick.
- No strike check failed in this run, so no strike detail strings (kill-loop iteration counter details on strike checks 1 and 2) were printed on FAIL lines — the strike checks passed.

## 4. Baseline comparison
- Lineage baseline: Jenkins nova-fox-e2e #107, **SUCCESS, 265 passed / 0 failed**, empty failure set.
- This run #111: **FAILURE, 264 passed / 1 failed**, failure set = {`fox vision: out of phase, the Keeper is not seen the ordinary way`}.
- New failure names vs baseline #107 (empty set): **1** — the out-of-phase fox-vision name above.
- Vs #110's failure set ({strike ×2, out-of-phase fox-vision}):
  - (a) Menu recurrence? **No.** Neither `menu:` name recurred in #111 (they also did not recur in #110).
  - (b) #108 fox-vision name recurrence? **No.** The #108 name `fox vision: a familiar beyond subspace range stays dark` did NOT recur in #111.
  - (c) Out-of-phase name recurrence? **Yes.** `fox vision: out of phase, the Keeper is not seen the ordinary way` recurred in #111 — it is the run's sole failure, now carrying the detail string `engaged=true bossState=stalk monsterVisible=true familiarSeen=true`.
  - (d) Strike names recurrence? **No.** Neither `strike hint: the Shadow falls to the fox's own strike` nor `strike hint: the vanquish ends the encounter, and the cap fades` recurred in #111; both strike checks passed, so their new detail strings do not appear.
- Per the verdict rule (TEST GREEN only if unit fully green AND Jenkins SUCCESS with zero new failure names vs baseline), one new failure name = TEST NOT GREEN. The failure is named here, not absorbed.

## Verdict

**TEST: NOT GREEN**

- Hub verification: all MATCH, HEAD == origin/exo == ls-remote == f3aaf6dd530ab4ba20d0cbd69ab45a40de526813, demo102 diff vs HEAD empty, tracked dirty 0, REBASE-NEEDED 0, demo102 index sha/size/stamp and cdp_test3.mjs sha all match.
- Unit: 1896 passed / 0 failed, exit 0, including 43 pillar: checks — green.
- Jenkins nova-fox-e2e #111: FAILURE, 264 passed / 1 failed, duration 381,954 ms, queue 751, HTTP 201, PORT 9596.
- Blocking failure (new vs the #107 empty baseline): `fox vision: out of phase, the Keeper is not seen the ordinary way` — FAIL-line detail verbatim: `engaged=true bossState=stalk monsterVisible=true familiarSeen=true`.
- Positive signals in this run: neither strike name recurred (strike checks passed), neither `menu:` name recurred, and the #108 fox-vision name did not recur. Those do not make the run green — one new failure name vs baseline blocks it.
- Jenkins was triggered exactly once; no retry was made. Diagnosis/fix of the out-of-phase fox-vision failure is the coordinator's/next tick's work, not done here.
- EE at completion: **1549**.
