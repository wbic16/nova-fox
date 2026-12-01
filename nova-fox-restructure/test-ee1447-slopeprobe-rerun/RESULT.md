# TEST (re-run) EE 1447 — slope-probe harness hardening (engine stream, demo88) — RESULT: TEST GREEN

Hub-side only (aletheia-core, ~/nf-repo), via fleet-ssh pattern scripts in this dir, adapted from test-ee1443-slopeprobe:
recon-unit.out / precheck.out / trigger.out / poll.out + hub-*.sh / run-*.sh.
Tick EE 1447 (recon hub time 2026-11-29T00:43:51-06:00, EE_NOW=1447). Completion EE: 1448.
Item commit d80111da4e06dc61d92b0033f3c1f063c6542b24.
This is the item's TEST re-run after the first TEST (EE 1443–1445, Jenkins #83, NOT GREEN 258/7).
Diagnosis EE 1445–1446 established #83 as a harness/environment crossHomeToNova-exhaustion cascade artifact and excluded a real regression; this re-run tests that verdict. It passes, confirming the diagnosis. This is NOT a second TEST failure.

## 1. Recon / verify (recon-unit.out) — all match, no stop condition
- HEAD: d80111da4e06dc61d92b0033f3c1f063c6542b24 ✓
- origin/exo: d80111da4e06dc61d92b0033f3c1f063c6542b24 ✓
- ls-remote origin exo: d80111da4e06dc61d92b0033f3c1f063c6542b24 ✓ (all three equal expected)
- Branch: exo ✓
- Commit log head: `d80111d demo88: slope-probe harness hardening — slope-crosses FAIL detail carries full slopeOut transcript (was last-line only)`; parent `cb394e9 demo86: stamp NF_SHIP_EE:1440` ✓
- builds/demo88 present ✓
- builds/demo88/index.html sha256: 10bb5078493db367a87332b7456c2f287b51ffe0df519333defb71a67ba0f735 ✓ (matches expected exactly)
- NF_SHIP_EE:1440 count exactly 1 ✓ (inherited stamp only; no restamp by this tick)
- Tracked-dirty count: 0 ✓ (untracked only: builds/demo28, demo74, demo75, demo76, hub-verify-ee1080-readonly.sh — pre-existing, untouched)
- REBASE-NEEDED count in hub ~/nf-repo top-level *.md: 0 ✓ (files checked: BUILD-QUEUE.md, JOY-BANTER-DRAFT-EMISE.md, JOY-BANTER.md, MR-ENTRY.md, README.md)

## 2. Unit (recon-unit.out, hub-side `node test3.mjs` in ~/nf-repo/builds/demo88)
- Exit 0. **1503 passed / 0 failed** ✓ (matches expectation exactly)

## 3. Jenkins e2e — exactly ONE trigger (Jenkins only; cdp_test3.mjs never run directly)
- Pre-check (precheck.out): TOKEN_LEN 34 (token read hub-side from `builders_api_token:` in /root/ldap-credentials.txt; value never recorded), queue_count 0, busyExecutors 0 / totalExecutors 38, job inQueue=false, lastBuild #83 FAILURE (TREE=builds/demo88, PORT=9577), lastCompletedBuild 83, nextBuildNumber 84. Port scan hub-side 9574–9590: all FREE. Port **9578** chosen.
- Trigger (trigger.out): HTTP **201**, queue item **687**, parameters TREE=builds/demo88, HARNESS=cdp_test3.mjs, PORT=9578.
- Build: job **nova-fox-e2e**, build **#84**, queue id **687**.
- Result (poll.out): **SUCCESS**, duration **397077 ms** (~6m37s), timestamp 1795934736028. Console: 311 lines / 26920 bytes (hub copy /tmp/nf1447-console.txt).
- **E2E-SUMMARY verbatim:** `[2026-11-29T06:52:13.041Z] E2E-SUMMARY: 265 passed, 0 failed`

## 4. FAIL lines
- None. `grep -E "FAIL"` on the #84 console returned no lines (fail_grep_exit=1 in poll.out).

Distinct failure names: **none (empty set)**.

## 5. Baseline comparison
- Lineage baseline: Jenkins #82, **265 passed / 0 failed** — failure-name set EMPTY.
- This re-run (#84, demo88): **265 passed / 0 failed** — identical counts to baseline.
- **New failure names vs baseline: NONE.** No new failure names were introduced.

## 6. Slope-crosses check outcome
- The slope check **PASSED** in this run (poll.out):
  `ok  console: slope probe crosses on a standable rise (the carve)`
  Also passing: `ok  console: slope probe runs on a real rise`, `ok  console: slope probe's ring stands on the ring's own ground (anchoring regression)`, `ok  console: slope probe tells no pre-carve story (height gate met, no anchoring story)`.
- Because the check passed, there is no FAIL detail in this run, so the question of whether a FAIL detail carries the full slopeOut transcript including the branch-naming nfWalkFailLine line does not arise here. That behaviour was already demonstrated live in #83 (see test-ee1443-slopeprobe/RESULT.md §6 and diagnosis-ee1445-slopeprobe83/RESULT.md §D), and the code read-back in this tick's recon-unit.out confirms the target check still carries `slopeOut.trim()` (cdp_test3.mjs L2045–2047) while sibling checks retain `.pop()`.

## 7. Verdict: TEST GREEN
- Unit fully green ✓ (1503/0, exit 0) AND e2e introduces **no new failure names** vs the #82 baseline ✓ (265/0, empty failure set, identical to baseline).
- The re-run confirms the EE 1445–1446 diagnosis verdict: #83 was a harness/environment crossHomeToNova-exhaustion cascade artifact, not a real regression — the same commit, byte-identical, passes cleanly on re-run.
- This does **not** count as the item's second TEST failure; the item has no second failure — this re-run is GREEN.
- No staging, stamp, merge, or push performed by this TEST tick. The item is ready for its producer MERGE-READY step (coordinator's next tick).

## Hard limits observed
No code edits, no git commit/push/merge, no NF_SHIP_EE stamp, no staging to awsbox, no webroot contact, no Jenkins restart/reload/install, exactly one Jenkins trigger, cdp_test3.mjs never run directly, DEV-LOOP-LOG.md / memory files not edited.
Completion EE: 1448.
