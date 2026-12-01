# MERGE-READY verification — #24 harness hardening (EE 1400)

- Item: "#24 harness hardening" (engine stream); cumulative feature = `cdp_test3.mjs` delta in builds/demo79 vs shipped builds/demo77.
- Feature commits (already on exo as tree commits): `92682420128ac7fb9410793a499fb5cd679754cf` (demo78) and `9b41c256db8159f1dd8ba7be5f439fcadcf98a4c` (demo79, touch-crossing fix).
- Verification ran hub-side on aletheia-core in `~/nf-repo` at EE 1400 (hub unix 1795915150; EE = floor((1795915150 − 1795327200)/420)+1 = 1400). This RESULT.md was written at EE 1401. Evidence: `hub-verify.sh` / `hub-verify.out`, `hub-verify2.sh` / `hub-verify2.out` in this directory.
- Test evidence on record (not re-run — see verdict): unit 1350 passed / 0 failed (hub-side, demo79); Jenkins nova-fox-e2e #71 SUCCESS, 265 passed / 0 failed.
- No commit, push, merge, stamp, staging, or Jenkins trigger was performed. Scratch work used hub `/tmp` only and was removed.

## 1. exo head state (hub `~/nf-repo`, after `git fetch origin`)

- HEAD = `9b41c256db8159f1dd8ba7be5f439fcadcf98a4c`
- origin/exo = `9b41c256db8159f1dd8ba7be5f439fcadcf98a4c`
- `git ls-remote origin exo` = `9b41c256db8159f1dd8ba7be5f439fcadcf98a4c refs/heads/exo`
- All three match the expected value exactly. Branch: `exo`.
- Tracked-dirty count: **0**. Untracked only: `builds/demo28/`, `builds/demo74/`, `builds/demo75/`, `builds/demo76/`, `hub-verify-ee1080-readonly.sh`.
- Ancestry: `9268242…` is an ancestor of HEAD (YES); `9b41c25…` is an ancestor of HEAD and equal to HEAD (YES).

## 2. REBASE-NEEDED flags

- Hub-side grep for `REBASE-NEEDED`: **0 hits** in `~/nf-repo/*.md` and **0 hits** in hub home `~/*.md`. No flag is open (consistent with the log: the only flag ever opened was cleared EE 1373–1375).

## 3. Earlier-queued MR: portal code 168 — The Workshop (EE 1395)

- Commit `00a1f638b432c11b46246c5381a076700976d544` exists (`git cat-file -t` = commit) in `~/nf-repo`; `~/nf-workshop` is at that commit on branch `portal-168-workshop`. Delta base `a2534458aba858d91873594c7a94fb23b1ae6de2`.
- **Important clarification of the delta definition:** a raw `git diff a253445..00a1f63` lists the *entire* `builds/demo78/` tree as added (the base has no demo78 tree), so `cdp_test3.mjs` appears once in that raw list — but only as a byte-identical copy (see below). The MR's actual delta, measured tree-vs-tree in `~/nf-workshop` (`diff -rq builds/demo77 builds/demo78`), is **exactly 6 files**: `world.js`, `game3.js`, `page3.html`, `test3.mjs`, `index.html`, `_built_module3.mjs`.
- `cdp_test3.mjs` is **absent from the Workshop tree delta**: in `~/nf-workshop`, demo77 and demo78 copies are byte-identical, sha256 `ab5eaea3874c00c423de505a8a4b5b0f89af74c16747d54857e30d9fc1964507` (also identical to the shipped demo77 file in `~/nf-repo`, verified with `cmp`).

## 4. #24 cumulative delta footprint (hub `~/nf-repo`)

- `diff -rq builds/demo77 builds/demo79` → differs **only** in `cdp_test3.mjs`.
- `diff -rq builds/demo78 builds/demo79` → differs **only** in `cdp_test3.mjs`.
- `diff -rq builds/demo77 builds/demo78` → differs **only** in `cdp_test3.mjs`.
- demo77 → demo79 `cdp_test3.mjs`: 2448 → 2496 lines; unified/plain diff output 80 lines; **55 lines added (`>`), 7 lines removed (`<`)**.
- sha256: demo77 `ab5eaea3874c00c423de505a8a4b5b0f89af74c16747d54857e30d9fc1964507`; demo78 `38894e37f1e24572ad2e71ebc671318247cf96d6aec605d0fa68cc57252d0344`; demo79 `674bfa2fadebd7b5f440e3475e3735a0c88e10d0dc2d57fdae24b6abdfdb2878`.
- **Delta footprint for the merge request: `builds/demo79/cdp_test3.mjs` only.**

## 5. Stack check (exo head + Workshop delta, then #24)

Method: scratch clone of `~/nf-repo` in hub `/tmp/nf-stack-*` at HEAD `9b41c25`, `git cherry-pick -n 00a1f63`, scratch removed afterwards; plus the tree-delta comparison in §3.

- **#24 feature byte movement: ZERO.** `builds/demo79/cdp_test3.mjs` sha256 before the Workshop application attempt: `674bfa2fadebd7b5f440e3475e3735a0c88e10d0dc2d57fdae24b6abdfdb2878`; after: `674bfa2fadebd7b5f440e3475e3735a0c88e10d0dc2d57fdae24b6abdfdb2878` (MATCH = YES). The Workshop tree delta's file set (§3) is disjoint from the #24 feature file, and the Workshop's demo78 `cdp_test3.mjs` is the unmodified shipped file.
- **Caveat for the consumer (not a #24 blocker):** the cherry-pick itself does **not** apply cleanly — it stops with add/add conflicts on 7 `builds/demo78/` files (`_built_module3.mjs`, `cdp_test3.mjs`, `game3.js`, `index.html`, `page3.html`, `test3.mjs`, `world.js`), because both the #24 lineage and the Workshop branch created the demo78 tree independently from the same base. This is a tree-commit stacking artifact of the Workshop's own landing; the consumer should land the Workshop by its 6-file tree delta (demo78-vs-demo77), not by a whole-commit cherry-pick. It does not touch, move, or conflict with the #24 feature file in demo79.

## Verdict

- **Rebase of #24 onto the stack is a no-op: zero feature bytes move, no conflict in the feature file.**
- **Tests STAND — no re-run needed:** unit 1350/0 and Jenkins nova-fox-e2e #71 (265/0, SUCCESS) remain the valid test evidence for the merge request.
- The item is MERGE-READY with delta footprint `builds/demo79/cdp_test3.mjs` only, stacked behind the Workshop MR (EE 1395), whose consumer landing must use its 6-file tree delta due to the demo78 add/add artifact noted in §5.
