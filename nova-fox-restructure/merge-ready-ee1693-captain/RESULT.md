# Nova Fox MERGE-READY verification — The Captain (guardian redesign, F-GAME-90 slice 2, monster stream) — EE 1693

Read-only / fetch-only verification. No commits, no pushes, no edits to any tree, no stamping, no staging.
All execution hub-side on aletheia-core (100.88.154.1, wbic16) in worktree `~/nf-build-ee1690` (branch `ee1690-captain`), tree `demo159`.
Evidence class: read-back. Evidence files in this directory: `hub-verify.sh` (hub script), `run.sh` (scp+ssh runner, proxy route to wbic16@100.88.154.1), `verify.out` (full raw output, runner exit 0).
Hub snapshot: 2026-11-30T05:26:24-06:00 → 05:26:27-06:00, hub EE_NOW=1693 at both start and end (unix 1796037984 → 1796037987). No read/transport errors — scp + ssh succeeded first try.

## 1. Exo head — NOT moved ✅
- In `~/nf-build-ee1690`: `git fetch origin` exit 0.
- `origin/exo` before fetch = `7a64ec35f50cedcd3a82d8d19df133babc748cfa`
- `origin/exo` after fetch = `7a64ec35f50cedcd3a82d8d19df133babc748cfa`
- `git ls-remote origin exo` = `7a64ec35f50cedcd3a82d8d19df133babc748cfa  refs/heads/exo` (exit 0)
- Expected previous head (EE 1685 stamp head): `7a64ec35f50cedcd3a82d8d19df133babc748cfa` — **exact match. Exo did NOT move.**
- Head log (both HEAD and origin/exo): `7a64ec3 demo158: stamp NF_SHIP_EE:1685` on top of `143fcdf demo158: consumer EE1683 build…`.

## 2. Worktree status — exactly as expected ✅
- Worktree: `~/nf-build-ee1690`, branch `ee1690-captain`, HEAD = `7a64ec35f50cedcd3a82d8d19df133babc748cfa` (before and after fetch).
- `git status --porcelain` (1 line, 0 tracked changes):
  ```
  ?? builds/demo159/
  ```
  Exactly the expected sole entry.

## 3. demo159 hashes + NF_SHIP_EE tokens ✅
- `builds/demo159/index.html` sha256 = `12bc44fe20cec0647004eccd0905191619b2ef1c3be700dba4a751fd3aabf594` — **MATCH** vs expected `12bc44fe20cec0647004eccd0905191619b2ef1c3be700dba4a751fd3aabf594`. Observed size 6,600,729 B. (Note: the EE 1690 BUILD RESULT.md recorded 6,596,345 B alongside this same sha256; the sha256 — the binding check — matches exactly, the size figure in that record does not match the live file. Flagged plainly; no other discrepancy.)
- Other hashes (verify.out): lite.html `cb9071205b41b9a83db2439fd7f0176625da7eab3d7b36d57fe30c24430b0f9d`, game3.js `37612e46d085ff487fb766b2e00d75348cd3e5c384ee055a4a51f9d462aba4c8`, world.js `019ceaba9562a20b606d0afcb04dd7ab9a0fece2654b49d38d6fe5a277d993ad`, test3.mjs `7a0baca4791a23b1eda732623ee58813e717145dac4315459ea5186678740e93`, _built_module3.mjs `3094e22b1480bd7a6d3d5a34ac8a1d7097f4a5667a712ab2b126cced7ed7722a`, build3.py `821e5fba367b539a2a24ece69df2b7ca42651ac8e1510154f78f0451abf1c537`, page3.html `189074d6691ca16b527bd721debe0d903ad13cb5b54cc1a47e131564a3fb011b` — all agreeing with the EE 1690 BUILD record where it gives them.
- NF_SHIP_EE valued token `NF_SHIP_EE:1685` — **exactly 1× in each** of:
  - `index.html`: valued count 1 (`1 NF_SHIP_EE:1685`), `NF_SHIP_EE:1685` count 1
  - `lite.html`: valued count 1 (`1 NF_SHIP_EE:1685`), `NF_SHIP_EE:1685` count 1
  - `game3.js`: valued count 1 (`1 NF_SHIP_EE:1685`), `NF_SHIP_EE:1685` count 1
  - Value is 1685 in all three, as expected; the feature was never stamped by the producer (1685 is the inherited demo158 stamp).
  - Transparency note: bare string `NF_SHIP_EE` (without a value) occurs 4× in index.html and 4× in game3.js (code/comment references to the token name), 1× in lite.html. The valued ship token itself is exactly 1× per file.

## 4. Delta footprint vs builds/demo158 (same worktree) — exactly as expected ✅
Same-worktree `builds/demo158` exists in `~/nf-build-ee1690` (tracked at the exo head) and was used as the comparison base. `diff -rq` raw output (7 lines):
```
Only in builds/demo159/assets: 1685
Files builds/demo158/_built_module3.mjs and builds/demo159/_built_module3.mjs differ
Files builds/demo158/game3.js and builds/demo159/game3.js differ
Files builds/demo158/index.html and builds/demo159/index.html differ
Files builds/demo158/lite.html and builds/demo159/lite.html differ
Files builds/demo158/test3.mjs and builds/demo159/test3.mjs differ
Files builds/demo158/world.js and builds/demo159/world.js differ
```
Per-file cmp verdicts:
- **Changed source (expected):** `world.js` DIFFER (301,520 → 309,576 B), `game3.js` DIFFER (672,731 → 688,055 B), `test3.mjs` DIFFER (854,711 → 865,106 B)
- **Regenerated build outputs (expected):** `index.html` DIFFER, `_built_module3.mjs` DIFFER, `lite.html` DIFFER (same size 10,870 B, hash changed via embedded package hash)
- **Byte-identical (expected):** `build3.py` IDENTICAL (sha `821e5fba…`, 28,882 B both), `page3.html` IDENTICAL (sha `189074d6…`, 82,518 B both)
- The sole `Only in` entry is `builds/demo159/assets/1685/` — the git-ignored snapshot directory the tree's own `--lite` build regenerates (EE 1679/1690 pattern), not a source change. No other files differ; top-level file lists of demo158/demo159 are otherwise identical.

## 5. REBASE-NEEDED scan — 0 ✅
- In `~/nf-repo` top-level `*.md` (5 files scanned: BUILD-QUEUE.md, JOY-BANTER-DRAFT-EMISE.md, JOY-BANTER.md, MR-ENTRY.md, README.md): `grep -l` matched no file (exit 1), total occurrences **`rebase_needed_total=0`** — exactly the expected 0.
- Observation recorded plainly: `~/nf-repo` local HEAD at scan time was `b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38` (its own local branch state); this does not affect the scan (working-tree *.md files) nor the exo verdict, which was taken from the build worktree's fetched `origin/exo` + `ls-remote`.

## 6. Rebase-byte verdict — NO-OP, no test re-run required ✅
- Build base = worktree HEAD = `origin/exo` (after fetch) = `ls-remote` exo = `7a64ec35f50cedcd3a82d8d19df133babc748cfa` — all four identical.
- `merge-base HEAD origin/exo` = `7a64ec35…`; `rev-list HEAD..origin/exo` = 0; `rev-list origin/exo..HEAD` = 0.
- The feature was built directly on the exo head and the MR queue ahead of it is empty (per brief; REBASE-NEEDED count 0 corroborates no flagged queue item).
- **Explicit verdict: since origin/exo still == the build base 7a64ec35…, a rebase of the Captain feature onto the current stack is a no-op — it would move zero bytes of the feature. No test re-run is required on rebase grounds.** The STOP condition (exo moved) did not trigger; no rebase was performed (this tick was read-only/fetch-only in any case).

## Verdict summary
MERGE-READY verification **PASSES on all six checks**: exo unmoved at 7a64ec3, worktree clean except `?? builds/demo159/`, index.html sha256 exact match, NF_SHIP_EE:1685 exactly 1× valued token in index.html/lite.html/game3.js, delta footprint exactly world.js+game3.js+test3.mjs (source) + index.html+_built_module3.mjs+lite.html (regenerated) with build3.py/page3.html byte-identical, REBASE-NEEDED = 0, rebase = byte no-op.
