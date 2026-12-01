# RESULT — F-GAME-98 rebase-fresh (producer, EE 1640–1641)

Item: F-GAME-98 (license-key dialog accepts a key) — producer answering the REBASE-NEEDED flag from the EE 1638 consumer window.
Outcome: **MERGE-READY — rebase done.** New producer branch pushed and ls-remote verified. Nothing staged, stamped, shipped, or pushed to exo; no Jenkins triggered; no awsbox contact.

## 1. Recon (recon.out) — PASS, no deviation, no STOP condition triggered
- Fresh exo: `git ls-remote origin exo` == **c443d5c6ed614e9a3d58d726ed7b4a103bd88669** ✓
- consumer-ee1638 local == **b32bf55519a54cf2659deba2ceb0e02f745e6f13** ✓; worktree ~/nf-consumer-ee1638 at that commit, status clean (0 lines), demo145 present.
- ee1637-fgame98-rebase (ls-remote) == **5235bb389f73a467f6219ef2574861eb300c9022** ✓
- Delta base commit consumer-ee1633 == 257d7d9b2a10a0c063307e363d8edd403dcdb7d3 ✓
- demo145 built index sha256 == **97bbce6abf28eab82eb8fc96a1e07a3efa601b0dbe664593a8a6c102dac4c937** ✓; NF_SHIP_EE:1630 exactly 1×.
- ~/nf-repo main checkout untouched (tracked-dirty 0 before and after).

## 2. Tree number — demo146, verified FREE
Checked: every hub worktree's builds/ on disk (no demo146 anywhere), ~/nf-repo/builds (old lineage, tops out below demo142), origin/exo tree (only builds/demo142), all local branch trees + all remote branch heads (re-checked in hub-work.sh before creation — no hit), and ls-remote (only exo, ee1637-fgame98-rebase, mint-initial tag). Fresh producer worktree **~/nf-producer-ee1640-f98fresh** created detached at b32bf55; ~/nf-consumer-ee1638, ~/nf-repo, and all other worktrees undisturbed. demo146 copied from demo145 with the repo's `copy-tree.sh` (0 snapshot dirs carried, 18M; demo146 sources byte-identical to demo145 pre-merge, index sha 97bbce6a… pre-build).

## 3. Per-file merges (three-way git merge-file; base = demo143 @257d7d9, other = demo144 @5235bb3, current = demo146/demo145-derived)
Key structural fact found this run: **demo145's game3.js / page3.html / test3.mjs are byte-identical to the demo143 base files** (diff = 0 lines each; the EE 1638 RESULT already noted demo145's built index was byte-identical to EE 1633's demo143 build). The portal block the fresh tree lacked in EE 1638 is present in demo145-as-landed, so the F98 delta now applies directly:
- **game3.js: CLEAN** (rc=0, 0 markers; delta 111 diff lines vs demo145, merged result byte-identical to demo144's game3.js).
- **page3.html: CLEAN** (rc=0, 0 markers; 34 diff lines; byte-identical to demo144's).
- **test3.mjs: CLEAN** (rc=0, 0 markers; 107 diff lines; byte-identical to demo144's). No hand resolution was needed anywhere — the shared-tail precedent shape falls out of the three-way merge itself (see §4).
- **game3.js union point — recorded as briefed:** the prior rebase's union (F98 #authprompt splash-dismiss line vs F-GAME-93 F1 block) did NOT need hand resolution here, and the brief's tentative note that "F93 is not present on this stack" proved **wrong on the actual tree**: F-GAME-93 IS present in demo145/demo143 sources (F1 aggro-diagnostic block, e.g. merged game3.js line 12322 comment + line 6930 section header). The merge carried both verbatim with no conflict: the F98 amended splash line stands at merged line 12321 (`if (state.splash && !(e.target … closest("#authprompt"))) dismissSplash(); // … F-GAME-98 (addendum) …`, exactly 1×, absent from base/current, present in other) immediately followed by the F-GAME-93 F1 comment/block at 12322. No union was forced; nothing was hand-invented.

## 4. test3.mjs EOF block order + check accounting
- EOF tail order in merged test3.mjs: …stacked blocks… → **F-GAME-52 portal block** (header line 13856, `// ---------- F-GAME-52 slice 1 (EE 1617): arrival tells the truth ----------`, exactly 1×) → **F-GAME-98 pin block AFTER it** (header line 13928, `== F-GAME-98: the license-key dialog accepts a key, and sits centered ==`, exactly 1×), F98 block closes with its own `}`, then the shared summary lines (`${pass} passed, ${fail} failed`). Every stacked block byte-verbatim exactly once (merged file is byte-identical to demo144's test3.mjs, which the EE 1636–1637 rebase constructed to exactly this shape).
- check() accounting in test3.mjs: base demo143 = 2255, other demo144 = 2270 (+15 F98), current demo145 = 2255, **merged demo146 = 2270 = 2255 + 15**. No assertion weakened or dropped.
- Syntax: `node --check` clean on test3.mjs and on game3.js (as module copy).

## 5. Build + unit (hub-side, demo146) — GREEN
- `python3 build3.py` full: exit 0 (narration healthy: 38 beats embedded, 28 in manifest; index.html Full 6,528,381 bytes — same size as the EE 1637 demo144 build). Then `--lite`: exit 0; git-guard printed **"builds/demo146/assets/1630 ignored + untracked (rule 6 holds)"**; package 54 files + manifest.json under assets/1630.
- Built index.html sha256: **671ebc1800b30882a150d9fb3be24fdf726cbac70159889057369c7cf3559821**
- **Unit: 2311 passed / 0 failed** (`node test3.mjs`, exit 0) = demo145's 2296 + 15 F98 pins, exactly as expected.
- NF_SHIP_EE:1630 appears **exactly once** in built index.html — inherited, **NOT stamped** (producer).

## 6. Commit + push
- Branch: **ee1641-fgame98-rebase-fresh** (EE at push time: floor((now−1795327200)/420)+1 = 1641)
- Commit: **1b6b167f938a6abf44723456de87b257dc2bcaf7** (parent b32bf55, demo145-as-landed)
- 104 files, all under builds/demo146/; **0** `assets/[0-9]*/` snapshot paths; worktree clean after commit.
- Push: new branch, never forced. **ls-remote read-back verified:** `1b6b167f938a6abf44723456de87b257dc2bcaf7 refs/heads/ee1641-fgame98-rebase-fresh`. exo unchanged before/after: c443d5c6ed614e9a3d58d726ed7b4a103bd88669.

## 7. MERGE REQUEST (draft, for DEV-LOOP-LOG.md)

```
MERGE REQUEST — F-GAME-98 (license-key dialog accepts a key), REBASED-FRESH (EE 1641)
- Item: F-GAME-98 — typing guard generalized to every field, board hands the pointer back, purse click lands on the key field; addendum: sign-in card (#authprompt) takes its clicks/keys, renders viewport-centered.
- Tree: demo146 (fresh producer worktree ~/nf-producer-ee1640-f98fresh on aletheia-core; copied from demo145 via copy-tree.sh)
- Branch/commit: ee1641-fgame98-rebase-fresh @ 1b6b167f938a6abf44723456de87b257dc2bcaf7 (ls-remote verified; exo untouched at c443d5c)
- Delta base: demo145-as-landed @ consumer-ee1638 b32bf55519a54cf2659deba2ceb0e02f745e6f13 (fresh exo c443d5c + F-GAME-52 Portal Slice 1 landed clean, unit 2296/0)
- Delta footprint vs delta base: builds/demo146/{game3.js, page3.html, test3.mjs} + built outputs (index.html, lite.html, _built_module3.mjs) in the new demo146 tree (104 files committed, 0 snapshot paths).
- Merges (three-way merge-file, base demo143@257d7d9, other demo144@5235bb3): ALL CLEAN rc=0, 0 markers — demo145 sources are byte-identical to the demo143 base, so the F98 delta (incl. the test3.mjs EOF tail) applies directly now that the F52 portal block is present in the tree; F98 pin block sits AFTER the F52 portal block at the EOF anchor, each block byte-verbatim exactly once with its own closing brace; check( 2255+15=2270 in test3.mjs. game3.js: F98 #authprompt splash line and the F-GAME-93 F1 block (present on this stack) both carried verbatim, no union hand-resolution needed.
- Test evidence: build full+lite exit 0, git-guard rule 6 holds; unit hub-side node test3.mjs = 2311 passed / 0 failed (2296 + 15 F98 pins); built index sha256 671ebc1800b30882a150d9fb3be24fdf726cbac70159889057369c7cf3559821; NF_SHIP_EE:1630 inherited exactly once, not stamped. E2E: not run (producer scope; consumer gates apply — note the standing-door return-leg failures from Jenkins #128/#129 remain open producer/harness work, charged to the consumer builds, not to this feature).
- REBASE-NEEDED flag on F-GAME-98: CLEAR — rebased onto demo145-as-landed and merge-ready above.
```

## 8. Queue state
- **F-GAME-98 — REBASE-NEEDED flag CLEARED** (this rebase); MR re-recorded above, pending consumer.
- F-GAME-52 remains LANDED-not-shipped in the same local land commit b32bf55 (its delta is demo146's base content); MR still pending a carrying consumer build.
- Rulings preserved: the Lance stays unruled/dormant, token parameters (n)/(o) keep draft behavior, price is $6 via Gumroad only.

## Evidence files (this directory)
RESULT.md, runner.sh, hub-recon.sh / recon.out, hub-work.sh / work.out, hub-build.sh / build.out, hub-push.sh / push.out, hub-tails.sh / hub-build-unit-tails.txt. Hub-side: /tmp/p1640/ (delta sources, merged outputs, build-full.log, build-lite.log, unit.log).
