# Producer EE 1625 — F-GAME-96 (monster recoil + per-hit aggression) REBASE — RESULT: REBASE DONE, MERGE-READY

## Verdict
**REBASE DONE + MR-ready.** The demo130 F-GAME-96 delta was three-way merged onto the stack head demo137 (F-GAME-94 rebase) in a fresh producer tree **demo139** (deviation: demo138 was TAKEN — see §1). world.js had exactly the one consumer-named conflict (the monster field line); test3.mjs had two conflict hunks at the shared F-GAME-95/F-GAME-96 anchor (not EOF — see §2), resolved by the producer as specified below. Unit is exactly **2253 passed / 0 failed** (2236 demo137 + 17 F-GAME-96 pins). Committed and pushed as new producer branch `ee1626-fgame96-rebase` (renamed from ee1625-… at push time because EE had advanced to 1626, per brief) — NOT landed on exo, NOT stamped (NF_SHIP_EE stays 1621, exactly 1×), NOT staged, no Jenkins/e2e triggered, no awsbox contact.

## 1. Recon (recon.out) — PASS, one tree-number deviation
- ls-remote exo == **4cb8b3ac5e66f7aa4844de0b4702bde4b171ed91** (demo135, NF_SHIP_EE:1621), `ee1622-fgame93-rebase` == **553786b36f81a1371db02cadbda2cbfeec25cd1b**, `ee1624-fgame94-rebase` == **8ce1551a3af594bf19ff69341654297fe6e9f446**, `ee1613-recoil-aggression` == **b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38** — all four exactly as briefed, no mismatch. exo re-verified unchanged at push.
- ~/nf-repo untouched: still on ee1613-recoil-aggression @ b3de164, tracked-dirty 0. All work in fresh worktree **~/nf-producer-ee1625-f96** at origin/ee1624-fgame94-rebase.
- **DEVIATION — demo138 is NOT free:** it exists in worktree ~/nf-mod-music-ee1624 and as `builds/demo138` on remote branch `ee1624-mod-music-core`. Per the brief's fallback, the next free number **demo139** was used (verified FREE across all hub worktrees, ~/nf-repo/builds, every remote branch, and origin/exo). Branch name at push: `ee1626-fgame96-rebase` (EE advanced 1625→1626 during the tick; rename recorded in push.out).

## 2. Merge (merge.out, inspect.out, resolve.out, verify.out)
Fresh worktree at 8ce1551; demo139 = copy of builds/demo137 (1676 files). Three-way `git merge-file` per file (current = demo137 files, base = demo126 @ e0d4a6702e30dc715cc02b3fa868ee9129982868, other = demo130 F-GAME-96 @ b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38). game3.js verified byte-identical base vs other (sha256 00252e1c…) — F96 never touched it, nothing to merge.
- `world.js` — rc=1, **exactly 1 conflict hunk** (merged-file line 2820), solely the consumer-named monster field line.
- `test3.mjs` — rc=2, **2 conflict hunks** (merged-file lines 9069 and 9096). **Brief deviation in shape, not substance:** the F96 test block does not sit at EOF in demo130 — it sits mid-file (demo130 line 8816) at the same anchor as F-GAME-95's blocks (immediately after the "Recoil + the brace glance" block), because F95 and F96 both anchored there off the demo126 base. The stack's EOF order PRESENCE → F-GAME-93 → F-GAME-94 was therefore not in play and is preserved untouched (asserted: each header exactly 1×, EOF order unchanged in the resolved file). The two hunks are the F95/F96 interleaving at that anchor: both blocks share the identical 4 setup lines (`const s = new Subspace(); … const m = s.spawnMonster("nova", 12, 12, "surface");`), which merge-file factored out as common context between the hunks, and both end with the identical closing `}` + following common content, factored as the common suffix — the same shared-tail subtlety as the F93/F94 rebases.

### Exact conflict resolutions
**world.js** (resolved demo139/world.js) — one combined field line preserving BOTH stack and feature fields:
`guardTicks: 0, recoilTicks: 0, hurtSeq: 0, strikeFlinchTicks: 0, hitsTaken: 0, // F-GAME-95: strikeFlinchTicks is the strike-applied reaction timer (visual only; see STRIKE_FLINCH_TICKS); F-GAME-96: hitsTaken counts landed strikes taken in the current fight (the aggression count)`
- Stack preservation: F-GAME-94's spawn change merged cleanly outside the hunk — `hp: spawnHp, maxHp: spawnHp` stands in demo139/world.js (spawnHp count resolved == current == 2, including the moss hp-3 fix inside spawnHp/monsterMaxHp, untouched). strikeFlinchTicks occurrences: current 5, resolved 7 = 5 stack + 1 F96 comment mention + 1 extra in the combined line's comment (comment-only, no code change).
- Delta exactness: `diff current→resolved` = **86 changed lines**, exactly equal to `diff base→other` = **86 lines** — the resolved world.js carries precisely the F96 delta and nothing else. hitsTaken lines: resolved 12 == other 12, current 0. `node --check` clean (checked as .mjs).

**test3.mjs** (resolved demo139/test3.mjs) — anchor order F-GAME-95 first (landed in demo135), then F-GAME-96:
- Line 9069: `// F-GAME-95 (EE 1610): the strike-applied animation …` — both F95 blocks (reaction + physics isolation) byte-verbatim from the stack side.
- Line 9140: `// F-GAME-96 (EE 1613): strike recoil + per-hit aggression …` — the F96 block byte-verbatim from the demo130 side, placed immediately after F95.
- Construction (resolve.out, python, line-anchored markers): F95 side = conflict-1 current part + shared setup lines + conflict-2 current part + closing `}`; F96 side = conflict-1 other part + shared setup lines (duplicated, so each block keeps its own Subspace/spawn setup) + conflict-2 other part + closing `}`. Without the duplication the two bodies would share one scope and collide on `const fox`/`const s` declarations.
- Assertions all green: conflict markers 0; F-GAME-95 checks resolved 11 == current 11; f96 checks resolved 17 == other 17; total `check(` resolved 2212 == current 2195 + 17 (other 2097 == base 2080 + 17, consistent); headers F95/F96/F93/F94/PRESENCE each exactly 1×. No assertion weakened, removed, or edited. `node --check` clean — the shared-brace subtlety did NOT bite (each block received its own closing brace by construction, and the check confirms it).

## 3. Build + unit (verify.out)
- Build hub-side, `python3 build3.py` full mode in demo139: exit 0, narration healthy — **"38 beats embedded, 28 in manifest"** (10 banter takes hooked, 0 unrecognized; intro film NOT EMBEDDED as expected). index.html **6,516,992 bytes**, sha256 **9f5e29c46384803957823cdffc25203076b8b713d692a595a72e2a2868aab144**, NF_SHIP_EE:1621 exactly 1× (inherited, not stamped). `_monsterStrikeRecoil` present in index.html and _built_module3.mjs (2× each).
- Unit hub-side, `node test3.mjs` in demo139: **2253 passed, 0 failed**, exit 0 — exactly the expected 2236 (demo137) + 17 (F-GAME-96). No arithmetic discrepancy to explain.
- `node --check` clean on world.js (as .mjs), game3.js, and test3.mjs, re-run on the applied tree files.

## 4. Commit + push (push.out)
- Commit **531f79a47bb013a5ba2b96f78ddbd9d172c8e8a3** — ONLY builds/demo139/ (1676 files staged, 0 outside the tree), on branch **ee1626-fgame96-rebase**, pushed as a NEW branch, never forced. ls-remote read-back: `531f79a47bb013a5ba2b96f78ddbd9d172c8e8a3 refs/heads/ee1626-fgame96-rebase` — matches local HEAD. exo unchanged at 4cb8b3a; F94 branch unchanged at 8ce1551. Worktree clean after push.

## 5. Delta footprint (vs demo137, intent-to-ship broadcast)
Differing files: **world.js, test3.mjs** (hand-edited F-GAME-96 delta, rebased) + built **index.html, _built_module3.mjs**. Nothing else differs (game3.js/page3.html identical to demo137).

## 6. Confirmations
- demo135, demo136, demo137, and demo130 sources were NOT edited (demo139 is a copy; F96 demo130 files were read only via `git show`; worktree status before commit showed only `?? builds/demo139/`).
- exo untouched (ls-remote identical before and after: 4cb8b3ac5e66f7aa4844de0b4702bde4b171ed91). Nothing stamped (NF_SHIP_EE remains 1621, exactly 1 occurrence), nothing staged to awsbox, no awsbox contact, no Jenkins/e2e triggered, webroot untouched, no force-push, no PR merged.
- Rulings preserved: Lance unruled/dormant, token (n)/(o) draft behavior, $6 via Gumroad only.

## 7. Merge request (for the consumer / DEV-LOOP-LOG)
- **MR (re-recorded, supersedes the EE 1613 MR's tree/branch):** F-GAME-96 monster recoil + per-hit aggression — tree **demo139**, branch **ee1626-fgame96-rebase @ 531f79a**, delta base demo137 @ 8ce1551 (stack head = exo demo135 @ 4cb8b3a + F-GAME-93 demo136 rebase + F-GAME-94 demo137 rebase, in queue order). Delta footprint: builds/demo139/{world.js, test3.mjs, index.html, _built_module3.mjs} vs demo137. Test evidence: unit **2253/0** hub-side (producer-run; consumer gates — unit + Jenkins e2e under the Consumer Gate Standard — still owed at the merge window). **REBASE-NEEDED flag on F-GAME-96 is CLEARED.**

## Evidence files (this directory)
RESULT.md, recon.out, merge.out, inspect.out, resolve.out, verify.out, push.out, hub-recon.sh, hub-merge.sh, hub-inspect.sh, hub-resolve.sh, hub-verify.sh, hub-push.sh, runner.sh. Hub-side: ~/nf-producer-ee1625-f96 (worktree, clean), /tmp/ee1625/ (base/other/current + merged + resolved files), /tmp/ee1625-build.log, /tmp/ee1625-unit.log.
