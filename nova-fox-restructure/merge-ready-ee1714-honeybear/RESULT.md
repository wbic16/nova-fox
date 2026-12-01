# Nova Fox MERGE-READY verification — The Honeybear (glimmer redesign, F-GAME-90 slice 3, monster stream) — EE 1714

Read-only / fetch-only verification. No commits, no pushes, no edits to any tree, no stamping, no staging, no merge, no Jenkins trigger, no e2e run, no edit to DEV-LOOP-LOG.md.
All execution hub-side on aletheia-core (100.88.154.1, wbic16) in worktree `~/nf-build-ee1710` (branch `ee1710-honeybear`), tree `demo163`.
Evidence class: read-back. Evidence files in this directory: `hub-verify.sh` (hub script), `run.sh` (scp + fleet-ssh.sh runner), `verify.out` (full raw output, runner exit 0).
Hub snapshot: 2026-11-30T07:54:38-06:00 → 07:54:40-06:00, hub EE_NOW=1714 at both start and end (unix 1796046878 → 1796046880). No read/transport errors — scp + fleet-ssh succeeded first try.

Prior evidence relied on (read locally, not re-run):
- TEST EE 1713-1714 (`~/workspace/nova-fox-restructure/test-ee1712-honeybear/RESULT.md`): unit 2441 passed / 0 failed (exit 0, 28 `honeybear:` pins), Jenkins nova-fox-e2e #143 SUCCESS, E2E-SUMMARY 265 passed / 0 failed, failure set empty, no new failure names vs baseline #142 (265/0, empty).
- BUILD EE 1710-1712 (`~/workspace/nova-fox-restructure/build-ee1710-honeybear/RESULT.md`): base exo head `9df44ecd720a8c34889b5d2a40f099b89de9aa13`, delta vs demo162 = world.js, game3.js, test3.mjs + regenerated built outputs; build3.py and page3.html byte-identical. Deviation carried: honey accel/decel scoped to non-hunt gait, hunt spool pinned at shipped 1.0.

## 1. Exo head — NOT moved ✅
- In `~/nf-build-ee1710`: `git fetch origin` exit 0.
- branch = `ee1710-honeybear`
- HEAD before fetch = `9df44ecd720a8c34889b5d2a40f099b89de9aa13`
- HEAD after fetch = `9df44ecd720a8c34889b5d2a40f099b89de9aa13`
- `origin/exo` before fetch = `9df44ecd720a8c34889b5d2a40f099b89de9aa13`
- `origin/exo` after fetch = `9df44ecd720a8c34889b5d2a40f099b89de9aa13`
- `git ls-remote origin exo` = `9df44ecd720a8c34889b5d2a40f099b89de9aa13	refs/heads/exo` (exit 0)
- Expected build base (EE 1705 stamp head, demo162 lineage): `9df44ecd720a8c34889b5d2a40f099b89de9aa13` — **exact match. Exo did NOT move.** Script verdict line: `EXO_MOVED=NO`.
- Head log (HEAD and origin/exo identical): `9df44ec demo162: stamp NF_SHIP_EE:1705` on top of `bb565bc demo162: variants trim — registry to two anchors (EE 1405, EE 1659)`.

## 2. Worktree status — exactly as expected ✅
- Worktree: `~/nf-build-ee1710`, branch `ee1710-honeybear`, HEAD = `9df44ecd720a8c34889b5d2a40f099b89de9aa13` (before and after fetch).
- `git status --porcelain` (1 line, 0 tracked changes):
  ```
  ?? builds/demo163/
  ```
  Exactly the expected sole entry. `porcelain_count=1`, `porcelain_tracked=0`.

## 3. demo163 hashes + NF_SHIP_EE tokens ✅
- `builds/demo163/index.html` sha256 = `02961bcd33c23438f9db88f67295c5cd4eeffc6aa41116e0daf344896c713ffd` — **MATCH** (`SHA_MATCH=YES`) vs recorded `02961bcd33c23438f9db88f67295c5cd4eeffc6aa41116e0daf344896c713ffd`. Size 6,618,076 B — matches recorded 6,618,076 B.
- Other hashes (verify.out), all agreeing with BUILD/TEST records:
  - lite.html `329af0fe91ce82fecfbf2dad899777a13d5c55ac3d632e10d8240cbd25ceef41`
  - game3.js `765642e64b58f2d77c149e3dbea45cef75492d21c8c987f713ca803bdc38f5f0`
  - world.js `6449875c37a8cb0dc549e8b8b6e02812fc9880e5dbab983e80479583629f274d`
  - test3.mjs `5c4010c731c99d2f895aca2b9deb0e414895f5ae2648a08f70c858971d43e39b`
  - _built_module3.mjs `3d49f30540cee25b2496bc9ccd296a717f4ac217d2090980f0b041533e556975`
  - build3.py `821e5fba367b539a2a24ece69df2b7ca42651ac8e1510154f78f0451abf1c537`
  - page3.html `1364b484b4be5ffa9706918d384deafac18539e58dea15079a0927b71377398a`
- NF_SHIP_EE valued token `NF_SHIP_EE:1705` — **exactly 1× in each** of:
  - `index.html`: valued count 1 (`1 NF_SHIP_EE:1705`), count_1705 = 1
  - `lite.html`: valued count 1 (`1 NF_SHIP_EE:1705`), count_1705 = 1
  - `game3.js`: valued count 1 (`1 NF_SHIP_EE:1705`), count_1705 = 1
  - Value is 1705 in all three, as expected; the producer never stamped (1705 is the inherited demo162 stamp).
  - Transparency note: bare string `NF_SHIP_EE` (without a value) occurs 4× in index.html and 4× in game3.js (code/comment references to the token name), 1× in lite.html. The valued ship token itself is exactly 1× per file.

## 4. Delta footprint vs demo162 — exactly as expected ✅
Comparison base: same-worktree `builds/demo162` in `~/nf-build-ee1710` (tracked at the exo head); ship worktree `~/nf-ship-ee1705/builds/demo162` also present. `diff -rq` raw output (7 lines):
```
Only in builds/demo163/assets: 1705
Files builds/demo162/_built_module3.mjs and builds/demo163/_built_module3.mjs differ
Files builds/demo162/game3.js and builds/demo163/game3.js differ
Files builds/demo162/index.html and builds/demo163/index.html differ
Files builds/demo162/lite.html and builds/demo163/lite.html differ
Files builds/demo162/test3.mjs and builds/demo163/test3.mjs differ
Files builds/demo162/world.js and builds/demo163/world.js differ
```
Per-file cmp verdicts:
- **Changed source (expected):** `world.js` DIFFER (309,576 → 318,583 B; sha162 `019ceaba9562a20b606d0afcb04dd7ab9a0fece2654b49d38d6fe5a277d993ad` → sha163 `6449875c37a8cb0dc549e8b8b6e02812fc9880e5dbab983e80479583629f274d`), `game3.js` DIFFER (688,055 → 700,441 B; `aaed1bf5834911859be1c3c23cd8569c0347f3bdbfa859f01a443b9d5d8b6ad6` → `765642e64b58f2d77c149e3dbea45cef75492d21c8c987f713ca803bdc38f5f0`), `test3.mjs` DIFFER (865,445 → 876,844 B; `d1804bb4cf99093689c307c2cf206a218a996afb0746287bf39942aaa8b66032` → `5c4010c731c99d2f895aca2b9deb0e414895f5ae2648a08f70c858971d43e39b`)
- **Regenerated build outputs (expected):** `index.html` DIFFER (6,596,893 → 6,618,076 B), `_built_module3.mjs` DIFFER (6,518,231 → 6,539,414 B), `lite.html` DIFFER (same size 10,870 B, hash changed via embedded package hash)
- **Byte-identical (expected):** `build3.py` IDENTICAL (sha `821e5fba367b539a2a24ece69df2b7ca42651ac8e1510154f78f0451abf1c537`, 28,882 B both), `page3.html` IDENTICAL (sha `1364b484b4be5ffa9706918d384deafac18539e58dea15079a0927b71377398a`, 78,682 B both)
- The sole `Only in` entry is `builds/demo163/assets/1705/` — the git-ignored snapshot directory the tree's own `--lite` build regenerates (established pattern), not a source change. No other files differ; top-level file lists of demo162/demo163 are otherwise identical.
- **Delta footprint confirmed: exactly world.js, game3.js, test3.mjs (source) + index.html, _built_module3.mjs, lite.html (regenerated built outputs), plus the assets/1705 snapshot dir.**

## 5. REBASE-NEEDED scan — 0 ✅
- In `~/nf-repo` top-level `*.md` (5 files scanned: BUILD-QUEUE.md, JOY-BANTER-DRAFT-EMISE.md, JOY-BANTER.md, MR-ENTRY.md, README.md): `grep -l` matched no file (exit 1), total occurrences **`rebase_needed_total=0`** — exactly the expected 0.
- Observation recorded plainly: `~/nf-repo` local HEAD at scan time was `b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38` (its own pre-existing local state, unchanged from prior ticks); this does not affect the scan (working-tree *.md files) nor the exo verdict, which was taken from the build worktree's fetched `origin/exo` + `ls-remote`.

## 6. Rebase-byte verdict — NO-OP, no test re-run required ✅
- Build base = worktree HEAD = `origin/exo` (after fetch) = `ls-remote` exo = `9df44ecd720a8c34889b5d2a40f099b89de9aa13` — all four identical.
- `merge-base HEAD origin/exo` = `9df44ecd720a8c34889b5d2a40f099b89de9aa13`; `rev-list HEAD..origin/exo` = 0; `rev-list origin/exo..HEAD` = 0.
- MR queue ahead is EMPTY per brief/log, so stack = current exo head alone.
- **Explicit verdict: since origin/exo still == the build base 9df44ec…, a rebase of the Honeybear feature onto the current stack is a byte no-op — it would move zero bytes of the feature. No test re-run is required per the loop rule (re-run only if the rebase moves any byte).** The STOP condition (exo moved) did not trigger; no rebase was performed (this tick was read-only/fetch-only in any case).

## Verdict summary
MERGE-READY verification **PASSES on all checks**: exo unmoved at 9df44ec, worktree clean except `?? builds/demo163/`, index.html sha256 exact match (6,618,076 B), NF_SHIP_EE:1705 exactly 1× valued token in index.html/lite.html/game3.js, delta footprint exactly world.js+game3.js+test3.mjs (source) + index.html+_built_module3.mjs+lite.html (regenerated) with build3.py/page3.html byte-identical, REBASE-NEEDED = 0, rebase = byte no-op.

---

## DRAFT MERGE REQUEST (for the parent tick to record in DEV-LOOP-LOG.md — not recorded by this verifier)

```
MERGE REQUEST — The Honeybear (glimmer redesign, F-GAME-90 slice 3, monster stream)
- Item: The Honeybear — glimmer redesign, F-GAME-90 slice 3, monster stream
- Tree: demo163
- Worktree / branch: ~/nf-build-ee1710 (hub, aletheia-core) / ee1710-honeybear (uncommitted: ?? builds/demo163/ only, 0 tracked changes)
- Delta base: exo head 9df44ecd720a8c34889b5d2a40f099b89de9aa13 (EE 1705 stamp head, demo162 lineage); stack = current exo head alone (MR queue ahead empty, verified EE 1714: origin/exo == ls-remote exo == HEAD == 9df44ec…; rebase onto stack = byte no-op, zero bytes move, no test re-run required)
- Delta footprint (intent-to-ship broadcast): source changed — world.js, game3.js, test3.mjs; regenerated built outputs — index.html, _built_module3.mjs, lite.html; snapshot dir — assets/1705/ (git-ignored, build-regenerated); build3.py and page3.html byte-identical to demo162 (cmp-verified)
- demo163/index.html sha256: 02961bcd33c23438f9db88f67295c5cd4eeffc6aa41116e0daf344896c713ffd (6,618,076 B); NF_SHIP_EE:1705 exactly 1× in index.html, lite.html, game3.js (producer never stamped)
- Test evidence: unit 2441 passed / 0 failed (hub-side, exit 0, 28 honeybear: pins; TEST EE 1713-1714, test-ee1712-honeybear/RESULT.md); Jenkins nova-fox-e2e #143 SUCCESS — E2E-SUMMARY 265 passed / 0 failed, failure set empty, no new failure names vs baseline #142 (265/0, empty)
- REBASE-NEEDED total (~/nf-repo top-level *.md): 0
- Deviation carried: honey accel/decel scoped to non-hunt gait only; hunt spool pinned at shipped 1.0 (hunt path NOT honeyed, held by a dedicated honeybear pin) — resolves the collision between the honey-accel design clause and the shipped F-GAME-33/51/96 hunt pins in favor of both texts as far as they can both hold; no existing assertion weakened, reworded, or removed. Also: lite.html regenerated as a necessary --lite build output (EE 1679 pattern), not a source edit.
- MERGE-READY verification: merge-ready-ee1714-honeybear/RESULT.md (EE 1714, read-back)
- Producer waits for the consumer merge window; producer does not stage, stamp, or push.
```
