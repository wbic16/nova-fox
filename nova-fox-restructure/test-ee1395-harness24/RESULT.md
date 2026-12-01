# TEST EE 1395 — #24 harness hardening (demo78, engine stream) — RESULT: FAIL

Hub-side only (aletheia-core, ~/nf-repo), via fleet-ssh pattern scripts in this dir:
recon-unit.out / precheck.out / precheck2.out / trigger.out / poll.out / console-detail.out + hub-*.sh / run-*.sh.
Tick EE 1395 (recon hub time 2026-11-28T18:40:17-06:00, EE_NOW=1395).

## 1. Recon / verify (recon-unit.out) — all match, no stop condition
- HEAD: 92682420128ac7fb9410793a499fb5cd679754cf ✓ (expected demo78 build commit, EE 1394)
- builds/demo78 present ✓
- builds/demo78/index.html sha256: 38eebf39618291f09853dd09b8232868293125e567eab525d312224985720b3f ✓ (matches expected)
- NF_SHIP_EE:1390 exactly once ✓ (only stamp present; no restamp by this tick)
- Tracked-dirty count: 0 ✓ (untracked only: builds/demo28, demo74, demo75, demo76, hub-verify-ee1080-readonly.sh — pre-existing, untouched)

## 2. Unit (recon-unit.out, hub-side `node test3.mjs` in ~/nf-repo/builds/demo78)
- Exit 0. **1350 passed / 0 failed** ✓ (matches expectation)

## 3. Jenkins e2e — exactly ONE trigger (Jenkins only; cdp_test3.mjs never run directly)
- Pre-check (precheck.out / precheck2.out): queue_count 0, busyExecutors 0, job inQueue=false, lastBuild #69 SUCCESS (TREE=builds/demo77, PORT=9551), nextBuildNumber 70. No demo78 build queued or running — no duplicate risk. Port 9561 verified FREE hub-side.
- Trigger (trigger.out): HTTP 201, queue item **659**, token read hub-side from `builders_api_token:` in /root/ldap-credentials.txt (length 34; value never recorded).
- Build: job **nova-fox-e2e**, build **#70**, parameters TREE=builds/demo78, HARNESS=cdp_test3.mjs, PORT=9561.
- Result (poll.out): **FAILURE**, duration **501772 ms** (~8m22s), timestamp 1795912934844. Console: 305 lines / 25004 bytes (hub copy /tmp/nf1395-70-console.txt).
- **E2E-SUMMARY: 260 passed, 5 failed**

## 4. FAIL check names verbatim (all 5)
1. `the touch tests cross to Ashfall (a fresh realm for the flip button)` — detail: `nova`
2. `touch: the flip button turns down upside down`
3. `touch: the fox lands on the new ceiling` — detail: `17.0001`
4. `touch: the correction window stands open over the fox's own fresh shift` — detail: `{"dir":1,"known":4,"allowed":false,"correction":false}`
5. `touch: a second flip is refused — the realm's shift is spent for today (demo10)` — detail: `{"dir":1,"known":4,"allowed":false,"correction":false}`

## 5. The #24 leg (console-detail.out, console lines 113–115)
- Line 113: `.. fight #24: audio ctx at the hit: running`
- Line 114: `.. fight #24: damage source: dwell contact with surface #1 at (-9, -24) ctx: running` — the EE 1394 damage-source attribution fires, naming the dwell-contact surface.
- Line 115: `ok  the landed hit sounds the contact noise, not a voice (feedback #24)` — **the leg PASSED**.
- Detail note: the console's ok line for this leg carries **no** `noises X -> Y` / `src=...` suffix — `grep noises` and `grep src=` over the full console return nothing. The pass is real (the hardened waitFor gate is what the check asserts), but the reported detail string is not present in the Jenkins console output for a passing check; the only #24 detail in evidence is the damage-source line above.

## 6. Baseline comparison
- Lineage baseline (Jenkins #57/#59/#64/#68/#69): 265 passed / 0 failed, failure-name set EMPTY.
- This run (#70, demo78): 260 passed / 5 failed.
- **New failure names vs baseline: the 5 touch/flip names in §4 — all new** (baseline set was empty).

## 7. Verdict: TEST FAIL
- Unit fully green ✓ (1350/0); #24 leg passed ✓; but e2e introduces 5 new failure names vs the empty baseline set ✗.
- Per the tick's verdict rule (PASS requires no new failure names), this is a **TEST FAIL**, charged to the build's e2e failure set — the touch/flip family — not to the #24 harness change, whose target leg passed with its new attribution line firing.
- No staging, no stamp, no merge performed (TEST stage, producer side).

## Hard limits observed
No code edits anywhere, no git commit/push/merge, no NF_SHIP_EE stamp, no staging to awsbox, no webroot contact, no Jenkins restart/reload/install, exactly one Jenkins trigger.
