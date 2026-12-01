# Producer EE 1631–1632 — F-GAME-52 Portal Integration Slice 1 ("Arrival tells the truth") REBASE — RESULT: REBASE DONE, MERGE-READY

## Verdict
**REBASE DONE + MR re-recorded.** The demo133 F-GAME-52 delta was three-way merged onto the current exo head tree demo141 (consumer EE 1630 ship) in a fresh producer tree **demo142** (verified FREE). world.js and game3.js merged **clean** — exactly as the consumer flagged; test3.mjs had exactly the one consumer-named EOF conflict, resolved per the F93/F94 shared-tail precedent (stacked blocks first, portal block after, each byte-verbatim with its own closing brace). Unit is exactly **2296 passed / 0 failed** (2279 demo141 + 17 portal-arrival) — the expected arithmetic, no discrepancy. Committed and pushed as new producer branch `ee1632-fgame52-rebase` @ **8e8212c36d7d4e013ea9f38803e45f806c884bf7** (branch renamed from ee1631-… at push because EE had advanced to 1632, per the F-GAME-96 precedent) — NOT landed on exo, NOT stamped (NF_SHIP_EE stays 1630, exactly 1×), NOT staged, no Jenkins/e2e triggered, no awsbox contact. EE at start 1631, at push 1632.

## 1. Recon (recon.out) — PASS, no mismatch
- ls-remote exo == **a55d61ded7c84684d0b7b9b61b50f88fdd43c9b4** (demo141 stamp EE 1630 head, unmoved at recon/merge/push); `ee1617-portal-arrival` == **f1498fc04cf1c68bf68f040c6761a94162526ee4** — both exactly as briefed. exo did NOT move during the tick (push read-back still a55d61d), so no cadence-commit deviation arose.
- demo141 NF_SHIP_EE:1630 exactly 1× in index.html; demo141 index.html sha256 `39a3e32d…` matches the consumer EE 1628–1630 ship record exactly.
- Base commit e63b21e324195fe35b9f1d90caf21d25129c533e verified present (type commit, contains builds/demo131).
- F-GAME-98 branch `ee1626-fgame98-key-dialog` @ a221824 exists on origin but was NOT landed in the base: demo141's test3.mjs contains zero F-GAME-98 content (resolved-file grep F98=0), so it was ignored per the brief — its EOF block is not in demo142 and will meet the portal block at a later consumer window, not here.
- ~/nf-repo untouched: still on ee1613-recoil-aggression @ b3de164, tracked-dirty 0. All work in fresh worktree **~/nf-producer-ee1631-f52** at origin/exo.
- **demo142 verified FREE** across all hub worktrees, ~/nf-repo/builds, every remote branch, and origin/exo — used as briefed, no deviation.

## 2. Merge (merge.out, inspect.out, resolve.out)
Fresh worktree at a55d61d; demo142 = copy of builds/demo141 (1733 files). Three-way `git merge-file` per file (current = demo141 files, base = demo131 @ e63b21e, other = demo133 F-GAME-52 @ f1498fc).
- `world.js` — rc=0, **clean**. `diff current→resolved` = **24 changed lines**, exactly equal to `diff base→other` = **24** — the resolved world.js carries precisely the F52 delta (arrivalBeatId / yawFacing / arrivalLineFor helpers).
- `game3.js` — rc=0, **clean**. `diff current→resolved` = **58 changed lines**, exactly equal to `diff base→other` = **58** — precisely the F52 delta (doCross arrival rework, silent-threaded rescue seam).
- `test3.mjs` — rc=1, **exactly 1 conflict hunk** (merged lines 13453–13923), solely the consumer-named EOF anchor: current side carries the stacked F-GAME-93 + F-GAME-94 + F-GAME-97 EOF blocks; other side carries the 17-check portal-arrival block; merge-file factored the blocks' shared final closing `}` out as the common suffix — the same shared-tail subtlety as the F93/F94/F96/F97 rebases.

### Exact conflict resolution
**test3.mjs** (resolved demo142/test3.mjs) — EOF order PRESENCE → F-GAME-93 → F-GAME-94 → F-GAME-97 → F-GAME-52:
- Construction (resolve.out, python, marker-anchored, all assertions green before writing): stack side (F93+F94+F97 content) + the shared closing `}`, then the portal side + the shared closing `}` again — each block receives its own closing brace, as in the F97 rebase.
- Assertions all green: conflict markers 0; total `check(` resolved 2255 == current 2238 + 17 (other 2153 == base 2136 + 17, consistent); portal-arrival checks resolved 17 == other 17; headers PRESENCE / F-GAME-93 / F-GAME-94 / F-GAME-52 each exactly 1× (the F-GAME-97 header string counts 2× — its comment header plus its own console.log line, exactly as in the demo141 source); F-GAME-98 count 0. No assertion weakened, removed, or edited; no producer content hand-edited beyond the shared-tail/brace composition. `node --check` clean on world.js (as .mjs), game3.js, and test3.mjs — the shared-brace subtlety did NOT bite.

## 3. Build + unit (verify.out)
- Build hub-side, `python3 build3.py` full mode in demo142: exit 0, narration healthy — **"38 beats embedded, 28 in manifest"** (10 banter takes hooked, 0 unrecognized; intro film NOT EMBEDDED as expected). index.html **6,529,283 bytes**, sha256 **97bbce6abf28eab82eb8fc96a1e07a3efa601b0dbe664593a8a6c102dac4c937**, NF_SHIP_EE:1630 exactly 1× (inherited, not stamped). `arrivalBeatId` present in index.html and _built_module3.mjs (2× each).
- Unit hub-side, `node test3.mjs` in demo142: **2296 passed, 0 failed**, exit 0 — exactly the expected 2279 (demo141 consumer gates) + 17 (F-GAME-52 portal-arrival). No arithmetic discrepancy to explain.
- `node --check` clean on world.js (as .mjs), game3.js, and test3.mjs, re-run on the applied tree files.
- Footprint vs demo141: world.js, game3.js, test3.mjs DIFFER (the hand-edited delta); page3.html, build3.py, music.js IDENTICAL.

## 4. Commit + push (push.out)
- Commit **8e8212c36d7d4e013ea9f38803e45f806c884bf7** — ONLY builds/demo142/ (1733 files staged, 0 outside the tree), on branch **ee1632-fgame52-rebase**, pushed as a NEW branch, never forced. ls-remote read-back: `8e8212c36d7d4e013ea9f38803e45f806c884bf7 refs/heads/ee1632-fgame52-rebase` — matches local HEAD. Worktree clean after push. exo unchanged at a55d61d; portal branch unchanged at f1498fc.

## 5. Delta footprint (vs demo141, intent-to-ship broadcast)
Differing files: **world.js, game3.js, test3.mjs** (hand-edited F-GAME-52 delta, rebased) + built **index.html, _built_module3.mjs** (regenerated by build3.py, never hand-merged). Nothing else differs.

## 6. Confirmations
- demo141 and demo133/demo131 sources were NOT edited (demo142 is a copy; F52 demo133 and base demo131 files were read only via `git show`; worktree status before commit showed only `?? builds/demo142/`).
- Nothing stamped (NF_SHIP_EE remains 1630, exactly 1 occurrence), nothing staged to awsbox, no awsbox contact, no Jenkins/e2e triggered, webroot untouched, no force-push, no PR merged, F-GAME-98 untouched.
- Rulings preserved: Lance unruled/dormant, token (n)/(o) draft behavior, $6 via Gumroad only.

## 7. Merge request (for the consumer / DEV-LOOP-LOG)
- **MR (re-recorded, supersedes the EE 1617–1619 MR's tree/branch):** F-GAME-52 Portal Integration Slice 1 — "Arrival tells the truth" — tree **demo142**, branch **ee1632-fgame52-rebase @ 8e8212c**, delta base demo141 @ a55d61d (current exo head; the EE 1630 consumer ship carrying F-GAME-93/94/96/97 + Modularization Step 1). Delta footprint: builds/demo142/{world.js, game3.js, test3.mjs, index.html, _built_module3.mjs} vs demo141. Test evidence: unit **2296/0** hub-side (producer-run; consumer gates — unit + Jenkins e2e under the Consumer Gate Standard — still owed at the merge window). **REBASE-NEEDED flag on F-GAME-52 is CLEARED.**

## Evidence files (this directory)
RESULT.md, recon.out, merge.out, inspect.out, resolve.out, verify.out, push.out, hub-recon.sh, hub-merge.sh, hub-inspect.sh, hub-resolve.sh, hub-verify.sh, hub-push.sh, runner.sh. Hub-side: ~/nf-producer-ee1631-f52 (worktree, clean), /tmp/ee1631/ (base/other/current + merged + resolved files), /tmp/ee1631-build.log, /tmp/ee1631-unit.log.
