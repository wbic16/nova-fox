# Nova Fox MERGE-READY verification — F-GAME-120 "a standing rift crosses from its own cell's ground" (engine stream) — EE 1725

Read-only / fetch-only verification. No commits, no pushes, no merges, no edits to any tree, no stamping, no staging, no Jenkins trigger, no e2e run, no edit to DEV-LOOP-LOG.md. Only allowed hub mutation performed: `git fetch origin` in the build worktree.
All execution hub-side on aletheia-core (100.88.154.1, wbic16) in worktree `~/nf-build-ee1721` (branch `ee1721-fgame120`), tree `demo165`.
Evidence class: read-back. Evidence files in this directory: `hub-verify.sh` (hub script), `run.sh` (scp + fleet-ssh.sh runner), `verify.out` (full raw output, runner exit 0), plus supplemental `hub-assets.sh` / `assets.out` (assets/1717 comparison vs the ship-worktree demo164, exit 0).
Hub snapshot: 2026-11-30T09:12:04-06:00 → 09:12:06-06:00, hub EE_NOW=1725 at both start and end (unix 1796051524 → 1796051526). Supplemental assets check at 09:12:28-06:00, also EE 1725. No read/transport errors — scp + fleet-ssh succeeded first try.

Prior evidence relied on (read locally, not re-run):
- TEST EE 1723-1724 (`~/workspace/nova-fox-restructure/test-ee1723-fgame120/RESULT.md`): unit 2457 passed / 0 failed (exit 0, 16 `F-GAME-120:` pins), Jenkins nova-fox-e2e #145 SUCCESS, E2E-SUMMARY 265 passed / 0 failed, failure set empty, no new failure names vs baseline #144 (265/0, empty).
- BUILD EE 1721 (`~/workspace/nova-fox-restructure/build-ee1721-fgame120/RESULT.md`): base exo head `a3457289e092ec2af9f1935e0d7ea0e0c58fe026`, delta vs demo164 = game3.js, world.js, test3.mjs (source) + regenerated built outputs index.html, _built_module3.mjs, lite.html + 3 regenerated assets/1717 snapshot files; build3.py and page3.html byte-identical. Deviations carried: (1) surfaceStandY deliberately NOT changed; (2) no re-pins needed.

## 1. Exo head — NOT moved ✅
- In `~/nf-build-ee1721`: `git fetch origin` exit 0.
- branch = `ee1721-fgame120`
- HEAD before fetch = `a3457289e092ec2af9f1935e0d7ea0e0c58fe026`
- HEAD after fetch = `a3457289e092ec2af9f1935e0d7ea0e0c58fe026`
- `origin/exo` before fetch = `a3457289e092ec2af9f1935e0d7ea0e0c58fe026`
- `origin/exo` after fetch = `a3457289e092ec2af9f1935e0d7ea0e0c58fe026`
- `git ls-remote origin exo` = `a3457289e092ec2af9f1935e0d7ea0e0c58fe026	refs/heads/exo` (exit 0)
- Expected build base (EE 1717 stamp head): `a3457289e092ec2af9f1935e0d7ea0e0c58fe026` — **exact match. Exo did NOT move.** Script verdict line: `EXO_MOVED=NO`.
- Head log (HEAD and origin/exo identical): `a345728 demo164: stamp NF_SHIP_EE:1717` on top of `b3e3757 demo164: honeybear — glimmer redesign (F-GAME-90 slice 3)`.

## 2. Worktree status — exactly as expected ✅
- Worktree: `~/nf-build-ee1721`, branch `ee1721-fgame120`, HEAD = `a3457289e092ec2af9f1935e0d7ea0e0c58fe026` (before and after fetch).
- `git status --porcelain` (1 line, 0 tracked changes):
  ```
  ?? builds/demo165/
  ```
  Exactly the expected sole entry. `porcelain_count=1`, `porcelain_tracked=0`.

## 3. demo165 hashes + NF_SHIP_EE tokens ✅
- `builds/demo165/index.html` sha256 = `29f16144ae970a6403504a336080c529a60534785a991e8887d60d6101c46cc2` — **MATCH** (`SHA_MATCH=YES`) vs expected `29f16144ae970a6403504a336080c529a60534785a991e8887d60d6101c46cc2`. Size 6,620,842 B — matches expected 6,620,842 B.
- Other hashes (verify.out), all agreeing with BUILD/TEST records:
  - lite.html `70d8c5026672abba291b682a040887526c59fba2fffd95402ba57ae595cb841a`
  - game3.js `f6e4ee10f5d17a17cb9c6dd6a7930f43a5a768b7b365a4fcb69d9cb88e4f4e23`
  - world.js `a92e1c6eed89cd00ea1831fe65167258317dd2db10a0090a21a2a7e27de72ebf`
  - test3.mjs `42e5dcfdffab4fe117ce9b7b54d324ea06702a993b778afe21e18797552b9275`
  - _built_module3.mjs `befca572fb5f90c1de84002493d905cf115ac58b404530017bef028fa69dd304`
  - build3.py `821e5fba367b539a2a24ece69df2b7ca42651ac8e1510154f78f0451abf1c537`
  - page3.html `7b488b8a43c006c09f7144e3401f881234f344d1851960bd5e46ea834db4d215`
- NF_SHIP_EE valued token `NF_SHIP_EE:1717` — **exactly 1× in each** of:
  - `index.html`: valued count 1 (`1 NF_SHIP_EE:1717`), count_1717 = 1
  - `lite.html`: valued count 1 (`1 NF_SHIP_EE:1717`), count_1717 = 1
  - `game3.js`: valued count 1 (`1 NF_SHIP_EE:1717`), count_1717 = 1
  - Value is 1717 in all three, as expected; the producer never stamped (1717 is the inherited demo164 stamp).
  - Transparency note: bare string `NF_SHIP_EE` (without a value) occurs 4× in index.html and 4× in game3.js (code/comment references to the token name), 1× in lite.html. The valued ship token itself is exactly 1× per file.

## 4. Delta footprint vs demo164 — exactly as expected ✅
Comparison base used for the primary `diff -rq`: **same-worktree `builds/demo164` in `~/nf-build-ee1721`** (tracked at the exo head; present, so it was used per the brief's preference order). Ship worktree `~/nf-ship-ee1717/builds/demo164` also present and used for the supplemental assets/1717 comparison (below). `diff -rq` raw output (7 lines):
```
Only in builds/demo165/assets: 1717
Files builds/demo164/_built_module3.mjs and builds/demo165/_built_module3.mjs differ
Files builds/demo164/game3.js and builds/demo165/game3.js differ
Files builds/demo164/index.html and builds/demo165/index.html differ
Files builds/demo164/lite.html and builds/demo165/lite.html differ
Files builds/demo164/test3.mjs and builds/demo165/test3.mjs differ
Files builds/demo164/world.js and builds/demo165/world.js differ
```
Per-file cmp verdicts:
- **Changed source (expected):** `world.js` DIFFER (318,583 → 319,422 B; sha164 `6449875c37a8cb0dc549e8b8b6e02812fc9880e5dbab983e80479583629f274d` → sha165 `a92e1c6eed89cd00ea1831fe65167258317dd2db10a0090a21a2a7e27de72ebf`), `game3.js` DIFFER (700,441 → 702,375 B; `33b1a221eb30dc204d5faf637acfff112369fd2688f6a777da09d7b13c22e2b4` → `f6e4ee10f5d17a17cb9c6dd6a7930f43a5a768b7b365a4fcb69d9cb88e4f4e23`), `test3.mjs` DIFFER (876,844 → 884,151 B; `5c4010c731c99d2f895aca2b9deb0e414895f5ae2648a08f70c858971d43e39b` → `42e5dcfdffab4fe117ce9b7b54d324ea06702a993b778afe21e18797552b9275`)
- **Regenerated build outputs (expected):** `index.html` DIFFER (6,618,076 → 6,620,842 B), `_built_module3.mjs` DIFFER (6,539,414 → 6,542,180 B), `lite.html` DIFFER (same size 10,870 B, hash changed via embedded package hash)
- **Byte-identical (expected):** `build3.py` IDENTICAL (sha `821e5fba367b539a2a24ece69df2b7ca42651ac8e1510154f78f0451abf1c537`, 28,882 B both), `page3.html` IDENTICAL (sha `7b488b8a43c006c09f7144e3401f881234f344d1851960bd5e46ea834db4d215`, 78,682 B both)
- Assets handling: vs the same-worktree demo164, the sole `Only in` entry is `builds/demo165/assets/1717/` — the tracked demo164 has no `assets/1717` snapshot dir (its `assets/` holds only cover.jpg, textures, three.module.js), while demo165's build regenerated it. Supplemental comparison (assets.out) of `~/nf-ship-ee1717/builds/demo164/assets/1717` vs demo165's `assets/1717` shows **exactly 3 files differ — manifest.json, nova-fox.phext, nova-fox.phext.gz** (`diff_count=3`), exactly the briefed regenerated snapshot files. No other files differ; top-level file lists of demo164/demo165 are otherwise identical.
- **Delta footprint confirmed: exactly game3.js, world.js, test3.mjs (source) + index.html, _built_module3.mjs, lite.html (regenerated built outputs), plus the 3 regenerated assets/1717 snapshot files (manifest.json, nova-fox.phext, nova-fox.phext.gz); build3.py and page3.html byte-identical.**

## 5. REBASE-NEEDED scan — 0 ✅
- Grep for `REBASE-NEEDED` across top-level `*.md` in four worktrees (5 files scanned in each: BUILD-QUEUE.md, JOY-BANTER-DRAFT-EMISE.md, JOY-BANTER.md, MR-ENTRY.md, README.md):
  - `~/nf-repo` (HEAD `b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38`): 0
  - `~/nf-ship-ee1717` (HEAD `a3457289e092ec2af9f1935e0d7ea0e0c58fe026`): 0
  - `~/nf-consumer-ee1715` (HEAD `b3e3757ac46fc02f143ebeffa265dc14696cb8e5`): 0
  - `~/nf-build-ee1721` (HEAD `a3457289e092ec2af9f1935e0d7ea0e0c58fe026`): 0
- Total occurrences **`rebase_needed_total=0`** — exactly the expected 0. `grep -l` matched no file in any worktree (exit 1 each).

## 6. Rebase-byte verdict — NO-OP, no test re-run required ✅
- Build base = worktree HEAD = `origin/exo` (after fetch) = `ls-remote` exo = `a3457289e092ec2af9f1935e0d7ea0e0c58fe026` — all four identical.
- `merge-base HEAD origin/exo` = `a3457289e092ec2af9f1935e0d7ea0e0c58fe026`; `rev-list HEAD..origin/exo` = 0; `rev-list origin/exo..HEAD` = 0.
- MR queue ahead is EMPTY per the brief/log, so stack = current exo head alone.
- **Explicit verdict: since origin/exo still == the build base a345728…, a rebase of the F-GAME-120 feature onto the current stack is a byte no-op — it would move zero bytes of the feature. No test re-run is required per the loop rule (re-run only if the rebase moves any byte).** The STOP condition (exo moved) did not trigger; no rebase was performed (this tick was read-only/fetch-only in any case).

## Verdict summary
MERGE-READY verification **PASSES on all checks**: exo unmoved at a345728 (EXO_MOVED=NO), worktree clean except `?? builds/demo165/`, index.html sha256 exact match (6,620,842 B), NF_SHIP_EE:1717 exactly 1× valued token in index.html/lite.html/game3.js, delta footprint exactly game3.js+world.js+test3.mjs (source) + index.html+_built_module3.mjs+lite.html (regenerated) + 3 assets/1717 snapshot files with build3.py/page3.html byte-identical, REBASE-NEEDED = 0 across all four worktrees, rebase = byte no-op.

---

## DRAFT MERGE REQUEST (for the parent tick to record in DEV-LOOP-LOG.md — not recorded by this verifier)

```
MERGE REQUEST — F-GAME-120 "a standing rift crosses from its own cell's ground" (engine stream)
- Item: F-GAME-120 — a standing rift crosses from its own cell's ground, engine stream
- Tree: demo165
- Worktree / branch: ~/nf-build-ee1721 (hub, aletheia-core) / ee1721-fgame120 (uncommitted: ?? builds/demo165/ only, 0 tracked changes)
- Delta base: exo head a3457289e092ec2af9f1935e0d7ea0e0c58fe026 (EE 1717 stamp head); stack = current exo head alone (MR queue ahead empty, verified EE 1725: origin/exo == ls-remote exo == HEAD == a345728…; rebase onto stack = byte no-op, zero bytes move, no test re-run required)
- Delta footprint (intent-to-ship broadcast): source changed — game3.js, world.js, test3.mjs; regenerated built outputs — index.html, _built_module3.mjs, lite.html; regenerated snapshot files — assets/1717/manifest.json, assets/1717/nova-fox.phext, assets/1717/nova-fox.phext.gz; build3.py and page3.html byte-identical to demo164 (cmp-verified)
- demo165/index.html sha256: 29f16144ae970a6403504a336080c529a60534785a991e8887d60d6101c46cc2 (6,620,842 B); NF_SHIP_EE:1717 exactly 1× in index.html, lite.html, game3.js (producer never stamped)
- Test evidence: unit 2457 passed / 0 failed (hub-side, exit 0, 16 F-GAME-120: pins; TEST EE 1723-1724, test-ee1723-fgame120/RESULT.md); Jenkins nova-fox-e2e #145 SUCCESS — E2E-SUMMARY 265 passed / 0 failed, failure set empty, no new failure names vs baseline #144 (265/0, empty)
- REBASE-NEEDED total (~/nf-repo, ~/nf-ship-ee1717, ~/nf-consumer-ee1715, ~/nf-build-ee1721 top-level *.md): 0
- Deviations from BUILD: (1) surfaceStandY deliberately NOT changed — Part 1 names standFeetY's read only; surfaceStandY is a landing/respawn helper, not part of the planting path, left on generation's heightAt. (2) No re-pins needed — no existing pin's literal changed; the literals pins actually assert (riftEnd's standFeetY default, the Hall override, the 2.4 gate) are all unchanged by this build.
- MERGE-READY verification: merge-ready-ee1725-fgame120/RESULT.md (EE 1725, read-back)
- Producer waits for the consumer merge window; producer does not stage, stamp, or push.
```
