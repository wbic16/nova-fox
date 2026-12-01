# TEST EE 1419 — `crossHomeToNova` per-attempt logging instrumentation (demo82, engine stream) — RESULT: TEST GREEN

Hub-side only (aletheia-core, ~/nf-repo), via fleet-ssh pattern scripts in this dir, adapted from test-ee1411-bracehold:
recon-unit.out / precheck.out / trigger.out / poll.out + hub-*.sh / run-*.sh.
Tick EE 1419 (recon hub time 2026-11-28T21:28:01-06:00, EE_NOW=1419). Completion EE: 1420.
Item commit c8e7068c7b5fbba15d84920d6d798ad897564395, parent 500eb1d (EE 1414 stamp). Build evidence: ~/workspace/nova-fox-restructure/build-ee1418-crosshome/RESULT.md.

## 1. Recon / verify (recon-unit.out) — all match, no stop condition
- HEAD: c8e7068c7b5fbba15d84920d6d798ad897564395 ✓
- origin/exo: c8e7068c7b5fbba15d84920d6d798ad897564395 ✓
- ls-remote origin exo: c8e7068c7b5fbba15d84920d6d798ad897564395 ✓ (all three equal expected)
- Commit log head: `c8e7068 demo82: crossHomeToNova per-attempt logging instrumentation (engine stream, EE 1418)`; parent `500eb1d demo81: stamp NF_SHIP_EE:1414` ✓
- builds/demo82 present ✓
- builds/demo82/index.html sha256: 6987b08b5def6b653918c2003f98df9229d49994edf5ee8b0d70a3f98e414990 ✓ (matches expected exactly)
- NF_SHIP_EE:1414 count exactly 1 ✓ (inherited stamp only; no restamp by this tick)
- Tracked-dirty count: 0 ✓ (untracked only: builds/demo28, demo74, demo75, demo76, hub-verify-ee1080-readonly.sh — pre-existing, untouched)
- REBASE-NEEDED explicit count: 0 in hub ~/nf-repo *.md ✓

## 2. Unit (recon-unit.out, hub-side `node test3.mjs` in ~/nf-repo/builds/demo82)
- Exit 0. **1410 passed / 0 failed** ✓ (matches expectation)

## 3. Jenkins e2e — exactly ONE trigger (Jenkins only; cdp_test3.mjs never run directly)
- Pre-check (precheck.out): TOKEN_LEN 34 (token read hub-side from `builders_api_token:` in /root/ldap-credentials.txt; value never recorded), queue_count 0, busyExecutors 0 / total 38, job inQueue=false, lastBuild #75 SUCCESS (TREE=builds/demo81, PORT=9570), lastCompletedBuild 75, nextBuildNumber 76. Port **9571** verified FREE hub-side (scan 9571–9580 all free) and used.
- Trigger (trigger.out): HTTP **201**, queue item **671**, parameters TREE=builds/demo82, HARNESS=cdp_test3.mjs, PORT=9571.
- Build: job **nova-fox-e2e**, build **#76**.
- Result (poll.out): **SUCCESS**, duration **366717 ms** (~6m07s), timestamp 1795922965365. Console: 311 lines / 26921 bytes (hub copy /tmp/nf1419-console.txt).
- **E2E-SUMMARY: 265 passed, 0 failed** (verbatim: `[2026-11-29T03:35:32.030Z] E2E-SUMMARY: 265 passed, 0 failed`)

## 4. FAIL lines
- None. `grep -E "FAIL"` over the console returned no lines (fail_grep_exit=1).

## 5. crossHome acceptance — snapshot reconciliation (poll.out) — PASSES
crossHomeToNova ran at two call sites in this run (attempt numbering restarts per call site). All snapshot lines verbatim (console timestamps all `[2026-11-29T03:35:32.030Z]`, the Jenkins timestamps-plugin rendering):

Call site 1:
- `  .. crossHomeToNova attempt 1 start: {"realm":"ashfall","pos":{"x":8.5,"y":16,"z":8.5},"yaw":0.624,"pitch":0,"rift":false,"transit":false,"dead":false,"gravDir":1}`
- `  .. crossHomeToNova attempt 1 exit crossed=false reason=folded: {"realm":"ashfall","pos":{"x":-8.97,"y":20,"z":-20.4},"yaw":0.624,"pitch":0,"rift":false,"transit":false,"dead":false,"gravDir":1}`
- `  .. crossHomeToNova attempt 1 failed; retrying`
- `  .. crossHomeToNova attempt 2 start: {"realm":"ashfall","pos":{"x":8.5,"y":16,"z":8.5},"yaw":0.624,"pitch":0,"rift":false,"transit":false,"dead":false,"gravDir":1}`
- `  .. crossHomeToNova attempt 2 exit crossed=true reason=crossed: {"realm":"nova","pos":{"x":8.25,"y":19,"z":8.16},"yaw":0.624,"pitch":0,"rift":true,"transit":false,"dead":false,"gravDir":1}` (success — no failure line, correctly)

Call site 2:
- `  .. crossHomeToNova attempt 1 start: {"realm":"ashfall","pos":{"x":8.5,"y":16,"z":8.5},"yaw":0.873,"pitch":0,"rift":true,"transit":false,"dead":false,"gravDir":1}`
- `  .. crossHomeToNova attempt 1 exit crossed=false reason=timeout: {"realm":"ashfall","pos":{"x":8.5,"y":16,"z":8.5},"yaw":0.873,"pitch":0,"rift":true,"transit":false,"dead":false,"gravDir":1}`
- `  .. crossHomeToNova attempt 1 failed; retrying`
- `  .. crossHomeToNova attempt 2 start: {"realm":"ashfall","pos":{"x":8.5,"y":16,"z":8.5},"yaw":0.873,"pitch":0,"rift":true,"transit":false,"dead":false,"gravDir":1}`
- `  .. crossHomeToNova attempt 2 exit crossed=false reason=timeout: {"realm":"ashfall","pos":{"x":8.5,"y":16,"z":8.5},"yaw":0.873,"pitch":0,"rift":true,"transit":false,"dead":false,"gravDir":1}`
- `  .. crossHomeToNova attempt 2 failed; retrying`
- `  .. crossHomeToNova attempt 3 start: {"realm":"ashfall","pos":{"x":8.5,"y":16,"z":8.5},"yaw":0.873,"pitch":0,"rift":true,"transit":false,"dead":false,"gravDir":1}`
- `  .. crossHomeToNova attempt 3 exit crossed=false reason=timeout: {"realm":"ashfall","pos":{"x":8.5,"y":16,"z":8.5},"yaw":0.873,"pitch":0,"rift":true,"transit":false,"dead":false,"gravDir":1}`
- `  .. crossHomeToNova attempt 3 failed; retrying`

Counts (grep over full console):
- Start snapshots (`attempt N start:`): **5**
- Exit snapshots (`attempt N exit crossed=... reason=...`): **5**
- Failure lines (`attempt N failed; retrying`): **4**

Reconciliation: starts (5) == exits (5) == failed (4) + successes (1). Every one of the 4 failed attempts has a start+exit pair with a named reason in {crossed|dead|folded|timeout} — folded ×1, timeout ×3 — and the single success exit (crossed=true, reason=crossed, realm nova) is also snapshotted. No orphan start, exit, or failure line. The instrumentation fires exactly as designed, including on the failure paths it was built to diagnose (call site 2's fox never moved from the start cell across 3 timeout attempts — pos identical at start and exit — which is precisely the evidence this logging exists to capture; the underlying behavior is unchanged from demo81 and is not this item's scope).

## 6. Baseline comparison
- Lineage baseline: Jenkins #75 (demo81) 265 passed / 0 failed — failure-name set EMPTY.
- This run (#76, demo82): 265 passed / 0 failed — identical counts to baseline.
- **New failure names vs baseline: none.**

## 7. Verdict: TEST GREEN
- Unit fully green ✓ (1410/0, exit 0); e2e introduces NO new failure names vs the empty baseline set ✓ (265/0, Jenkins SUCCESS); crossHome snapshot reconciliation passes ✓ (5 starts / 5 exits / 4 failed, all accounted for with named reasons).
- This is NOT a failure — plainly: this TEST does **not** count as a TEST failure of the `crossHomeToNova` logging item. The run completed on its merits with real check counts; no infra/no-checks condition occurred.
- Item is ready for the MERGE-READY stage by the coordinator/producer. No staging, stamp, merge, or push performed by this TEST tick.

## Hard limits observed
No code edits, no git commit/push/merge, no NF_SHIP_EE stamp, no staging to awsbox, no webroot contact, no Jenkins restart/reload/install, exactly one Jenkins trigger (no re-runs), cdp_test3.mjs never run directly, DEV-LOOP-LOG.md / memory files not edited.
Completion EE: 1420.
