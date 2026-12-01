# MERGE-READY hub recon — crossHomeToNova logging (demo82) — EE 1420

Read-only recon on aletheia-core, `~/nf-repo`, branch `exo`, via fleet-ssh.sh pattern
(scp script to hub + `fleet-ssh.sh aletheia-core bash /tmp/...`, copied from
test-ee1419-crosshome/run-*.sh). No edits, commits, pushes, merges, stamps,
staging, or Jenkins triggers performed. `git fetch origin exo` only.
Recon run: 2026-11-28T21:38:58-06:00, EE_NOW=1420.
Raw outputs: `recon.out` (hub-recon.sh), `recon2.out` (hub-recon2.sh) in this directory.

## 1. HEAD / origin — HEAD HAS MOVED (plainly)

- Expected HEAD: `c8e7068c7b5fbba15d84920d6d798ad897564395`
- **Actual HEAD: `2089be077a71bffba59e3764180f9eddbf68b1ea` — HEAD match: NO**
- `origin/exo`: `2089be077a71bffba59e3764180f9eddbf68b1ea`
- `git ls-remote origin exo`: `2089be077a71bffba59e3764180f9eddbf68b1ea refs/heads/exo`
- Fetch: exit 0, `* branch exo -> FETCH_HEAD` — HEAD, origin/exo and ls-remote
  all agree at 2089be0. Whether the fetch itself moved origin/exo in this run
  cannot be distinguished from the output (no old→new line shown); the local
  HEAD was already / is now at 2089be0.
- Branch: `exo`
- Tracked-dirty count: **0** (untracked only: `builds/demo28/`, `builds/demo74/`,
  `builds/demo75/`, `builds/demo76/`, `hub-verify-ee1080-readonly.sh`)
- Log -3:
  - `2089be0 cadence: EE 1420 daily pass (2026-11-28) — 46 items, median i2b 8 EE, median i2deploy-ready 23 EE; Play 1 batch + 7 more ships landed (EE 1273-1414); F-1/F-2 false-ready closed at true deploy-ready EE 1361; GATE-RULES.md gate defaults enacted (flake rule, persisted fixture verdicts, gate-tree HEAD check)`
  - `c8e7068 demo82: crossHomeToNova per-attempt logging instrumentation (engine stream, EE 1418)`
  - `500eb1d demo81: stamp NF_SHIP_EE:1414` (full: `500eb1da36b48722630f509918dc7f1a8032369f`)

### Implication for the rebase
- `c8e7068` **is an ancestor of HEAD**; exactly one commit sits on top of it:
  `2089be0`.
- That commit touches **only `cadence/`** — 5 files, 361 insertions(+), 5 deletions(-):
  `cadence/CADENCE.md` (M), `cadence/GATE-RULES.md` (A),
  `cadence/cadence-2026-11-28.png` (A), `cadence/cadence-2026-11-28.svg` (A),
  `cadence/cadence-data.md` (M).
- It touches **0 files under `builds/demo82/`**.
- So per the task's framing, the rebase is **no longer a literal no-op at the
  HEAD level** (HEAD ≠ c8e7068), but the stack delta since c8e7068 is
  disjoint from the feature footprint — no demo82 file is affected, so a
  rebase of the feature onto current head should be conflict-free with
  respect to this commit (evidence-based expectation, not a performed rebase;
  no rebase was attempted in this read-only recon).

## 2. Delta footprint of c8e7068 vs parent 500eb1d

### (a) Git-level (commit vs parent)
- `git show --stat c8e7068` / `git diff --stat 500eb1d..c8e7068` (identical):
  **697 files changed, 1,162,591 insertions(+)** — the commit adds the whole
  `builds/demo82/` tree in git terms (all files shown as new, e.g.
  `builds/demo82/cdp_test3.mjs | 2509 +` as a new file).
- Commit: author Emise Mirrorborn <wbic16@phext.io>, 2026-11-28 21:21:59 -0600,
  subject `demo82: crossHomeToNova per-attempt logging instrumentation (engine stream, EE 1418)`.

### (b) Feature delta within the tree (demo82 vs demo81) — CONFIRMED: cdp_test3.mjs only
- Blob diff `500eb1d:builds/demo81/cdp_test3.mjs` → `c8e7068:builds/demo82/cdp_test3.mjs`:
  **1 file changed, 15 insertions(+), 2 deletions(-)** — matches the prior log's +15/-2.
  - Blobs: demo81 `3a0bfe053d16ba13a52657d296cbd71e68255b50` → demo82 `ea829337fe5a2b2fc7c1d320e60328e7601f8dba`
  - Content: adds `crossHomeSnap(tag)` helper logging realm/pos/yaw/pitch/rift/transit/dead/gravDir
    as `.. crossHomeToNova <tag>: {...}`; calls it at attempt start and at attempt exit;
    adds `reason` tracking (`timeout`/`crossed`/`dead`/`folded`) in `crossHomeToNova()`.
- Full per-file blob comparison of every demo81 top-level entry vs its demo82
  counterpart (see recon.out): **every file identical (same=YES) except
  `cdp_test3.mjs` (same=NO)**. No file new in demo82, none missing.
- Specifically requested files — all identical blobs demo81→demo82:
  - `world.js`: `e2161cd3c7b955b5d2e44b01748af466bfef13e5` = same
  - `game3.js`: `f0ae59a33b5609a65e70140387bb5f8692c5e3d3` = same
  - `test3.mjs`: `0aefc80c709ff93ef6ef087749c1e40353f2783e` = same
  - `page3.html`: `cd495ecec6069739a6aaf119abb6fbe586907d40` = same
  - `index.html`: `813233c466feb011da48ae349a811590cc6c239c` = same

## 3. REBASE-NEEDED open count — 0

Top-level `~/nf-repo/*.md` (hub), `grep -c "REBASE-NEEDED"` per file:
- `BUILD-QUEUE.md`: 0
- `JOY-BANTER-DRAFT-EMISE.md`: 0
- `JOY-BANTER.md`: 0
- `MR-ENTRY.md`: 0
- `README.md`: 0
- **Total (top-level): 0**
- Recursive `--include="*.md"` over the whole repo: also **0**.

(First-pass script had a shell arithmetic glitch in its recursive section only;
the clean second pass above supersedes it — both passes agree on 0.)

## 4. demo82 index.html — CONFIRMED

- Worktree sha256: `6987b08b5def6b653918c2003f98df9229d49994edf5ee8b0d70a3f98e414990`
- Commit-blob sha256 (`git show c8e7068:builds/demo82/index.html | sha256sum`): same value
- Expected: `6987b08b5def6b653918c2003f98df9229d49994edf5ee8b0d70a3f98e414990` — **MATCH**
- NF_SHIP_EE tokens: exactly **1 × `NF_SHIP_EE:1414`**, no other NF_SHIP_EE value present
  (COUNT_1414=1, COUNT_ANY=1) — **MATCH**

## Verdict summary
- HEAD match: **NO — HEAD moved one commit beyond c8e7068 to 2089be0 (cadence EE 1420 daily pass, cadence/-only, 0 demo82 files).**
- Feature commit c8e7068: present, parent 500eb1d, ancestor of HEAD.
- Delta footprint: git-level whole demo82 tree (697 files, +1,162,591); feature-level demo81→demo82 = **cdp_test3.mjs only, +15/-2**.
- REBASE-NEEDED: **0** open.
- demo82 index.html sha256 + NF_SHIP_EE:1414 ×1: **both confirmed**.
