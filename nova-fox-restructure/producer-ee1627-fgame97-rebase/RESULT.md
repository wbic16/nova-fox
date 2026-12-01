# Producer EE 1627 — F-GAME-97 (threat presentation) REBASE — RESULT: REBASE DONE, MERGE-READY

## Verdict
**REBASE DONE + MR-ready.** The demo132 F-GAME-97 delta was three-way merged onto the stack head demo139 (F-GAME-96 rebase) in a fresh producer tree **demo140** (verified FREE). world.js merged clean; game3.js had exactly the one consumer-named conflict, resolved as the MR designed (stance lean `-=` lands AFTER F-GAME-95's flinch `rotation.z =` assignment so they ADD); test3.mjs had one EOF conflict at the shared closing brace, resolved stack-blocks-then-F97. Unit is exactly **2279 passed / 0 failed** (2253 demo139 + 26 F-GAME-97 pins). Committed and pushed as new producer branch `ee1627-fgame97-rebase` @ **c1edee1893efd3124722703d383854ad64b2b7ec** — NOT landed on exo, NOT stamped (NF_SHIP_EE stays 1621, exactly 1×), NOT staged, no Jenkins/e2e triggered, no awsbox contact. EE at start 1626, at push/end 1627.

## 1. Recon (recon.out) — PASS, no mismatch
- ls-remote exo == **4cb8b3ac5e66f7aa4844de0b4702bde4b171ed91** (demo135, NF_SHIP_EE:1621), `ee1622-fgame93-rebase` == **553786b36f81a1371db02cadbda2cbfeec25cd1b**, `ee1624-fgame94-rebase` == **8ce1551a3af594bf19ff69341654297fe6e9f446**, `ee1626-fgame96-rebase` == **531f79a47bb013a5ba2b96f78ddbd9d172c8e8a3**, `ee1616-threat-presentation` == **09064dc7f2956cd953472d1856a60c7773873c50** — all exactly as briefed. Base commit e63b21e324195fe35b9f1d90caf21d25129c533e verified present (type commit, contains builds/demo131); its `ship-ee1616` branch name returned empty on ls-remote, but the commit object itself — the only thing the merge uses — verified directly, so this is a branch-naming note, not a hash mismatch.
- ~/nf-repo untouched: still on ee1613-recoil-aggression @ b3de164, tracked-dirty 0. All work in fresh worktree **~/nf-producer-ee1627-f97** at origin/ee1626-fgame96-rebase.
- **demo140 verified FREE** across all hub worktrees, ~/nf-repo/builds, every remote branch, and origin/exo (demo141/142 also free; 140 used as briefed). demo138 remains taken by ee1624-mod-music-core and was not stacked on.

## 2. Merge (merge.out, inspect.out, inspect2.out, resolve.out)
Fresh worktree at 531f79a; demo140 = copy of builds/demo139 (1676 files). Three-way `git merge-file` per file (current = demo139 files, base = demo131 @ e63b21e, other = demo132 F-GAME-97 @ 09064dc).
- `world.js` — rc=0, **clean**. `diff current→resolved` = **81 changed lines**, exactly equal to `diff base→other` = **81** — the resolved world.js carries precisely the F97 delta. Stack preservation verified in the resolved file: spawnHp lines 2 (F-GAME-94, incl. the moss hp-3 logic inside spawnHp/monsterMaxHp, untouched), strikeFlinchTicks lines 5 (F-GAME-95), hitsTaken lines 12 (F-GAME-96); F97's facing pass, `monsterThreatStance`, and commit/pause state births/resets all present via the clean merge.
- `game3.js` — rc=1, **exactly 1 conflict hunk**, solely the consumer-named point in syncMonsterMeshes.
- `test3.mjs` — rc=1, **exactly 1 conflict hunk** at EOF: the stack side carries the F-GAME-93 + F-GAME-94 blocks (which sit after PRESENCE at EOF in demo139), the other side carries the F-GAME-97 block; merge-file factored the blocks' shared final closing `}` out as the common suffix — the same shared-tail subtlety as the F93/F94/F96 rebases. The 4 F-GAME-97 re-pin lines (stalker closes in fifteen ticks, ×4 lanes) merged cleanly outside the hunk.

### Exact conflict resolutions
**game3.js** (resolved demo140/game3.js) — F95 assignment FIRST, then the F97 stance block byte-verbatim:
- Line 5820: `mesh.rotation.z = sfPose.tilt; // F-GAME-95: …` (current side, verbatim)
- Lines 5821–5841: the F97 stance block verbatim from the other side, incl. its own comment stating the design ("The lean is applied with -= so a strike flinch's own rotation.z (F-GAME-95, assigned earlier in this sync) ADDS with it in the merged build"); `mesh.rotation.z -= stance97.leanRad` at line 5835 — AFTER the assignment, so flinch tilt + stance lean add, exactly the MR's designed composition.
- cuteMotion engaged gate preserved: the `if (m.kind !== "flicker") cuteMotion(m, mesh, now, dt);` line follows the stance block at line 5842, unchanged.
- Delta exactness: `diff current→resolved` = **23 changed lines**, exactly equal to `diff base→other` = **23**. `node --check` clean.

**test3.mjs** (resolved demo140/test3.mjs) — EOF order PRESENCE → F-GAME-93 → F-GAME-94 → F-GAME-97:
- Construction (resolve.out, python, marker-anchored): stack side (F93+F94 content) + the shared closing `}`, then F97 side + the shared closing `}` again — each block receives its own closing brace, as in the F96 rebase.
- Assertions all green: conflict markers 0; total `check(` resolved 2238 == current 2212 + 26 (other 2162 == base 2136 + 26, consistent); f97 checks resolved 26 == other 26; F-GAME-97 re-pins resolved 4 == other 4, current 0; headers PRESENCE / F-GAME-93 / F-GAME-94 / F-GAME-95 / F-GAME-96 each exactly 1× (the F-GAME-97 header string counts 2× — its comment header plus its own console.log line, exactly as in the other/demo132 file). The only lines removed vs current are the 4 pre-re-pin stalker lines ("…in twelve ticks"), replaced by F97's own re-pins — that replacement is part of the original F97 delta, the one edit the brief allows; no other assertion weakened, removed, or edited. `node --check` clean — the shared-brace subtlety did NOT bite.

## 3. Build + unit (verify.out)
- Build hub-side, `python3 build3.py` full mode in demo140: exit 0, narration healthy — **"38 beats embedded, 28 in manifest"** (10 banter takes hooked, 0 unrecognized; intro film NOT EMBEDDED as expected). index.html **6,523,991 bytes**, sha256 **d7f83c572b17ac2c1b6eebab8e12940f83d44757b8ee2f7bda310bd4b40360f4**, NF_SHIP_EE:1621 exactly 1× (inherited, not stamped). `monsterThreatStance` present in index.html and _built_module3.mjs (3× each).
- Unit hub-side, `node test3.mjs` in demo140: **2279 passed, 0 failed**, exit 0 — exactly the expected 2253 (demo139) + 26 (F-GAME-97). No arithmetic discrepancy to explain.
- `node --check` clean on world.js (as .mjs), game3.js, and test3.mjs, re-run on the applied tree files.

## 4. Commit + push (push.out, exocheck.out)
- Commit **c1edee1893efd3124722703d383854ad64b2b7ec** — ONLY builds/demo140/ (1676 files staged, 0 outside the tree), on branch **ee1627-fgame97-rebase**, pushed as a NEW branch, never forced. ls-remote read-back: `c1edee1893efd3124722703d383854ad64b2b7ec refs/heads/ee1627-fgame97-rebase` — matches local HEAD. Worktree clean after push. F96 branch unchanged at 531f79a.
- **External exo move during the tick (not ours):** at recon/merge time exo was 4cb8b3a as briefed; by push read-back exo was **8bf735ef046506235ae0de97332aca0297f01eb6** — a single unrelated commit directly on top of 4cb8b3a ("cadence: daily pass 2026-11-29 (EE 1625) — … PILLAR harness-flake ledger; GATE-RULES 4-5"; ancestor check: 4cb8b3a IS an ancestor; its builds still top out at demo135, no game tree touched). This producer pushed only the new ee1627 branch and never pushed to exo; the stack this rebase sits on is unchanged in every game file.

## 5. Delta footprint (vs demo139, intent-to-ship broadcast)
Differing files: **world.js, game3.js, test3.mjs** (hand-edited F-GAME-97 delta, rebased) + built **index.html, _built_module3.mjs**. Nothing else differs (page3.html identical to demo139).

## 6. Confirmations
- demo135, demo136, demo137, demo139, and demo132 sources were NOT edited (demo140 is a copy; F97 demo132 files were read only via `git show`; worktree status before commit showed only `?? builds/demo140/`).
- Nothing stamped (NF_SHIP_EE remains 1621, exactly 1 occurrence), nothing staged to awsbox, no awsbox contact, no Jenkins/e2e triggered, webroot untouched, no force-push, no PR merged. The only exo change in the window is the external cadence commit named in §4 — not made by this tick.
- Rulings preserved: Lance unruled/dormant, token (n)/(o) draft behavior, $6 via Gumroad only.

## 7. Merge request (for the consumer / DEV-LOOP-LOG)
- **MR (re-recorded, supersedes the EE 1616 MR's tree/branch):** F-GAME-97 threat presentation — facing, stance, approach dynamics — tree **demo140**, branch **ee1627-fgame97-rebase @ c1edee1**, delta base demo139 @ 531f79a (stack head = exo demo135 @ 4cb8b3a + F-GAME-93 demo136 rebase + F-GAME-94 demo137 rebase + F-GAME-96 demo139 rebase, in queue order). Delta footprint: builds/demo140/{world.js, game3.js, test3.mjs, index.html, _built_module3.mjs} vs demo139. Test evidence: unit **2279/0** hub-side (producer-run; consumer gates — unit + Jenkins e2e under the Consumer Gate Standard — still owed at the merge window). **REBASE-NEEDED flag on F-GAME-97 is CLEARED** — it was the last flagged feature; no REBASE-NEEDED flags remain open from the EE 1618 window.

## Evidence files (this directory)
RESULT.md, recon.out, merge.out, inspect.out, inspect2.out, resolve.out, verify.out, push.out, exocheck.out, hub-recon.sh, hub-merge.sh, hub-inspect.sh, hub-inspect2.sh, hub-resolve.sh, hub-verify.sh, hub-push.sh, hub-exocheck.sh, runner.sh. Hub-side: ~/nf-producer-ee1627-f97 (worktree, clean), /tmp/ee1627/ (base/other/current + merged + resolved files), /tmp/ee1627-build.log, /tmp/ee1627-unit.log.
