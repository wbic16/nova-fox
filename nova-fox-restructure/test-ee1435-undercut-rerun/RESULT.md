# TEST RE-RUN EE 1435 — THE UNDERCUT (monster stream, demo85) — RESULT: TEST GREEN

Hub-side only (aletheia-core, ~/nf-repo), via fleet-ssh pattern scripts in this dir, adapted from test-ee1432-undercut:
recon-unit.out / precheck.out / trigger.out / poll.out + hub-*.sh / run-*.sh.
Tick EE 1435 (recon hub time 2026-11-28T23:22:12-06:00, EE_NOW=1435). Completion EE: 1436.
Item commit d941342774b2769d79ab49fb76e247370370e5e8.

## Why this re-run exists
Previous TEST (EE 1432–1434, Jenkins #80) was NOT GREEN: unit 1446/0, e2e 264/1 with one new failure name vs baseline — `console: slope probe crosses on a standable rise (the carve)`. A diagnosis (EE 1434–1435) established that failure as a harness/check-shape artifact, NOT a real undercut interaction, and directed this re-run. Per the brief, if this re-run had failed on its merits it would have counted as the item's second TEST failure. It did not fail (see §7).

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
- Pre-check (precheck.out): TOKEN_LEN 34 (token read hub-side from `builders_api_token:` in /root/ldap-credentials.txt; value never recorded), queue_count 0, busyExecutors 0 / totalExecutors 38, job inQueue=false, lastBuild #80 FAILURE (TREE=builds/demo85, PORT=9574), lastCompletedBuild 80, nextBuildNumber 81. Port scan hub-side 9574–9590: all FREE. Port **9575** chosen (inside the directed 9575–9590 scan range; #80's port 9574 not reused).
- Trigger (trigger.out): HTTP **201**, queue item **681**, parameters TREE=builds/demo85, HARNESS=cdp_test3.mjs, PORT=9575.
- Build: job **nova-fox-e2e**, build **#81**, queue id **681**.
- Result (poll.out): **SUCCESS**, duration **366708 ms** (~6m07s), timestamp 1795929815751. Console: 311 lines / 26921 bytes (hub copy /tmp/nf1435-console.txt).
- **E2E-SUMMARY: 265 passed, 0 failed** (verbatim: `[2026-11-29T05:29:42.403Z] E2E-SUMMARY: 265 passed, 0 failed`)

## 4. FAIL lines (verbatim, poll.out)
- None. `grep -E "FAIL"` over the full console returned no lines (fail_grep_exit=1). The pipeline terminator was `Finished: SUCCESS`.

## 5. "undercut" in e2e console
- No undercut-named e2e checks appear: `grep -i undercut` over the full console returned no lines (undercut_grep_exit=1, undercut_count:0). As in #80 — undercut coverage is unit-side (36 `undercut:` checks in test3.mjs, all passing in the 1446/0 unit run above).

## 6. Baseline comparison
- Lineage baseline: Jenkins #79, **265 passed / 0 failed** — failure-name set EMPTY.
- This run (#81, demo85): **265 passed / 0 failed** — failure-name set EMPTY.
- **New failure names vs baseline: NONE.**
- Note: the #80 failure `console: slope probe crosses on a standable rise (the carve)` did NOT recur in this run, consistent with the EE 1434–1435 diagnosis that it was a harness/check-shape artifact rather than a real undercut interaction.

## 7. Verdict: TEST GREEN
- Unit fully green ✓ (1446/0, exit 0) AND e2e introduces **no new failure names** vs the #79 baseline (empty set vs empty set) ✓ — both halves of the TEST GREEN standard are met.
- This re-run did **not** fail, so it does **not** count as the item's second TEST failure. (Had it failed on its merits, per the brief it would have been the second TEST failure, the first being Jenkins #80 at EE 1432–1434.)
- No re-runs were attempted beyond the single directed trigger. No staging, stamp, merge, or push performed by this TEST tick — disposition (MERGE-READY etc.) is the coordinator's.

## Hard limits observed
No code edits, no git commit/push/merge, no NF_SHIP_EE stamp, no staging to awsbox, no webroot contact, no Jenkins restart/reload/install, exactly one Jenkins trigger, cdp_test3.mjs never run directly, DEV-LOOP-LOG.md / memory files not edited.
Completion EE: 1436.
