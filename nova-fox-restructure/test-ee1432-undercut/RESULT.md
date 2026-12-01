# TEST EE 1432 — THE UNDERCUT (monster stream, demo85) — RESULT: TEST NOT GREEN

Hub-side only (aletheia-core, ~/nf-repo), via fleet-ssh pattern scripts in this dir, adapted from test-ee1419-crosshome / test-ee1411-bracehold:
recon-unit.out / precheck.out / trigger.out / poll.out + hub-*.sh / run-*.sh.
Tick EE 1432 (recon hub time 2026-11-28T23:04:01-06:00, EE_NOW=1433 at recon start). Completion EE: 1434.
Item commit d941342774b2769d79ab49fb76e247370370e5e8. Build evidence: ~/workspace/nova-fox-restructure/build-ee1431-undercut/RESULT.md (unit at BUILD 1446/0, index.html sha256 a46482dcab148d58296dc2fe2dc787186d8b965e96e2cffaf0d5c9169bb99a46, NF_SHIP_EE:1427 exactly once).

## 1. Recon / verify (recon-unit.out) — all match, no stop condition
- HEAD: d941342774b2769d79ab49fb76e247370370e5e8 ✓
- origin/exo: d941342774b2769d79ab49fb76e247370370e5e8 ✓
- ls-remote origin exo: d941342774b2769d79ab49fb76e247370370e5e8 ✓ (all three equal expected)
- Branch: exo ✓
- Commit log head: `d941342 demo85: THE UNDERCUT (monster stream) — build, unit 1446/0`; parent `d115c74 demo82: stamp NF_SHIP_EE:1427` ✓
- builds/demo85 present ✓
- builds/demo85/index.html sha256: a46482dcab148d58296dc2fe2dc787186d8b965e96e2cffaf0d5c9169bb99a46 ✓ (matches expected exactly)
- NF_SHIP_EE:1427 count exactly 1 ✓ (inherited stamp only; no restamp by this tick)
- Tracked-dirty count: 0 ✓ (untracked only: builds/demo28, demo74, demo75, demo76, hub-verify-ee1080-readonly.sh — pre-existing, untouched)
- REBASE-NEEDED count in hub ~/nf-repo top-level *.md: 0 ✓ (top-level files checked: BUILD-QUEUE.md, JOY-BANTER-DRAFT-EMISE.md, JOY-BANTER.md, MR-ENTRY.md, README.md)

## 2. Unit (recon-unit.out, hub-side `node test3.mjs` in ~/nf-repo/builds/demo85)
- Exit 0. **1446 passed / 0 failed** ✓ (matches expectation exactly)

## 3. Jenkins e2e — exactly ONE trigger (Jenkins only; cdp_test3.mjs never run directly)
- Pre-check (precheck.out): TOKEN_LEN 34 (token read hub-side from `builders_api_token:` in /root/ldap-credentials.txt; value never recorded), queue_count 0, busyExecutors 0 / totalExecutors 38, job inQueue=false, lastBuild #79 SUCCESS (TREE=builds/demo85, PORT=9573), lastCompletedBuild 79, nextBuildNumber 80. Port **9574** verified FREE hub-side (scan 9574–9585 all free) and used.
- Trigger (trigger.out): HTTP **201**, queue item **679**, parameters TREE=builds/demo85, HARNESS=cdp_test3.mjs, PORT=9574.
- Build: job **nova-fox-e2e**, build **#80**.
- Result (poll.out): **FAILURE**, duration **351731 ms** (~5m52s), timestamp 1795928755669. Console: 312 lines / 27058 bytes (hub copy /tmp/nf1432-console.txt).
- **E2E-SUMMARY: 264 passed, 1 failed** (verbatim: `[2026-11-29T05:11:47.328Z] E2E-SUMMARY: 264 passed, 1 failed`)

## 4. FAIL lines (verbatim, poll.out)
- `[2026-11-29T05:11:47.328Z] FAIL  console: slope probe crosses on a standable rise (the carve)   the two gates, measured: distance 0.010 vs trigger 1.118 — met · height |dy| 0.01 vs 2.4 — met.`
- `Finished: FAILURE` (Jenkins pipeline terminator line, also matched by the FAIL grep)

## 5. "undercut" in e2e console
- No undercut-named e2e checks appear: `grep -i undercut` over the full console returned no lines (undercut_grep_exit=1, undercut_count:0). As expected — undercut coverage is unit-side (36 new `undercut:` checks in test3.mjs, all passing in the 1446/0 unit run above).

## 6. Baseline comparison
- Lineage baseline: Jenkins #79, **265 passed / 0 failed** — failure-name set EMPTY.
- This run (#80, demo85): **264 passed / 1 failed**.
- **New failure names vs baseline (explicit list):**
  1. `console: slope probe crosses on a standable rise (the carve)` — NEW (not in the empty baseline set)

## 7. Verdict: TEST NOT GREEN
- Unit fully green ✓ (1446/0, exit 0), but e2e is **FAILURE** with **1 new failure name** vs the baseline's empty failure-name set ✗.
- The new failure is named above in §4/§6 and is charged per the gate rule — never absorbed. No re-run was attempted (exactly one Jenkins trigger, per hard limits).
- Item is NOT ready for MERGE-READY on this evidence; it returns to BUILD / investigation of the `slope probe crosses on a standable rise (the carve)` e2e failure, per the coordinator's disposition. No staging, stamp, merge, or push performed by this TEST tick.

## Hard limits observed
No code edits, no git commit/push/merge, no NF_SHIP_EE stamp, no staging to awsbox, no webroot contact, no Jenkins restart/reload/install, exactly one Jenkins trigger (no re-runs), cdp_test3.mjs never run directly, DEV-LOOP-LOG.md / memory files not edited.
Completion EE: 1434.
