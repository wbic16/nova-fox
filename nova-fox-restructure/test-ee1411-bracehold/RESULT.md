# TEST EE 1411 — THE BRACEHOLD (demo81, monster stream) — RESULT: TEST GREEN

Hub-side only (aletheia-core, ~/nf-repo), via fleet-ssh pattern scripts in this dir, adapted from test-ee1399-harness24fix:
recon-unit.out / precheck.out / trigger.out / poll.out + hub-*.sh / run-*.sh.
Tick EE 1411 (recon hub time 2026-11-28T20:33:25-06:00, EE_NOW=1411). Completion EE: 1412.

## 1. Recon / verify (recon-unit.out) — all match, no stop condition
- HEAD: a8e152aba2ff0eb12135f1845c8b96f059cd914c ✓
- origin/exo: a8e152aba2ff0eb12135f1845c8b96f059cd914c ✓
- ls-remote origin exo: a8e152aba2ff0eb12135f1845c8b96f059cd914c ✓ (all three equal expected a8e152aba2ff0eb12135f1845c8b96f059cd914c)
- Commit log head: `a8e152a demo81: THE BRACEHOLD — new monster kind (monster stream, EE 1409 design)`; parent `f753cdc demo80: stamp NF_SHIP_EE:1405` ✓ (matches expected pushed range f753cdc..a8e152a)
- builds/demo81 present ✓
- builds/demo81/index.html sha256: ad232f8bfb3e8bd77300a4cfa6b69b1d4bf236ce14475d87bd21044680949600 (recorded; no expected sha was supplied for this tick)
- NF_SHIP_EE:1405 count exactly 1 ✓ (only stamp present; producer tree demo81 carries the inherited 1405 stamp, no restamp by this tick)
- Tracked-dirty count: 0 ✓ (untracked only: builds/demo28, demo74, demo75, demo76, hub-verify-ee1080-readonly.sh — pre-existing, untouched)
- REBASE-NEEDED explicit counts: 0 in hub ~/nf-repo *.md, 0 in hub home *.md (max-depth 2) ✓

## 2. Unit (recon-unit.out, hub-side `node test3.mjs` in ~/nf-repo/builds/demo81)
- Exit 0. **1410 passed / 0 failed** ✓ (matches expectation)

## 3. Jenkins e2e — exactly ONE trigger (Jenkins only; cdp_test3.mjs never run directly)
- Pre-check (precheck.out): TOKEN_LEN 34 (token read hub-side from `builders_api_token:` in /root/ldap-credentials.txt; value never recorded), queue_count 0, busyExecutors 0 / total 38, job inQueue=false, lastBuild #73 SUCCESS (TREE=builds/demo80, PORT=9553), lastCompletedBuild 73, nextBuildNumber 74. Port **9569** verified FREE hub-side and used.
- Trigger (trigger.out): HTTP **201**, queue item **667**, parameters TREE=builds/demo81, HARNESS=cdp_test3.mjs, PORT=9569.
- Build: job **nova-fox-e2e**, build **#74**.
- Result (poll.out): **SUCCESS**, duration **366713 ms** (~6m07s), timestamp 1795919685191. Console: 301 lines / 24869 bytes (hub copy /tmp/nf1411-console.txt).
- **E2E-SUMMARY: 265 passed, 0 failed** (verbatim: `[2026-11-29T02:40:51.850Z] E2E-SUMMARY: 265 passed, 0 failed`)

## 4. FAIL lines
- None. `grep -E "FAIL"` over the console returned no lines (fail_grep_exit=1).

## 5. Bracehold console evidence (poll.out)
- The literal string `bracehold` does NOT appear in the Jenkins console (count 0, case-insensitive; bracehold_grep_exit=1).
- Brace/hold-related console lines are all pre-existing checks, none bracehold-specific:
  - `ok  the ward holds at spawn (feedback #4)`
  - `ok  first strike lands and the wisp holds (hp 2 -> 1)`
  - `ok  hidden tab: the voice holds — the beat is back at the queue's head, whole`
  - `ok  form: the editor's hard stop refuses to hold past the ceiling`
- Interpretation: THE BRACEHOLD added **no e2e checks** — the e2e total is unchanged at 265 (same as baseline #73/#71). Its coverage in this TEST is unit-side: the unit suite passed 1410/0 in builds/demo81. No bracehold-named e2e failure exists.

## 6. Baseline comparison
- Lineage baseline: Jenkins #73 (demo80 consumer re-gate) 265 passed / 0 failed and #71 265 passed / 0 failed — failure-name set EMPTY.
- This run (#74, demo81): 265 passed / 0 failed — identical counts to baseline; e2e check total did NOT increase (bracehold added no e2e checks).
- **New failure names vs baseline: none.**

## 7. Verdict: TEST GREEN
- Unit fully green ✓ (1410/0, exit 0); e2e introduces NO new failure names vs the empty baseline set ✓ (265/0, Jenkins SUCCESS).
- This is NOT a failure — plainly: this TEST does **not** count as THE BRACEHOLD's first TEST failure.
- No infra failure: the job ran, completed, and reported counts normally.
- Item THE BRACEHOLD is ready for the MERGE-READY stage by the coordinator/producer. No staging, stamp, merge, or push performed by this TEST tick.

## Hard limits observed
No code edits, no git commit/push/merge, no NF_SHIP_EE stamp, no staging to awsbox, no webroot contact, no Jenkins restart/reload/install, exactly one Jenkins trigger (no re-runs), cdp_test3.mjs never run directly, DEV-LOOP-LOG.md / MEMORY.md / dated memory notes not edited.
Completion EE: 1412.
