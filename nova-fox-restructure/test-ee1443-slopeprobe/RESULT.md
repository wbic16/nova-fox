# TEST EE 1443 — slope-probe harness hardening (engine stream, demo88) — RESULT: NOT GREEN

Hub-side only (aletheia-core, ~/nf-repo), via fleet-ssh pattern scripts in this dir, adapted from test-ee1435-undercut-rerun:
recon-unit.out / precheck.out / trigger.out / poll.out + hub-*.sh / run-*.sh.
Tick EE 1443 (recon hub time 2026-11-29T00:23:10-06:00, EE_NOW=1444 at recon). Completion EE: 1445.
Item commit d80111da4e06dc61d92b0033f3c1f063c6542b24.
This is the item's FIRST test stage (no prior TEST failure for this item).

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
- Exit 0. **1503 passed / 0 failed** ✓ (matches expectation exactly; no count change)

## 3. Jenkins e2e — exactly ONE trigger (Jenkins only; cdp_test3.mjs never run directly)
- Pre-check (precheck.out): TOKEN_LEN 34 (token read hub-side from `builders_api_token:` in /root/ldap-credentials.txt; value never recorded), queue_count 0, busyExecutors 0 / totalExecutors 38, job inQueue=false, lastBuild #82 SUCCESS (TREE=builds/demo86, PORT=9576), lastCompletedBuild 82, nextBuildNumber 83. Port scan hub-side 9574–9590: all FREE. Port **9577** chosen.
- Trigger (trigger.out): HTTP **201**, queue item **685**, parameters TREE=builds/demo88, HARNESS=cdp_test3.mjs, PORT=9577.
- Build: job **nova-fox-e2e**, build **#83**, queue id **685**.
- Result (poll.out): **FAILURE**, duration **456765 ms** (~7m37s), timestamp 1795933480931. Console: 332 lines / 30011 bytes (hub copy /tmp/nf1443-console.txt).
- **E2E-SUMMARY verbatim:** `[2026-11-29T06:32:17.609Z] E2E-SUMMARY: 258 passed, 7 failed`

## 4. FAIL lines (verbatim, poll.out)
```
[2026-11-29T06:32:17.609Z] FAIL  fox vision: the deep room is the Hall 
[2026-11-29T06:32:17.609Z] FAIL  fox vision: N inside the Hall wakes the sense 
[2026-11-29T06:32:17.609Z] FAIL  fox vision: the Keeper stands revealed in a dark phase 
[2026-11-29T06:32:17.609Z] FAIL  fox vision: the revealed Keeper lights up in the view 
[2026-11-29T06:32:17.609Z] FAIL  console: veer probe crosses to Ashfall Haven (the carve)   PASS  crossed to Nova Prime in 5.4s; closest approach 0.778 of a 1.467 disc.
[2026-11-29T06:32:17.609Z] FAIL  console: slope probe crosses on a standable rise (the carve) > rift-slope
[2026-11-29T06:32:17.609Z]   FAIL  no crossing in 12.0s — closest approach 2.200 against a trigger radius of 1.118 and a visible disc of 1.467; |dy| at closest 3.01 against a gate of 2.4.
[2026-11-29T06:32:17.609Z] FAIL  console: slope probe tells no pre-carve story (height gate met, no anchoring story)   the two gates, measured: distance 2.200 vs trigger 1.118 — NOT met · height |dy| 3.01 vs 2.4 — NOT met.
Finished: FAILURE
```
Note: the indented `FAIL  no crossing in 12.0s …` line is part of the slope-crosses check's detail transcript (see §6), not an 8th named check — the summary count is 7 failed.

Distinct failure names (7):
1. `fox vision: the deep room is the Hall`
2. `fox vision: N inside the Hall wakes the sense`
3. `fox vision: the Keeper stands revealed in a dark phase`
4. `fox vision: the revealed Keeper lights up in the view`
5. `console: veer probe crosses to Ashfall Haven (the carve)`
6. `console: slope probe crosses on a standable rise (the carve)`
7. `console: slope probe tells no pre-carve story (height gate met, no anchoring story)`

## 5. Baseline comparison
- Lineage baseline: Jenkins #82, **265 passed / 0 failed** — failure-name set EMPTY.
- This run (#83, demo88): **258 passed / 7 failed**.
- **New failure names vs baseline: ALL 7 listed in §4** (baseline set was empty). This blocks TEST GREEN under the consumer/test gate standard.

## 6. Slope acceptance
- The slope check **FAILED** in this run, so acceptance is judged on its live FAIL detail, not only on BUILD negdemo/code read-back.
- **YES — the FAIL detail carries the branch-naming nfWalkFailLine:** the console shows the slope-crosses FAIL with the full transcript, including:
  `FAIL  no crossing in 12.0s — closest approach 2.200 against a trigger radius of 1.118 and a visible disc of 1.467; |dy| at closest 3.01 against a gate of 2.4.`
  That is exactly the "no crossing in Xs" branch line the hardening was built to surface (previously only the last line would have been shown). The detail also carries the preceding `> rift-slope` / `rift-slope: the steepest rise within one rift's reach of where you stand, opened uphill, walked dead-center.` transcript lines, confirming full-transcript (not last-line-only) behaviour in the live Jenkins run.
- Code read-back (recon-unit.out, hub-side sed L2043–2049 of builds/demo88/cdp_test3.mjs) also confirms:
  - L2045–2047 target check: `check("console: slope probe crosses on a standable rise (the carve)", /PASS\s+crossed/.test(slopeOut), slopeOut.trim());` — carries `slopeOut.trim()` ✓
  - Sibling checks retain `.pop()`: L2044 `slopeOut.trim().split("\n").pop()` (and L2032, L2051 likewise) ✓

## 7. Verdict: NOT GREEN
- Unit fully green ✓ (1503/0, exit 0), BUT e2e introduces **7 new failure names** vs the #82 baseline (empty set) ✗ — the second half of the TEST GREEN standard fails.
- Named failures: the 7 in §4/§5 — four `fox vision:` checks, `console: veer probe crosses to Ashfall Haven (the carve)`, `console: slope probe crosses on a standable rise (the carve)`, and `console: slope probe tells no pre-carve story (height gate met, no anchoring story)`.
- The slope-probe hardening itself demonstrably worked in the live run (§6): the failure detail now carries the branch-naming line. The NOT GREEN verdict is on the run's failure set, not on the hardening mechanism.
- This is the item's **first** TEST failure (first test stage, per brief). No re-run was attempted beyond the single directed trigger. Disposition (return to BUILD / park / re-run decision) is the coordinator's.
- No staging, stamp, merge, or push performed by this TEST tick.

## Hard limits observed
No code edits, no git commit/push/merge, no NF_SHIP_EE stamp, no staging to awsbox, no webroot contact, no Jenkins restart/reload/install, exactly one Jenkins trigger, cdp_test3.mjs never run directly, DEV-LOOP-LOG.md / memory files not edited.
Completion EE: 1445.
