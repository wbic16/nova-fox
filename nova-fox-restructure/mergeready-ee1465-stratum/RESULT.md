# MERGE-READY verification — THE STRATUM (monster stream, demo92) — EE 1465 tick

Read-only hub-side verification on aletheia-core (`~/nf-repo`, branch `exo`), via
fleet-ssh.sh + scp'd scripts (hub-*.sh in this dir, run.sh driver).
No builds, tests, e2e, Jenkins triggers, stamps, staging, merges, or pushes
this tick — only `git fetch` and reads.
Evidence: recon.out (git state + REBASE-NEEDED), branches.out (branches /
worktrees / ancestor checks), footprint.out (commit range + within-tree diff
+ hashes).

## 1. Exo head state — VERIFIED, feature IS the head

- HEAD == origin/exo == `git ls-remote origin exo` ==
  **613185187a4939273710bc6f79c08d1fd0461ac8**
  ("demo92: remove stray probe scratch file left by the stratum pace probe",
  2026-11-29 02:36:44 -0600). All three match the expected value exactly.
- Parent of HEAD: **6773936c9993aa0fd20a829902d5bd49bed18098**
  ("demo92: THE STRATUM (monster stream) — build, unit 1644/0"), whose parent
  is the delta base **b31397578673e0af4bd6ffa24adb063d79b65166**
  ("demo91: stamp NF_SHIP_EE:1458"). Both ancestors of HEAD (exit 0).
- Branch: **exo**. Tracked dirty: **0**.
  (Untracked, pre-existing, not tracked state: builds/demo28/, builds/demo74/,
  builds/demo75/, builds/demo76/, hub-verify-ee1080-readonly.sh — 5 entries,
  same set as prior ticks.)
- Commit range b313975..6131851 is exactly 2 commits: 6773936 (build) +
  6131851 (cleanup).

## 2. REBASE-NEEDED — none open

- Grep in ~/nf-repo top-level *.md (BUILD-QUEUE.md, JOY-BANTER-DRAFT-EMISE.md,
  JOY-BANTER.md, MR-ENTRY.md, README.md): **0 in every file, total 0**.

## 3. Earlier-queued merge requests / stacking

- Per the loop-log context supplied for this tick: the EE 1458 batch all
  shipped/closed, and no merge request was recorded after EE 1459 — THE
  STRATUM is the only pending item, and its feature commits were pushed to
  exo at BUILD. Hub state is consistent with that: the feature **is** HEAD
  (6131851), so there is no earlier-queued delta for it to stack on.
- Side branches / worktrees (full list + per-tip
  `merge-base --is-ancestor <tip> origin/exo` in branches.out):
  78 worktrees under ~/nf-* (plus ~/nf-repo and 2 /tmp worktrees) and
  69 local branches exist — the hub's long-lived historical producer /
  consumer worktree fleet. 22 local branch tips are ancestors of origin/exo
  (exit 0) and 47 are not (exit 1), e.g. the old F-GAME branches
  purge-barrow-name (e198dd7), portal-routing-f52 (7825b2c), accel-motion
  (e1bd2d5). Non-ancestry here does **not** indicate a pending MR: those
  features were landed by the consumer as deltas onto later trees (see the
  EE 1450 landing commits in the HEAD lineage in recon.out), not by branch
  merge, so their branch tips never became ancestors. No branch/worktree
  corresponds to a merge request recorded as pending ahead of THE STRATUM.
- **Rebase onto the stack is therefore a NO-OP** (see §5).

## 4. Delta footprint — VERIFIED

### (a) Combined commit range b313975..6131851
- **857 files, all under builds/demo92/, 0 outside.**
- The cleanup commit 6131851 alone: 1 file deleted,
  `builds/demo92/probe-stratum-tmp.mjs` (21 deletions) — the stray stratum
  pace-probe scratch file, added in the build commit and removed by the
  cleanup, so it does not appear in the net range list.

### (b) Within-tree diff demo91 → demo92 (at HEAD)
Both `diff -rq builds/demo91 builds/demo92` (worktree) and the git
blob-compare at 6131851 agree: **exactly 9 files differ**, no files only in
either tree (both trees have 857 files):
- Feature delta proper: **world.js, game3.js, test3.mjs**
- Regenerated: **index.html, lite.html, _built_module3.mjs**
- Bundle outputs: **assets/1458/manifest.json, assets/1458/nova-fox.phext,
  assets/1458/nova-fox.phext.gz**
- **cdp_test3.mjs does NOT differ** (checked explicitly).

### (c) demo92 index.html
- sha256 (worktree AND git blob at 6131851, identical):
  **eacd0525b6cc90981115a8e9bae9539a4253635fdc3ea421d9e40a456502e725** ✓
  matches the expected value.
- NF_SHIP_EE: **exactly 1 × NF_SHIP_EE:1458** ✓ (inherited stamp only —
  producer tree, unstamped by the producer, correct).

## 5. Conclusion — rebase NO-OP, tests stand

- HEAD is exactly the expected 613185187a4939273710bc6f79c08d1fd0461ac8 and
  no earlier-queued merge request is pending ahead of THE STRATUM, so
  rebasing the feature onto the stack (current head + earlier MR deltas)
  moves **no byte** of the feature. No test re-run is owed.
- Test evidence stands as recorded at TEST (EE 1464–1465, supplied context,
  not re-run in this read-only tick): unit **1644/0**; Jenkins
  **nova-fox-e2e #88 SUCCESS 265/0**.
- THE STRATUM is MERGE-READY with: delta base
  b31397578673e0af4bd6ffa24adb063d79b65166, feature commits
  6773936c9993aa0fd20a829902d5bd49bed18098 (build) +
  613185187a4939273710bc6f79c08d1fd0461ac8 (cleanup), the 9-file
  demo91→demo92 footprint in §4(b), and the index hash/token in §4(c).
- No discrepancy from any expected value was found. Nothing was fixed,
  merged, stamped, staged, or pushed.

## Evidence files (this dir)
recon.out, branches.out, footprint.out; hub-recon.sh, hub-branches.sh,
hub-footprint.sh, run.sh (the exact scripts run on the hub).
