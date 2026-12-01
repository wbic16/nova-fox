# RESULT — F-GAME-98 rebase (producer, EE 1636–1637)

Item: F-GAME-98 (license-key dialog accepts a key) — REBASE-NEEDED producer answer.
Outcome: **MERGE-READY.** New producer branch pushed and verified. Nothing staged, stamped, shipped, or pushed to exo; no Jenkins triggered.

## Recon (hub: aletheia-core, ~/nf-repo + worktrees)

- Task-context exo head: `a55d61ded7c84684d0b7b9b61b50f88fdd43c9b4` (demo141, NF_SHIP_EE:1630) — exists locally, log verified (`a55d61d demo141: stamp NF_SHIP_EE:1630`).
- **Remote changed mid-run (Ion Cannon landing live):** `git ls-remote origin` at recon returned ONLY `035c9ffae337931d12f5c297e45b41fe1250dae1 refs/heads/exo` — a fresh "Initial commit" (LICENSE only, authored Sun Nov 29 22:47:11 2026 -0600) — plus HEAD. All prior remote branches (incl. `ee1626-fgame98-key-dialog`) were pruned from remote-tracking by the fetch. Hub origin URL is unchanged (`git@github.com:wbic16/nova-fox.git` in every worktree checked); no clone was re-pointed and no repo was created/renamed by this run. The producer branch was pushed the normal way and landed in `wbic16/nova-fox` as it now exists; the consumer should note the branch's history is the pre-rename lineage (parent = consumer-ee1633 local commit), unrelated to the new 035c9ff initial commit.
- F-GAME-98 branch tip: local branch `ee1626-fgame98-key-dialog` = `cb71d156fbfd9f7f73a4db0ee8ddcb4ae9ec842d` — matches the log's recorded amended tip (a221824 + amendment cb71d15) exactly; no newer tip. (Remote copy no longer exists per the rename note above; the hub worktree `~/nf-wt-fgame98` holds the branch.)
- Stack commit: `consumer-ee1633` local branch present at `257d7d9b2a10a0c063307e363d8edd403dcdb7d3` (worktree `~/nf-consumer-ee1633`, demo143 tree on disk) — **stack source used: demo143 content from this commit, no reconstruction needed.**
- F52 branch: `ee1632-fgame52-rebase` = `8e8212c36d7d4e013ea9f38803e45f806c884bf7` ✓. Snapshot discipline: `ee1631-git-snapshot-discipline` = `9ed5ac1dd174f4d5f501b7ad034d4cff5f30f968` ✓.

## Tree number

- **demo144.** Free-check evidence: scanned every hub worktree's `builds/` (via `git worktree list`) — demo142 is taken (`~/nf-gitfix-wt`, `~/nf-producer-ee1631-f52`), demo143 is the consumer's (`~/nf-consumer-ee1633`), no demo144 exists in any worktree, in `~/nf-repo/builds`, or on any remote branch. Created in fresh worktree `~/nf-producer-ee1636-f98` (detached at 257d7d9, then branched) via the stack's own `copy-tree.sh builds/demo143 builds/demo144` (0 snapshot dirs carried; new tree 18M).

## Per-file merges (three-way git merge-file; base = demo135 @4cb8b3a, other = F98 demo140 @cb71d15, current = demo143)

- **page3.html: CLEAN** (rc=0, no markers).
- **game3.js: 1 conflict hunk — resolved as a union, flagged here as a judgment call.** The consumer's "merged clean" was against the pre-amendment delta; the cb71d15 amendment rewrote the splash-dismiss line (`#authprompt` guard) at the exact spot where the stack carries F-GAME-93's F1 block (landed via demo141). Resolution preserved both sides byte-verbatim: the F98 amended splash line first, then the F-GAME-93 comment + F1 line verbatim after it. No code dropped from either side; both features' pins pass (see unit). If the consumer disagrees with this union, the hunk is at demo144/game3.js lines 12321–12328 and is trivially separable.
- **test3.mjs: 1 conflict, the named EOF-anchor collision — resolved exactly per the consumer instruction.** The conflict region (524 lines) was the whole stacked tail vs the F98 block at the shared EOF summary anchor. Resolution shape: stacked blocks verbatim in stack order (…PRESENCE → F-GAME-93 → F-GAME-94 → F-GAME-97 → F-GAME-52 portal block), portal block closed with its own `}`, blank line, then the **F-GAME-98 pin block placed AFTER the portal block, byte-verbatim, with its own closing brace**, then the shared summary lines. Each block appears exactly once.
- Assertion accounting: `check(` counts — demo135 base 2164, F98 demo140 2179 (+15), demo143 stack 2255, **demo144 resolved 2270 = 2255 + 15**. No assertion weakened, none dropped.

## Build + test (hub-side, in demo144)

- `python3 build3.py` full: rc=0, index.html (Full) 6,528,381 bytes. Then `python3 build3.py --lite`: rc=0 (per the EE 1633 build-procedure finding — the full build alone leaves `assets/1630/manifest.json` absent and unit ENOENTs on it; the lite pass emits it: "assets/1630/: 54 files + manifest.json", git-guard confirms rule 6 holds). First unit attempt failed on exactly that ENOENT before the lite pass; not a code failure.
- Syntax: `node --check` on test3.mjs OK; game3.js checked as a module copy (top-level await — plain `node --check` on the .js rejects it identically on the unmodified stack file) OK.
- **Unit: 2311 passed, 0 failed** (`node test3.mjs`, rc=0) = stack 2296 + 15 F98 pins, exactly the expected total. F98 original + addendum pins all pass against the built page.
- NF_SHIP_EE: `NF_SHIP_EE:1630` appears exactly once in built index.html — inherited, **not stamped**.

## Commit + push

- Branch: **ee1637-fgame98-rebase** (EE computed at push time: floor((now−1795327200)/420)+1 = 1637)
- Commit: **5235bb389f73a467f6219ef2574861eb300c9022** (parent 257d7d9, the stack)
- Tree commit: 104 files, all under `builds/demo144/`; **0** `assets/[0-9]*/` snapshot paths staged (root .gitignore rule 6 verified via git check-ignore + staged-list scan).
- Push: new branch, never forced. **ls-remote read-back verified:** `5235bb389f73a467f6219ef2574861eb300c9022 refs/heads/ee1637-fgame98-rebase`.

## Delta footprint (intent-to-ship broadcast)

Source delta vs the stack (demo143): `builds/demo144/game3.js`, `builds/demo144/page3.html`, `builds/demo144/test3.mjs` (plus their built outputs inside the new tree: index.html, lite.html, _built_module3.mjs). The tree itself is new (demo144, copied from demo143 via copy-tree.sh).

## MERGE REQUEST (ready to paste into DEV-LOOP-LOG.md)

```
MERGE REQUEST — F-GAME-98 (license-key dialog accepts a key), REBASED (EE 1637)
- Item: F-GAME-98 — typing guard generalized to every field, board hands the pointer back, purse click lands on the key field; addendum: sign-in card (#authprompt) takes its clicks/keys, renders viewport-centered.
- Tree: demo144 (fresh worktree ~/nf-producer-ee1636-f98 on aletheia-core; copied from demo143 via copy-tree.sh)
- Branch/commit: ee1637-fgame98-rebase @ 5235bb389f73a467f6219ef2574861eb300c9022 (ls-remote verified)
- Delta base (the stack): consumer-ee1633 @ 257d7d9b2a10a0c063307e363d8edd403dcdb7d3 = demo141@a55d61d + F-GAME-52 portal delta (8e8212c) + git snapshot discipline (9ed5ac1). NOTE: remote exo moved mid-run to a fresh initial commit 035c9ff (Ion Cannon rename/recreation landing); this branch's parent is the local consumer-ee1633 commit — consumer lands the delta, not the branch history.
- Delta footprint vs stack: builds/demo144/{game3.js, page3.html, test3.mjs} + built outputs (index.html, lite.html, _built_module3.mjs) in the new demo144 tree (104 files committed, 0 snapshot paths).
- Merges (three-way merge-file, base demo135@4cb8b3a, other F98 demo140@cb71d15): page3.html clean; game3.js 1 hunk union-resolved (F98 #authprompt splash line + F-GAME-93 F1 block, both verbatim — amendment-era collision, see RESULT.md); test3.mjs EOF anchor resolved per instruction (F98 pin block after the F-GAME-52 portal block, each byte-verbatim once, own closing braces; check( 2255+15=2270).
- Test evidence: build full+lite rc=0; unit hub-side node test3.mjs = 2311 passed / 0 failed (stack 2296 + 15 F98 pins); NF_SHIP_EE:1630 inherited exactly once, not stamped. E2E: not run (producer scope; consumer gates apply).
- REBASE-NEEDED flag on F-GAME-98: CLEAR — the rebase the EE 1633–1635 consumer window requested is done and merge-ready above.
```

The REBASE-NEEDED flag on F-GAME-98 should be **cleared**.

## Supporting files in this directory

- `hub-build-unit-tails.txt` — tails of the hub full-build log, lite-build log, and the green unit run (full logs remain hub-side at /tmp/f98rebase/ on aletheia-core: build-full.log, build-lite.log, unit2.log, plus merge bases and the two resolver scripts resolve_game.py / resolve_test.py).
