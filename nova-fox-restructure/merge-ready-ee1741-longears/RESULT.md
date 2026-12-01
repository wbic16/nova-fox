# Nova Fox MERGE-READY verification — The Long-Ears (Pillar redesign, F-GAME-90 slice 4, monster stream) — EE 1741

Read-only / fetch-only verification. No commit, no push, no rebase, no edits to any tree, no stamping, no staging, no Jenkins trigger, no edit to DEV-LOOP-LOG.md. Only hub mutation: `git fetch origin` in the build worktree.
All execution hub-side on aletheia-core (100.88.154.1, wbic16) in worktree `~/nf-build-ee1736` (branch `ee1736-longears`), tree `demo169`.
Evidence class: read-back. Evidence files in this directory: `hub-verify.sh`, `runner.sh`, `verify.out` (runner exit 0), `hub-assets.sh`, `assets.out` (exit 0).
Hub snapshot: 2026-11-30T11:00:45-06:00 → 11:00:47-06:00, EE_NOW=1741 at both start and end (unix 1796058045 → 1796058047); assets check 11:01:07-06:00, also EE 1741. No read/transport errors.

Prior evidence relied on (read locally, not re-run):
- BUILD EE 1736 (`~/workspace/nova-fox-restructure/build-ee1736-longears/RESULT.md`): base exo head `5c3baaac84bbd869dff27b20bd44b2e0b9c69062`, delta vs demo168 = world.js, game3.js, test3.mjs (source) + regenerated built outputs index.html, _built_module3.mjs, lite.html; build3.py and page3.html byte-identical.
- TEST EE 1739–1740 (`~/workspace/nova-fox-restructure/test-ee1739-longears/RESULT.md`): unit 2486 passed / 0 failed (independent re-run, exit 0, 25 `longears:` pins), Jenkins nova-fox-e2e #148 SUCCESS, E2E-SUMMARY 265 passed / 0 failed, failure set empty vs baseline #147 (265/0, empty) — no new failure names. TEST also recorded that the build record's stated index.html size 6,637,097 B was a size-figure error; hub-measured size is 6,641,634 B with sha256 matching — verified by sha256 below, not size.

## 1. Exo head — NOT moved ✅
Three head values, all identical (verify.out):
- HEAD (in `~/nf-build-ee1736`, before and after fetch): `5c3baaac84bbd869dff27b20bd44b2e0b9c69062`
- `origin/exo` (before and after `git fetch origin`, fetch exit 0): `5c3baaac84bbd869dff27b20bd44b2e0b9c69062`
- `git ls-remote origin exo`: `5c3baaac84bbd869dff27b20bd44b2e0b9c69062	refs/heads/exo` (exit 0)
- Expected build base (EE 1734 stamp head): `5c3baaac84bbd869dff27b20bd44b2e0b9c69062` — exact match.
- **EXO_MOVED = NO** (script verdict `EXO_MOVED=NO`).
- Head log: `5c3baaa demo168: stamp NF_SHIP_EE:1734` on top of `79595d3 demo168: landscape + the grid — playable at any reasonable resolution (F-GAME-119)`.

## 2. Worktree status — exactly as expected ✅
- Worktree: `~/nf-build-ee1736`, branch `ee1736-longears`.
- `git status --porcelain` (1 line): `?? builds/demo169/` — only entry.
- Tracked changes: **0** (`porcelain_tracked=0`, `porcelain_count=1`). Feature remains UNCOMMITTED, as producer practice requires.
- `merge-base HEAD origin/exo` = `5c3baaac84bbd869dff27b20bd44b2e0b9c69062`
- `rev-list --count HEAD..origin/exo` = **0**; `rev-list --count origin/exo..HEAD` = **0**.

## 3. demo169 hashes ✅
- `builds/demo169/index.html` sha256 = `881b97575fbb174396cffc3077fc619b5dfbede3ef8439b5e285974988fec870` — **MATCH** (`SHA_MATCH=YES`) vs expected. Hub-measured size **6,641,634 B** (confirms the TEST finding: the build record's 6,637,097 B figure was erroneous; content verified by sha256).
- `builds/demo169/_built_module3.mjs` sha256 = `7b06115bdc4d0112e3377c98a0811f638380ab5690e8ef50dd872a90702b3f1c`
- `builds/demo169/lite.html` sha256 = `a9ff004a53dbbf72f09024b4f598cdd65eebcb0638605e1347c9d5a538e555a1`
- `builds/demo169/world.js` sha256 = `eb573584c5a81c676b253ab47787c1ae67a8b9d7f0f3599a2f8fd2e6f673a9a9`
- `builds/demo169/game3.js` sha256 = `754a00e503c262568d432911c3a5102c7e768c5c3ec4becf68cff507b64c584e`
- `builds/demo169/test3.mjs` sha256 = `b7a404c836cbbe94c488aa7da6c24433c8936ba0f5122404aae88d007e19ebab`
- Also recorded: build3.py `821e5fba367b539a2a24ece69df2b7ca42651ac8e1510154f78f0451abf1c537`, page3.html `ac44b1a4a1df6cd09ddcadfbbd9caa3271293e989c369f1ea7f7cb453a8f4bf2`.
- All hashes agree with BUILD EE 1736 and TEST EE 1739–1740 records.

## 4. NF_SHIP_EE token ✅
Valued token `NF_SHIP_EE:1734` — **exactly 1× in each** of index.html, lite.html, game3.js (`count_valued=1`, values listing `1 NF_SHIP_EE:1734` per file). **No other NF_SHIP_EE value** appears in any of the three files. Producer never stamped (1734 is the inherited demo168 stamp).

## 5. Delta footprint vs demo168 ✅
Primary comparison base: same-worktree `builds/demo168` in `~/nf-build-ee1736` (tracked at the exo head; present, so used). `diff -rq` raw output (7 lines):
```
Only in builds/demo169/assets: 1734
Files builds/demo168/_built_module3.mjs and builds/demo169/_built_module3.mjs differ
Files builds/demo168/game3.js and builds/demo169/game3.js differ
Files builds/demo168/index.html and builds/demo169/index.html differ
Files builds/demo168/lite.html and builds/demo169/lite.html differ
Files builds/demo168/test3.mjs and builds/demo169/test3.mjs differ
Files builds/demo168/world.js and builds/demo169/world.js differ
```
Per-file cmp verdicts:
- **Changed source (expected):** `world.js` DIFFER (319,422 → 328,114 B; sha168 `a92e1c6e…` → sha169 `eb573584…`), `game3.js` DIFFER (702,375 → 710,915 B; `7ec4040d…` → `754a00e5…`), `test3.mjs` DIFFER (885,896 → 896,466 B; `8079aa8e…` → `b7a404c8…`)
- **Regenerated built outputs (expected):** `index.html` DIFFER (6,624,577 → 6,641,634 B), `_built_module3.mjs` DIFFER (6,542,180 → 6,559,237 B), `lite.html` DIFFER (same size 10,870 B, hash changed via embedded package hash)
- **Byte-identical (expected):** `build3.py` IDENTICAL (cmp exit 0, sha `821e5fba…`, 28,882 B both), `page3.html` IDENTICAL (cmp exit 0, sha `ac44b1a4…`, 82,417 B both)
- Assets: vs same-worktree demo168, sole `Only in` entry is `builds/demo169/assets/1734/` (tracked demo168 has no assets/1734 snapshot dir). Supplemental comparison (assets.out) of `~/nf-ship-ee1734/builds/demo168/assets/1734` vs demo169's `assets/1734`: **exactly 3 files differ — manifest.json, nova-fox.phext, nova-fox.phext.gz** (`diff_count=3`) — the regenerated snapshot files.
- **Delta footprint confirmed: exactly world.js, game3.js, test3.mjs (source) + index.html, _built_module3.mjs, lite.html (regenerated built outputs) + 3 regenerated assets/1734 snapshot files; build3.py and page3.html byte-identical.**

## 6. REBASE-NEEDED scan — 0 ✅
- Task-specified scope: grep for `REBASE-NEEDED` across top-level `*.md` in `~/nf-repo` (5 files scanned: BUILD-QUEUE.md, JOY-BANTER-DRAFT-EMISE.md, JOY-BANTER.md, MR-ENTRY.md, README.md; nf-repo HEAD `b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38`): **count = 0**, `grep -l` matched no file (exit 1).
- Extra clones also scanned, all 0: `~/nf-ship-ee1734`, `~/nf-consumer-ee1715`, `~/nf-build-ee1736`. Total across all four: **0**.

## 7. Rebase verdict — byte NO-OP, no test re-run required ✅
- Build base = worktree HEAD = `origin/exo` (after fetch) = `ls-remote` exo = `5c3baaac84bbd869dff27b20bd44b2e0b9c69062` — all identical; merge-base = same; rev-list counts 0 / 0.
- MR queue ahead is EMPTY (per task brief; REBASE-NEEDED = 0 corroborates no open flags), so the stack = current exo head alone.
- **Explicit verdict: exo has NOT moved since the build base, so a rebase of the Long-Ears feature onto the stack (head alone) is a byte no-op — it would move zero bytes of the feature. No test re-run is required per the loop rule (re-run only if the rebase moves any byte).** Script verdict `VERDICT=REBASE_NOOP`. The moved-exo STOP condition did not trigger; no rebase was performed (this tick was read-only/fetch-only in any case).

## Verdict summary
MERGE-READY verification **PASSES on all checks**: EXO_MOVED=NO (HEAD == origin/exo == ls-remote == 5c3baaa…), status only `?? builds/demo169/` with 0 tracked changes, merge-base 5c3baaa… with rev-list 0/0, index.html sha256 exact match (6,641,634 B hub-measured), NF_SHIP_EE:1734 exactly 1× valued token in index.html/lite.html/game3.js with no other value, delta footprint exactly world.js+game3.js+test3.mjs (source) + index.html+_built_module3.mjs+lite.html (regenerated) + 3 assets/1734 snapshot files with build3.py/page3.html byte-identical, REBASE-NEEDED = 0 in ~/nf-repo (and 0 across all four clones), rebase onto stack = byte no-op.

---

## MERGE REQUEST (complete block for the coordinator to paste into DEV-LOOP-LOG.md — not recorded by this verifier)

```
MERGE REQUEST — The Long-Ears (Pillar redesign, F-GAME-90 slice 4, monster stream)
- Item: The Long-Ears — Pillar redesign, F-GAME-90 slice 4, monster stream
- Tree: demo169
- Worktree / branch: ~/nf-build-ee1736 (hub, aletheia-core) / ee1736-longears (uncommitted: ?? builds/demo169/ only, 0 tracked changes)
- Delta base: exo head 5c3baaac84bbd869dff27b20bd44b2e0b9c69062 (EE 1734 stamp head); stack = current exo head alone (MR queue ahead empty, verified EE 1741: HEAD == origin/exo == ls-remote exo == 5c3baaa…; merge-base 5c3baaa…, rev-list 0/0; rebase onto stack = byte no-op, zero bytes move, no test re-run required)
- Delta footprint (intent-to-ship broadcast): source changed — world.js, game3.js, test3.mjs; regenerated built outputs — index.html, _built_module3.mjs, lite.html; regenerated snapshot files — assets/1734/manifest.json, assets/1734/nova-fox.phext, assets/1734/nova-fox.phext.gz; build3.py and page3.html byte-identical to demo168 (cmp-verified)
- demo169/index.html sha256: 881b97575fbb174396cffc3077fc619b5dfbede3ef8439b5e285974988fec870 (6,641,634 B hub-measured; build record's 6,637,097 B size figure was a record error, sha256 matches); NF_SHIP_EE:1734 exactly 1× in index.html, lite.html, game3.js (producer never stamped)
- Test evidence: unit 2486 passed / 0 failed (hub-side independent re-run, exit 0, 25 longears: pins; TEST EE 1739–1740, test-ee1739-longears/RESULT.md); Jenkins nova-fox-e2e #148 SUCCESS — E2E-SUMMARY 265 passed / 0 failed, failure set empty, no new failure names vs baseline #147 (265/0, empty)
- REBASE-NEEDED total (~/nf-repo top-level *.md): 0 (also 0 in ~/nf-ship-ee1734, ~/nf-consumer-ee1715, ~/nf-build-ee1736)
- Deviations carried from BUILD (build-ee1736-longears/RESULT.md): (1) binary motion composes on non-hunt gaits only, hunt spool stands; (2) lite.html regenerated as a build output; (3) one pre-existing intro-card pin updated for the rename THE PILLAR → THE LONG-EARS; (4) no pin gap.
- MERGE-READY verification: merge-ready-ee1741-longears/RESULT.md (EE 1741, read-back)
- Producer waits for the consumer merge window; producer does not stage, stamp, or push.
```
