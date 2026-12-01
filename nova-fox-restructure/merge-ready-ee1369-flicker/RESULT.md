# MERGE-READY — THE FLICKER — EE 1368/1369 (2026-11-28 ~15:35 CST)

Producer MERGE-READY tick, hub-side only on aletheia-core. No push to exo, no staging, no NF_SHIP_EE stamp, no awsbox touch, no direct e2e.

## Verdict

**MERGE-READY.** Rebase onto the stack succeeded cleanly, no conflicts, and **no Flicker feature byte moved** — prior TEST evidence stands, no re-run required, no e2e re-gating owed.

## Recon (hub-side, aletheia-core)

- `git fetch origin exo` in ~/nf-repo: exit 0.
- Current exo head (local HEAD and origin/exo, identical, unchanged from build time):
  `ebd9b62870ca8fa9e9beb96afdc8ff7fee677707` ("demo73: stamp NF_SHIP_EE:1361")
- ~/nf-repo shared checkout not modified (read-only/fetch only). Its status before and after is identical: untracked `builds/demo28/`, `builds/demo74/` (the EE 1367-1368 byte-identical placement), `hub-verify-ee1080-readonly.sh` — all pre-existing.
- ~/nf-flicker before rebase: branch `flicker-build`, HEAD `22cac02b9832c3608c5ee20d4059aeb02b9f0f79`, status clean (empty porcelain). Single commit on top of ebd9b62 (verified ancestor).
- Earlier-queued tuning: ~/nf-tune2, branch `tune-movement-v2`, HEAD `b6550d4b5654bd8238f2515023a47e3f33a00c7d` (short b6550d4 as logged), status clean. Single commit on top of ebd9b62 (verified ancestor). Full hash resolved hub-side.
- REBASE-NEEDED count: **0** — explicit grep over ~/nf-repo top-level *.md (5 files) and hub home ~/*.md: 0 occurrences in each set, 0 total.

## Stack formation

Exo head has NOT moved (still ebd9b62), so per the brief the stack is:
`ebd9b62 (exo head) → b6550d4 (tuning v2, earlier-queued) → Flicker`

Stack base for the Flicker merge request: `b6550d4b5654bd8238f2515023a47e3f33a00c7d`
Stack tip after rebase: the new Flicker commit below.

## Rebase

- Command (in ~/nf-flicker): `git rebase b6550d4b5654bd8238f2515023a47e3f33a00c7d`
- Result: `Successfully rebased and updated refs/heads/flicker-build.`, exit 0. **No textual conflicts.** No abort/restore was needed.
- Before: `22cac02b9832c3608c5ee20d4059aeb02b9f0f79` (parent ebd9b62)
- After: **`c109c03dbdff26d90578442aca2c60af2599e726`** (parent b6550d4, verified via `git log -1 --pretty=%P`)
- Worktree left clean and committed on branch `flicker-build` (porcelain empty). Nothing pushed.

## Byte-moved verdict: NO feature byte moved

Blob/tree hashes for builds/demo74 are identical before and after the rebase:

| Path | Before (22cac02) | After (c109c03) |
|---|---|---|
| builds/demo74 (tree) | 5f7a87ab4745ffe8a7df0948bbae6a4a4ce07001 | 5f7a87ab4745ffe8a7df0948bbae6a4a4ce07001 |
| builds/demo74/world.js | 41044851738210976add650390d502db683b26cc | identical |
| builds/demo74/game3.js | 2db9aa360f9ffbadb22174f05b98ef7db19b5554 | identical |
| builds/demo74/test3.mjs | 829ec88286f1c511baeed2a81c0a20bbfdbc77ac | identical |
| builds/demo74/index.html | 3da792d2c9e9529024c41a403d269b55bb1d9abe | identical |

- `git diff 22cac02..c109c03 -- builds/demo74` = 0 lines.
- The full old-vs-new diff is exactly the tuning delta in builds/demo73 (9 files, +1523/−177) — i.e. the only change the rebase introduced is the new parent/stack underneath, none of it inside the Flicker tree.

## Delta footprint

Git-level, vs stack base (b6550d4..c109c03): the whole new tree `builds/demo74` — 538 files changed, 926,632 insertions(+) (demo74 is a new directory relative to both ebd9b62 and b6550d4, so git sees it as an addition, not an edit).

Logical footprint (Flicker delta, demo74 vs demo73@ebd9b62 — re-verified hub-side this tick, matches EE 1365 exactly):

- builds/demo74/world.js: +92 / −19
- builds/demo74/game3.js: +36 / −8
- builds/demo74/test3.mjs: +201 / −1
- builds/demo74/_built_module3.mjs: +128 / −27 (regenerated)
- builds/demo74/index.html: +128 / −27 (regenerated)
- build3.py, page3.html, cdp_test3.mjs, lite.html untouched (per EE 1365 record; consistent with the tree-hash identity above).

## Test evidence (carried, not re-run — justified by zero byte movement)

- Unit (EE 1367-1368, hub-side, demo74): **1302 passed / 0 failed** (incl. 36 Flicker checks). Stands.
- Jenkins e2e: **nova-fox-e2e build #59: SUCCESS, 265 passed / 0 failed**, no new failure names vs baseline #57 (demo73, 265/0). Stands.
- No unit re-run performed and no Jenkins trigger made this tick, per the brief's no-byte-moved branch.
- Ship token check after rebase: builds/demo74/index.html carries **exactly 1× `NF_SHIP_EE:1361`** (inherited, unstamped — no new stamp applied).

## Semantic stacking note (for the consumer — IMPORTANT, distinct from the git result)

Git-level stacking is clean because the two features live in different tree paths. Semantically they overlap: BOTH features modify the same logical files' content.

- Tuning v2 (in builds/demo73): world.js, game3.js, test3.mjs, plus rebuilt _built_module3.mjs / index.html (and lite.html, assets/1361 manifest+phext).
- Flicker (in builds/demo74): world.js, game3.js, test3.mjs, plus regenerated _built_module3.mjs / index.html.
- **Overlapping logical files: world.js, game3.js, test3.mjs, _built_module3.mjs, index.html.**

The consumer's single-tree build will therefore need to combine both deltas in ONE tree (apply the Flicker world.js/game3.js/test3.mjs changes on top of the tuned world.js/game3.js/test3.mjs, then rebuild the generated artifacts) — the git rebase here does NOT perform that combination, and it was not attempted in this tick. A textual/semantic conflict may still surface at consumer build time even though this producer rebase was conflict-free.

## Merge request (for DEV-LOOP-LOG)

- Item: THE FLICKER (monster stream)
- Tree: builds/demo74, worktree ~/nf-flicker (hub), branch `flicker-build`
- Feature commit (merge-ready, rebased): `c109c03dbdff26d90578442aca2c60af2599e726`
- Supersedes (pre-rebase): `22cac02b9832c3608c5ee20d4059aeb02b9f0f79`
- Delta base / stack base: `b6550d4b5654bd8238f2515023a47e3f33a00c7d` (tuning v2 on exo head ebd9b62)
- Delta footprint: see above (git: new builds/demo74 tree, 538 files; logical: world.js +92/−19, game3.js +36/−8, test3.mjs +201/−1, regenerated _built_module3.mjs +128/−27, index.html +128/−27)
- Test evidence: unit 1302/0; Jenkins nova-fox-e2e #59 SUCCESS 265/0, no new failure names vs #57. Carried across the rebase — zero feature bytes moved (blob-verified).
- REBASE-NEEDED flags: none (count 0).
- Not pushed, not staged, not stamped. Awaiting consumer merge window (after tuning v2, in log order).

## Uncertainties

- None on hashes/counts — all read back hub-side this tick. The one open risk is the consumer-time semantic combination noted above, which is a known/expected step, not an uncertainty in this tick's evidence.
