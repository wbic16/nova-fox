# Producer EE 1624 — F-GAME-94 (HP bars) REBASE — RESULT: REBASE DONE, MERGE-READY

## Verdict
**REBASE DONE + MR-ready.** The demo128 F-GAME-94 delta was three-way merged onto the stack head demo136 (F-GAME-93 rebase) in a fresh producer tree **demo137**. game3.js and page3.html merged clean; world.js had exactly the one consumer-named conflict (the spawn hp line) and test3.mjs exactly the one consumer-named conflict (the PRESENCE EOF anchor), both resolved by the producer as specified below. Unit is exactly **2236 passed / 0 failed** (2218 demo136 + 18 F-GAME-94). Committed and pushed as new producer branch `ee1624-fgame94-rebase` — NOT landed on exo, NOT stamped (NF_SHIP_EE stays 1621, exactly 1×), NOT staged, no Jenkins/e2e triggered, no awsbox contact.

## 1. Recon (recon.out) — PASS, no deviations
- ls-remote exo == **4cb8b3ac5e66f7aa4844de0b4702bde4b171ed91** — exactly the expected head (demo135). Head had NOT moved at recon, merge, or push time (re-verified at push: ls-remote exo still 4cb8b3a).
- ls-remote `ee1622-fgame93-rebase` == **553786b36f81a1371db02cadbda2cbfeec25cd1b** (stack head, demo136) and ls-remote `ee1610-hp-bars` == **7950bdad62e8f11b6ce0291c5b4a42d645f54f30** — both exactly as briefed.
- demo136 in the F93 producer branch tree: NF_SHIP_EE:1621 exactly **1×**; index.html sha256 d918031d8b869d6e16c7191544daf1e291e5124d7655c734fcaebb9f6778021a.
- ~/nf-repo untouched: still on producer branch ee1613-recoil-aggression @ b3de164, tracked-dirty 0. All work in fresh worktree **~/nf-producer-ee1624-f94** at origin/ee1622-fgame93-rebase.
- **demo137 verified FREE everywhere** (all hub worktrees, ~/nf-repo/builds, every remote branch, origin/exo tree) and used — no tree-number deviation. Branch name `ee1624-fgame94-rebase` was also free.

## 2. Merge (merge.out, inspect.out, inspect2.out, inspect3.out)
Fresh worktree at 553786b, branch ee1624-fgame94-rebase; demo137 = copy of builds/demo136 (1676 files). Three-way `git merge-file` per file (current = demo136 files, base = demo126 @ e0d4a6702e30dc715cc02b3fa868ee9129982868, other = demo128 HP-bars @ 7950bdad62e8f11b6ce0291c5b4a42d645f54f30):
- `game3.js` — rc=0, **clean**, 0 conflict markers. `node --check` clean. (Carries both the stack's F-GAME-93 aggroDiag wiring and F94's syncHpBarSprite/hpBarSprites/bossbar mirror.)
- `page3.html` — rc=0, **clean**, 0 conflict markers. (Carries both #aggrodiag and #bossbar/#boss-fill.)
- `world.js` — rc=1, **exactly 1 conflict hunk** (merged-file lines 2776–2780), solely the consumer-named spawn hp line.
- `test3.mjs` — rc=1, **exactly 1 conflict hunk** (merged-file lines 13209–13438), solely the consumer-named PRESENCE EOF anchor. No other conflict anywhere.

### Exact conflict resolutions
**world.js** (resolved demo137/world.js):
- Line 2776: `hp: spawnHp, maxHp: spawnHp, // THE BRACEHOLD: hp 4, …` — the F-GAME-94 side replaces the stack's inline hp ternary, as briefed. The `const spawnHp = …` definition (line 2738) merged cleanly from the F94 side.
- **Stack preservation (producer resolution, inspect3.out evidence):** the stack's hp table gives the **moss** kind hp 3 — a kind added after demo126 (EE 1608) — but F94's two hp tables predate it and would default moss to 2. `kind === "moss" ? 3 :` was inserted, in the stack ternary's own order (after thicket), into BOTH F94 tables: the `spawnHp` const (line 2738) and `monsterMaxHp` (line 643). Every other value in both tables is byte-identical to F94's. Without this, a spawned moss's bar scale (and the pure helper's answer) would have regressed 3→2.
- Nothing from the stack side lost: the F-GAME-95 field `strikeFlinchTicks: 0` on the guardTicks line and all other stack fields merged cleanly outside the hunk; asserted `strikeFlinchTicks` count merged == current == 5. `node --check` clean (checked as .mjs).

**test3.mjs** (resolved demo137/test3.mjs) — EOF order exactly as briefed:
- Line 13209: `// ---------- ExoSand PRESENCE FIX (EE 1609, F-GAME-77/78): … ----------` — PRESENCE block stays where the stack has it.
- Line 13271: `// === F-GAME-93 (EE 1610): the F1 aggro diagnostic =====================` — F-GAME-93 block immediately after PRESENCE.
- Line 13341: `// ---------- F-GAME-94: HP bars on monsters and the boss ----------` — F-GAME-94 block immediately after F-GAME-93.

Same shared-tail factoring as the F93 rebase: all three blocks sit at EOF and each ends, in its own file, with the identical closing `}` + summary tail, so `git merge-file` factored that tail out as the common suffix — the current side contains PRESENCE (complete) + the F-GAME-93 block minus its closing brace, and the other side contains the F-GAME-94 block minus its closing brace. The resolution is: current side verbatim + `}` (closes F-GAME-93) + other side verbatim + the shared suffix (closes F-GAME-94). Both sides are byte-verbatim subsequences of the resolved file (asserted in resolve3); marker counts: PRESENCE header 1×, F-GAME-93 header 1×, F-GAME-94 header 1×, `EE1609 pin` 8× (= current file), `F-GAME-93` 17× (= current file), `F-GAME-94` 19× (= other file). No assertion weakened, removed, or edited in any block.

First resolution attempt (resolve.out) failed its own assertion gate before writing test3: the conflict-split regex was not line-anchored, so it matched the trailing `=======` run inside the F-GAME-93 banner header line and split mid-block. Diagnosed in resolve2.out (the "other" capture demonstrably contained F-GAME-93 text), and redone from a fresh merge-file in resolve3.out with line-anchored markers (`^=======$`). The failed attempt never reached the tree as a counted result — the build/unit run inside resolve.out ran against the still-conflicted test3 copy and failed `node --check` exactly as that gate is meant to catch; the tree was overwritten by the resolve3 resolution before commit. (World.js resolution in resolve.out was sound and stands.)

## 3. Build + unit (resolve3.out)
- Build hub-side, `python3 build3.py` full mode in demo137: exit 0, narration healthy — **"38 beats embedded, 28 in manifest"** (10 banter takes hooked, 0 unrecognized; intro film NOT EMBEDDED as expected). index.html **6,512,331 bytes**, sha256 **c3594549591e1403d3251f5a25b959e9dee96f0015d21af87ddcda88fce6d2a6**, NF_SHIP_EE:1621 exactly 1× (inherited, not stamped).
- Unit hub-side, `node test3.mjs` in demo137: **2236 passed, 0 failed**, exit 0 — exactly the expected 2218 (demo136) + 18 (F-GAME-94). No pin-by-pin discrepancy to explain.
- `node --check` clean on world.js (as .mjs), game3.js, and test3.mjs.

## 4. Commit + push (push.out)
- Commit **8ce1551a3af594bf19ff69341654297fe6e9f446** — ONLY builds/demo137/ (1676 files, 0 files outside the tree), on branch **ee1624-fgame94-rebase**, pushed as a NEW branch, never forced. ls-remote read-back: `8ce1551a3af594bf19ff69341654297fe6e9f446 refs/heads/ee1624-fgame94-rebase` — matches local HEAD. exo unchanged at 4cb8b3a; F93 branch unchanged at 553786b. Worktree clean after push.

## 5. Delta footprint (vs demo136, intent-to-ship broadcast)
Differing files: **world.js, game3.js, page3.html, test3.mjs** (hand-edited F-GAME-94 delta, rebased) + built **index.html, _built_module3.mjs**. Nothing else differs.

## 6. Confirmations
- demo135, demo136, and demo128 sources were NOT edited (demo137 is a copy; F94 demo128 files were read only via `git show`; producer worktree status before commit showed only `?? builds/demo137/`, and tracked status of demo135/demo136 in the worktree is clean after push).
- exo untouched (ls-remote identical before and after: 4cb8b3ac5e66f7aa4844de0b4702bde4b171ed91). Nothing stamped (NF_SHIP_EE remains 1621, exactly 1 valued occurrence), nothing staged to awsbox, no awsbox contact, no Jenkins/e2e triggered, webroot untouched, no force-push, no PR merged.
- Rulings preserved: Lance unruled/dormant, token (n)/(o) draft behavior, $6 via Gumroad only.

## 7. Merge request (for the consumer / DEV-LOOP-LOG)
- **MR (re-recorded, supersedes the EE1610 MR's tree/branch):** F-GAME-94 HP bars on monsters and the boss — tree **demo137**, branch **ee1624-fgame94-rebase @ 8ce1551a3af594bf19ff69341654297fe6e9f446**, delta base demo136 @ 553786b (stack head = exo 4cb8b3a + F-GAME-93 rebase). Delta footprint: builds/demo137/{world.js, game3.js, page3.html, test3.mjs, index.html, _built_module3.mjs} vs demo136. Test evidence: unit **2236/0** hub-side (producer-run; consumer gates still owed: unit + Jenkins e2e at the merge window). REBASE-NEEDED flag on F-GAME-94 is answered by this rebase.

## Evidence files (this directory)
RESULT.md, recon.out, merge.out, inspect.out, inspect2.out, inspect3.out, resolve.out (failed first test3 resolution — retained), resolve2.out (diagnosis), resolve3.out, push.out, hub-recon.sh, hub-merge.sh, hub-inspect.sh, hub-inspect2.sh, hub-inspect3.sh, hub-resolve.sh, hub-resolve2.sh, hub-resolve3.sh, hub-push.sh, runner.sh. Hub-side: ~/nf-producer-ee1624-f94 (worktree, clean), /tmp/ee1624/ (base/other/current + merged files), /tmp/ee1624-build.log, /tmp/ee1624-unit.log.
