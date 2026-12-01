# Producer EE 1622 — F-GAME-93 (F1 aggro diagnostic) REBASE — RESULT: REBASE DONE, MERGE-READY

## Verdict
**REBASE DONE + MR-ready.** The demo129 F-GAME-93 delta was three-way merged onto demo135 in a fresh producer tree **demo136**. game3.js and page3.html merged clean; test3.mjs had exactly the one known conflict hunk (PRESENCE block vs F-GAME-93 block at the same EOF anchor), resolved by the producer with BOTH blocks preserved verbatim, PRESENCE first, F-GAME-93 immediately after. Unit is exactly **2218 passed / 0 failed** (2205 demo135 + 13 F-GAME-93). Committed and pushed as new producer branch `ee1622-fgame93-rebase` — NOT landed on exo, NOT stamped (NF_SHIP_EE stays 1621, exactly 1×), NOT staged, no Jenkins/e2e triggered, no awsbox contact.

## 1. Recon (recon.out) — PASS, no deviations
- ls-remote exo == **4cb8b3ac5e66f7aa4844de0b4702bde4b171ed91** — exactly the expected head (demo135, stamp commit). Head had NOT moved at recon, merge, or push time (re-verified at push: ls-remote exo still 4cb8b3a).
- ls-remote `ee1610-f1-diagnostic` == **af5036848044f4e1de2eb90784b7689cd59397eb** — exactly as briefed.
- demo135 in origin/exo tree: NF_SHIP_EE:1621 exactly **1×**; index.html sha256 4bbd621c6f0ed99d4e9b899da25730b31be1358730229513711fe4e2a9db8fa3, 6,500,288 bytes.
- ~/nf-repo untouched: still on producer branch ee1613-recoil-aggression @ b3de164, tracked-dirty 0. All work in fresh worktree **~/nf-producer-ee1622-f93** at origin/exo.
- **demo136 verified FREE everywhere** (all hub worktrees, ~/nf-repo/builds, every remote branch, origin/exo tree) and used — no tree-number deviation. Branch name `ee1622-fgame93-rebase` was also free.

## 2. Merge (merge.out, resolve.out, inspect.out, resolve2.out)
Fresh worktree at 4cb8b3a, branch ee1622-fgame93-rebase; demo136 = copy of builds/demo135 (1676 files). Three-way `git merge-file` per file (current = demo135 files, base = demo126 @ e0d4a6702e30dc715cc02b3fa868ee9129982868, other = demo129 @ af5036848044f4e1de2eb90784b7689cd59397eb):
- `game3.js` — rc=0, **clean**, 0 conflict markers. `node --check` clean.
- `page3.html` — rc=0, **clean**, 0 conflict markers.
- `test3.mjs` — rc=1, **exactly 1 conflict hunk** (merged-file lines 13208–13339), solely the known anchor: current side = the EE 1609 PRESENCE FIX test block, other side = the F-GAME-93 test block, both inserted immediately after the ExoSand melt-cue (XS-2) block at end of file. No other conflict anywhere.

### Exact conflict resolution
Anchor context (verbatim, resolved test3.mjs): the XS-2 melt-cue block closes at line 13205 (`}`), two blank lines follow, then:
- Line 13208: `// ---------- ExoSand PRESENCE FIX (EE 1609, F-GAME-77/78): sand looks like sand, warmth reads as heat, no spend without flow, the teaching names the key ----------` — PRESENCE block stays where the stack has it.
- Line 13270: `// === F-GAME-93 (EE 1610): the F1 aggro diagnostic =====================` — F-GAME-93 block placed immediately after the PRESENCE block.

Why this order and one subtlety: both blocks sit at EOF and each ends, in its own file, with the identical closing `}` + summary tail (`console.log(\`${pass} passed, ${fail} failed\`); process.exit(...)`). `git merge-file` therefore factored that shared tail out as the common suffix, so neither conflict side contains its own closing brace. The resolution is: PRESENCE side verbatim + its closing `}` + F-GAME-93 side verbatim + the shared suffix (which closes the F-GAME-93 block). Both block bodies are byte-verbatim subsequences of the resolved file (asserted in resolve2); marker counts: PRESENCE header 1×, F-GAME-93 header 1×, `EE1609 pin` 8× (= current file), `F-GAME-93` 17× (= other file). No assertion weakened, removed, or edited in either block.

First resolution attempt (resolve.out) concatenated the two sides without the duplicated closing brace and failed `node --check` with "Unexpected end of input" — caught by the check gate before build/unit counted, diagnosed via inspect.out (file tails above), and redone from a fresh merge-file in resolve2.out with the brace restored. The failed attempt never left the producer worktree and was overwritten before commit.

- `node --check` clean on game3.js and test3.mjs (resolve2).

## 3. Build + unit (resolve2.out)
- Build hub-side, `python3 build3.py` full mode in demo136: exit 0, narration healthy — **"38 beats embedded, 28 in manifest"** (10 banter takes hooked, 0 unrecognized; intro film NOT EMBEDDED as expected). index.html **6,504,621 bytes**, sha256 **d918031d8b869d6e16c7191544daf1e291e5124d7655c734fcaebb9f6778021a**, NF_SHIP_EE:1621 exactly 1× (inherited, not stamped).
- Unit hub-side, `node test3.mjs` in demo136: **2218 passed, 0 failed**, exit 0 — exactly the expected 2205 (demo135) + 13 (F-GAME-93). No pin-by-pin discrepancy to explain.

## 4. Commit + push (push.out)
- Commit **553786b36f81a1371db02cadbda2cbfeec25cd1b** — ONLY builds/demo136/ (1676 files, 0 files outside the tree), on branch **ee1622-fgame93-rebase**, pushed as a NEW branch, never forced. ls-remote read-back: `553786b36f81a1371db02cadbda2cbfeec25cd1b refs/heads/ee1622-fgame93-rebase` — matches local HEAD. exo unchanged at 4cb8b3a. Worktree clean after push.

## 5. Delta footprint (vs demo135, intent-to-ship broadcast)
Differing files: **game3.js, page3.html, test3.mjs** (hand-edited F-GAME-93 delta, rebased) + built **index.html, _built_module3.mjs**. Nothing else differs.

## 6. Confirmations
- demo135 and demo129 were NOT edited (demo136 is a copy; producer worktree status before commit showed only `?? builds/demo136/`).
- exo untouched (ls-remote identical before and after: 4cb8b3ac5e66f7aa4844de0b4702bde4b171ed91). Nothing stamped (NF_SHIP_EE remains 1621, exactly 1 valued occurrence), nothing staged to awsbox, no awsbox contact, no Jenkins/e2e triggered, webroot untouched, no force-push, no PR merged.
- Rulings preserved: Lance unruled/dormant, token (n)/(o) draft behavior, $6 via Gumroad only.

## 7. Merge request (for the consumer / DEV-LOOP-LOG)
- **MR (re-recorded, supersedes the EE1610 MR's tree/branch):** F-GAME-93 F1 aggro diagnostic — tree **demo136**, branch **ee1622-fgame93-rebase @ 553786b36f81a1371db02cadbda2cbfeec25cd1b**, delta base demo135 @ 4cb8b3a (stack head). Delta footprint: builds/demo136/{game3.js, page3.html, test3.mjs, index.html, _built_module3.mjs} vs demo135. Test evidence: unit **2218/0** hub-side (producer-run; consumer gates still owed: unit + Jenkins e2e at the merge window). REBASE-NEEDED flag on F-GAME-93 is answered by this rebase.

## Evidence files (this directory)
RESULT.md, recon.out, merge.out, resolve.out (failed first resolution — retained), inspect.out, resolve2.out, push.out, hub-recon.sh, hub-merge.sh, hub-resolve.sh, hub-inspect.sh, hub-resolve2.sh, hub-push.sh, runner.sh. Hub-side: ~/nf-producer-ee1622-f93 (worktree, clean), /tmp/ee1622/ (base/other/current + merged test3), /tmp/ee1622-build.log, /tmp/ee1622-unit.log.
