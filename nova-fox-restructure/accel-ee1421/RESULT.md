# F-GAME-51 BUILD — RESULT (EE 1421)

Status: **STOPPED AT PRE-STATE VERIFICATION — no build performed.**

EE stamp: EE 1421 (verified at write time; EE = floor((unix − 1795327200)/420)+1).

## Pre-state verification (hub-side, aletheia-core, ~/nf-repo)

Brief's expected pre-state vs observed:

| Check | Expected | Observed | Verdict |
|---|---|---|---|
| HEAD | 2089be077a71bffba59e3764180f9eddbf68b1ea | 2089be077a71bffba59e3764180f9eddbf68b1ea | MATCH |
| origin/exo (after `git fetch origin exo`) | 2089be077a71bffba59e3764180f9eddbf68b1ea | 2089be077a71bffba59e3764180f9eddbf68b1ea | MATCH |
| Tracked-dirty count | 0 | 0 | MATCH |
| builds/demo82 present | yes | yes (world.js 4439 lines, game3.js 12719 lines, test3.mjs 8588 lines) | MATCH |
| builds/demo83 | **absent** | **PRESENT — untracked** | **MISMATCH — STOP** |

## The mismatching tree, characterized (read-only)

- `builds/demo83` on the hub: directory mtime 2026-11-28 20:54:49 -0600; its world.js mtime 2026-11-28 20:24:14 -0600.
- It is a **pristine copy of demo82**: 697 files in each tree; `diff -rq builds/demo82 builds/demo83` returns **0 differing files**; world.js, game3.js, and test3.mjs are byte-identical to demo82's.
- It is untracked (`git status --porcelain` shows `?? builds/demo83/`; other pre-existing untracked entries builds/demo28, demo74, demo75, demo76 and hub-verify-ee1080-readonly.sh were also present and untouched).
- Ownership is ambiguous and contested: the DEV-LOOP-LOG records that the F-GAME-52 portal item (claimed EE 1420) also plans "fresh demo83 tree copied from demo82", and the F-GAME-50 item used a demo83 tree in a separate worktree (~/nf-hallname, branch purge-barrow-name, commit e198dd7) with an explicit STACK WARNING that the demo83 tree name collides across items. Deleting or building into the main-repo demo83 could therefore stomp another producer item's in-progress tree.

## Action taken

Per the brief ("PRE-STATE (verify, stop and report if different)"), the build was **not** started:

- No `cp -a builds/demo82 builds/demo83` was run (the tree already exists).
- demo82 was not edited; demo83 was not edited, deleted, or built into.
- No code changes, no tests run, no build3.py regeneration, no commit, no push.
- Nothing staged, no NF_SHIP_EE stamp, no awsbox contact, no Jenkins/e2e triggered.

## What is needed to proceed

A ruling from the parent/coordinator on the demo83 collision, one of:
1. Confirm the existing hub builds/demo83 is this F-GAME-51 item's own pre-copy (the EE 1420 F-GAME-51 claim entry in DEV-LOOP-LOG says "Fresh tree demo83 copied from demo82 hub-side") and authorize building into it in place; or
2. Assign this item a different tree name / worktree; or
3. Coordinate stack order with the F-GAME-52 item, which also claims demo83.

## Evidence fields (all empty by design — build not performed)

- Files changed: none. Diff stats vs demo82: none.
- Re-pin list: none (no pins touched).
- Final unit count: not run.
- Commit hash: none. Push result: none.
