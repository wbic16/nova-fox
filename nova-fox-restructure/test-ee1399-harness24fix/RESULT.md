# TEST EE 1399 — #24 harness hardening FIX (demo79, engine stream) — RESULT: TEST GREEN

Hub-side only (aletheia-core, ~/nf-repo), via fleet-ssh pattern scripts in this dir:
recon-unit.out / precheck.out / trigger.out / poll.out / console-detail.out + hub-*.sh / run-*.sh.
Tick EE 1399 (recon hub time 2026-11-28T19:08:08-06:00, EE_NOW=1399). Completion EE: 1400.

## 1. Recon / verify (recon-unit.out) — all match, no stop condition
- HEAD: 9b41c256db8159f1dd8ba7be5f439fcadcf98a4c ✓
- origin/exo: 9b41c256db8159f1dd8ba7be5f439fcadcf98a4c ✓
- ls-remote origin exo: 9b41c256db8159f1dd8ba7be5f439fcadcf98a4c ✓ (all three equal expected)
- Commit log head: `9b41c25 demo79: #24 harness fix (EE 1398) — touch-crossing per-attempt instrumentation (realm/pos/yaw/rift/transit/dead/gravDir), yaw=0/pitch=0 after teleportTo(8,8) before 1-4-9, per-attempt patience 60s (walkThroughRift parity) + early abort only when no rift ever armed (cdp_test3.mjs only, copied from demo78)`
- builds/demo79 present ✓
- builds/demo79/index.html sha256: 38eebf39618291f09853dd09b8232868293125e567eab525d312224985720b3f ✓ (matches expected)
- NF_SHIP_EE:1390 count exactly 1 ✓ (only stamp present; no restamp by this tick)
- Tracked-dirty count: 0 ✓ (untracked only: builds/demo28, demo74, demo75, demo76, hub-verify-ee1080-readonly.sh — pre-existing, untouched)
- REBASE-NEEDED flags: explicit count 0 in hub ~/nf-repo *.md, explicit count 0 in hub home *.md (max-depth 2) ✓
- Note on delta check: `git diff --name-only 9268242..HEAD` lists the whole builds/demo79 tree because demo79 is a new copied tree in that commit; the commit message and coordinator context state the only content change vs demo78 is builds/demo79/cdp_test3.mjs. This was not treated as a mismatch.

## 2. Unit (recon-unit.out, hub-side `node test3.mjs` in ~/nf-repo/builds/demo79)
- Exit 0. **1350 passed / 0 failed** ✓ (matches expectation)

## 3. Jenkins e2e — exactly ONE trigger (Jenkins only; cdp_test3.mjs never run directly)
- Pre-check (precheck.out): TOKEN_LEN 34 (token read hub-side from `builders_api_token:` in /root/ldap-credentials.txt; value never recorded), queue_count 0, busyExecutors 0 / total 38, job inQueue=false, lastBuild #70 FAILURE (TREE=builds/demo78, PORT=9561), lastCompletedBuild 70, nextBuildNumber 71. Port **9569** verified FREE hub-side and used.
- Trigger (trigger.out): HTTP **201**, queue item **661**, parameters TREE=builds/demo79, HARNESS=cdp_test3.mjs, PORT=9569.
- Build: job **nova-fox-e2e**, build **#71**.
- Result (poll.out): **SUCCESS**, duration **381713 ms** (~6m22s), timestamp 1795914569941. Console: 301 lines / 24867 bytes (hub copy /tmp/nf1399-console.txt).
- **E2E-SUMMARY: 265 passed, 0 failed** (verbatim)

## 4. FAIL lines
- None. `grep -E "FAIL"` over the console returned no lines (fail_grep_exit=1).

## 5. The #24 leg (poll.out, console lines 113–115)
- Line 114: `.. fight #24: damage source: dwell contact with surface #1 at (-9, -24) ctx: running`
- Line 115: `ok  the landed hit sounds the contact noise, not a voice (feedback #24)` — **the #24 leg PASSED**.

## 6. Touch-crossing leg + touchSnap instrumentation evidence (poll.out + console-detail.out)
- Touch-crossing leg PASSED: console line 170: `ok  the touch tests cross to Ashfall (a fresh realm for the flip button)`
- The literal string `touchSnap` does NOT appear in the Jenkins console (count 0, case-insensitive) — `touchSnap` is the internal async function name in builds/demo79/cdp_test3.mjs (defined line 1424, called lines 1438/1461). Its emitted console lines are the `touch crossing attempt …` lines, which DID fire:
  - Line 168: `.. touch crossing attempt 1 start: {"realm":"nova","pos":{"x":8.5,"y":18,"z":8.5},"yaw":0,"rift":false,"transit":false,"dead":false,"gravDir":1}`
  - Line 169: `.. touch crossing attempt 1 exit crossed=true riftArmed=true: {"realm":"ashfall","pos":{"x":8.5,"y":16,"z":8.08},"yaw":0,"rift":true,"transit":false,"dead":false,"gravDir":1}`
  - These show yaw=0 heading control in effect, riftArmed=true (so the touchRiftArmed-gated early abort did not fire), and a successful cross to Ashfall on attempt 1.
- All five touch/flip names that failed in #70 now PASS as `ok` (console lines 170, 176–179):
  1. `the touch tests cross to Ashfall (a fresh realm for the flip button)` — ok
  2. `touch: the flip button turns down upside down` — ok
  3. `touch: the fox lands on the new ceiling` — ok
  4. `touch: the correction window stands open over the fox's own fresh shift` — ok
  5. `touch: a second flip is refused — the realm's shift is spent for today (demo10)` — ok
- None of the #70 failure names recur as failures; the failure-name set for #71 is EMPTY.

## 7. Baseline comparison
- Lineage baseline (Jenkins #57/#59/#64/#68/#69): 265 passed / 0 failed, failure-name set EMPTY.
- Prior TEST EE 1395 (#70, demo78): 260/5, 5 new touch/flip names — that was this item's FIRST TEST failure.
- This run (#71, demo79): 265 passed / 0 failed — identical to baseline.
- **New failure names vs baseline: none.**

## 8. Verdict: TEST GREEN
- Unit fully green ✓ (1350/0, exit 0); e2e introduces NO new failure names vs the empty baseline set ✓ (265/0, Jenkins SUCCESS).
- This is NOT a failure — plainly: this TEST does **not** count as the item's second TEST failure. The EE 1398 harness fix is verified on its merits: the touch-crossing crossed on attempt 1 with instrumentation firing, and the whole touch/flip family passes.
- No infra failure: the job ran, completed, and reported counts normally (not an infra/merits ambiguity).
- Item #24 harness hardening is ready for the MERGE-READY stage by the coordinator/producer. No staging, stamp, merge, or push performed by this TEST tick.

## Hard limits observed
No code edits, no git commit/push/merge, no NF_SHIP_EE stamp, no staging to awsbox, no webroot contact, no Jenkins restart/reload/install, exactly one Jenkins trigger (no re-runs), cdp_test3.mjs never run directly, DEV-LOOP-LOG.md / MEMORY.md / dated memory notes not edited.
Completion EE: 1400.
