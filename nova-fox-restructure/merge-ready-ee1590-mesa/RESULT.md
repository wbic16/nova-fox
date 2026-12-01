# THE MESA — MERGE-READY stack verification (EE 1590)

Read-only hub-side verification. No edits to any game tree, no commits, no pushes, no staging, no stamping, no Jenkins trigger.

Evidence: `hub-verify.sh` (hub script), `run.sh` (scp+ssh runner), `verify.out` (full raw output, 1694 lines, runner exit 0).
Hub: aletheia-core (100.88.154.1, wbic16), repo `~/nf-repo`, remote `origin` = `git@github.com:wbic16/nova-fox.git` (fetch/push, remote_exit=0).
Measured at: 2026-11-29T17:24:07-06:00, unix 1795994647, EE_NOW=1590.

## 1. Fetch / HEAD (all exit 0)

- `git fetch origin exo` — fetch_exit=0
- branch: `exo`
- HEAD: `e80a801fff42f893792ab9974c368d66479e51d4`
- origin/exo: `e80a801fff42f893792ab9974c368d66479e51d4`
- ls-remote origin exo: `e80a801fff42f893792ab9974c368d66479e51d4 refs/heads/exo` (lsremote_exit=0)
- Top log: `e80a801 demo116: THE MESA (monster stream) — build, unit 2025/0` / `dd3e97f demo114: stamp NF_SHIP_EE:1581` / `c57f6ee demo114: consumer EE1579 land Quest Givers S1 …`
- tracked-dirty count: 0 (`git status --porcelain --untracked-files=no | wc -l`)
- Untracked only (pre-existing, not tracked changes): `builds/demo28/`, `builds/demo74/`, `builds/demo75/`, `builds/demo76/`, `hub-verify-ee1080-readonly.sh`

## 2. Stack position — THE MESA vs current head

- MESA commit `e80a801fff42f893792ab9974c368d66479e51d4` exists: `git cat-file -t` = `commit`, cat_exit=0
- HEAD == MESA: YES
- `git merge-base --is-ancestor e80a801 HEAD` exit 0 (yes)
- `git merge-base --is-ancestor HEAD e80a801` exit 0 (yes)
- merge-base(e80a801, HEAD) = `e80a801fff42f893792ab9974c368d66479e51d4`
- Intervening commits `git log e80a801..HEAD --oneline`: none, intervening_count=0, log exit 0
- Intervening touches of `builds/demo116/` or MESA hand-edited files: none — `git log e80a801..HEAD --name-only -- builds/demo116/` empty (exit 0), `git diff --stat e80a801 HEAD -- builds/demo116/` empty (exit 0), grep for `world.js|game3.js|test3.mjs|demo116` over intervening log exit 1 (no matches)

Stack context (from task/log, not re-measured hub-side): the F-GAME-88 D1 MR (EE 1587, branch ee1586-dopamine-d1 @ e782c3c, demo115) queues AFTER THE MESA, so it is not part of THE MESA's stack; QG S2/S3/S4/S5 branches carry no MR entry. There is therefore no earlier-queued MR delta to stack onto.

## 3. demo116 tree verification (hub, working tree clean for demo116)

- `builds/demo116` present; `git status --porcelain -- builds/demo116/` empty
- index.html sha256: `f0fbb2239902cbf01387bb4383229ce3d8a5f737a268876493a7a091c9e8b9fd` — MATCHES expected
- index.html size: 6,446,350 bytes — MATCHES expected
- NF_SHIP_EE stamp: exactly 1 valued stamp, `NF_SHIP_EE:1581` (stamp_count_1581=1, stamp_total_valued=1) — MATCHES expected (inherited from delta base demo114; producer did not re-stamp)

## 4. REBASE-NEEDED

- Grep in `~/nf-repo` top-level `*.md` (BUILD-QUEUE.md, JOY-BANTER-DRAFT-EMISE.md, JOY-BANTER.md, MR-ENTRY.md, README.md): no file matched, grep_files_exit=1, total count = 0

## 5. Delta footprint

Delta base: `dd3e97fdecd70805c20e58300d44e32f2e58b694` (demo114, NF_SHIP_EE:1581). Feature commit: `e80a801` (demo116).

- `git show --stat e80a801 | tail`: **1452 files changed, 2,282,015 insertions(+)** — this is the whole new demo116 tree as one commit (all files under `builds/demo116/` are additions relative to its parent, which did not contain demo116). `git show --pretty=format: --name-only e80a801 | wc -l` = 1452. Notable full-file insertions in that stat: `world.js 4953 +`, `test3.mjs 12355 +`.
- Hand-edited files (per DEV-LOOP-LOG / task brief, verified hub-side by extracting `dd3e97f:builds/demo114/<f>` vs `e80a801:builds/demo116/<f>`, both git-show exits 0):
  - `world.js`: 252,889 → 254,585 bytes, NOT identical, `diff` output 77 lines
  - `game3.js`: 622,294 → 623,989 bytes, NOT identical, `diff` output 49 lines
  - `test3.mjs`: 704,101 → 718,385 bytes, NOT identical, `diff` output 283 lines
  - `build3.py`: 26,844 → 26,844 bytes, IDENTICAL (byte-identical, as logged)
- `git diff --stat dd3e97f..e80a801` overall and the path-mapped `builds/demo114 builds/demo116` diff both report the same 1452-file demo116 addition (full output in verify.out) — a tree-vs-tree rename-aware hand-edit-only stat was not separately measured; the per-file extraction above is the precise hand-edit footprint.

Intent-to-ship footprint for the MR (files whose content actually changes vs demo114): `builds/demo116/world.js`, `builds/demo116/game3.js`, `builds/demo116/test3.mjs`, plus the generated `builds/demo116/index.html` built from them; the remaining demo116 files are the carried-over demo114 tree.

## 6. Prior test evidence (from DEV-LOOP-LOG, EE 1587–1589, not re-run this tick)

Unit 2025 passed / 0 failed; Jenkins nova-fox-e2e build #120 SUCCESS, 265 passed / 0 failed, zero new failure names vs #119.

## Conclusion — NO-OP rebase

**The stack rebase for THE MESA is a NO-OP.** The feature commit e80a801 IS the current exo head (HEAD == origin/exo == ls-remote exo == e80a801), there are zero intervening commits, no earlier-queued MR delta ahead of it, no REBASE-NEEDED flag (count 0), and the demo116 tree on the hub is byte-identical to the tested build (index.html sha256/size/stamp verified). No feature byte moves, so the EE 1587–1589 test evidence stands and no test re-run is required for merge-ready. THE MESA is ready to be recorded as a MERGE REQUEST in DEV-LOOP-LOG.md and to wait for the consumer merge window.
