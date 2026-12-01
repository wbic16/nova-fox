# THE REACH (demo98) — MERGE-READY read-only verification — EE 1520

- Scope: READ-ONLY verification hub-side only, on aletheia-core (100.88.154.1, user wbic16), in `~/nf-repo`, via direct SSH through the Tailscale proxy (pattern copied from `test-ee1518-reach/run.sh` and `merge-ready-ee1500-withe/run.sh`: scp hub script to `/tmp/nf1520-hub-verify.sh`, run via ssh, capture to `verify.out`).
- No edits to game code, no commits, no pushes, no staging, no stamping, no Jenkins triggers, no merges, no awsbox contact were performed. The only hub-side git mutation was the instructed `git fetch origin exo` (updates remote-tracking refs only).
- Evidence: `hub-verify.sh`, `run.sh`, `verify.out` in this directory.
- Directory name says EE 1520; hub-side EE computed at verification time was also EE 1520 (see §6) — no epoch-boundary discrepancy.

## 1. Repo / exo head

- `git fetch origin exo` — exit 0.
- Current branch: `exo`
- HEAD: `8226b6ff3ae8f955850fbed9aacb0e010e362751`
  - Matches expected feature commit exactly.
  - Commit subject: `demo98: THE REACH (monster stream) — build, unit 1814/0`
- `origin/exo`: `8226b6ff3ae8f955850fbed9aacb0e010e362751` (identical to HEAD)
- `git ls-remote origin exo`: `8226b6ff3ae8f955850fbed9aacb0e010e362751	refs/heads/exo` — identical to HEAD.
- HEAD parent: `97d43ad9e7f92dd8f9e55dd5b453d48e41289b9a`
  - Matches expected delta base exactly.
  - Parent subject: `demo97: stamp NF_SHIP_EE:1513`
- Recent log (hub):
  - `8226b6f demo98: THE REACH (monster stream) — build, unit 1814/0`
  - `97d43ad demo97: stamp NF_SHIP_EE:1513`
  - `fc375ad demo97: THE BLOOM (monster stream) — build, unit 1775/0`
  - `8d9d5c8 demo96: stamp NF_SHIP_EE:1504`
  - `2534bfe demo96: THE WITHE (monster stream) — build, unit 1736/0`
  - `22f0e0a demo95: stamp NF_SHIP_EE:1494`

## 2. REBASE-NEEDED count

Top-level `*.md` files in `~/nf-repo` (5 files), `grep -c "REBASE-NEEDED"` per file:

| File | Count |
| --- | --- |
| BUILD-QUEUE.md | 0 |
| JOY-BANTER-DRAFT-EMISE.md | 0 |
| JOY-BANTER.md | 0 |
| MR-ENTRY.md | 0 |
| README.md | 0 |
| **Total** | **0** |

- `grep -n "REBASE-NEEDED" *.md` returned no lines (grep exit 1 = no matches).

## 3. Tracked-dirty

- Tracked-dirty count (`git status --porcelain --untracked-files=no | wc -l`): **0**
- Untracked count (for completeness, not counted as tracked-dirty): 5
  - `builds/demo28/`, `builds/demo74/`, `builds/demo75/`, `builds/demo76/`, `hub-verify-ee1080-readonly.sh` (all pre-existing, same as prior ticks)

## 4. builds/demo98/index.html

- sha256: `4ec8fe01eb9947e27e71af16423d3e83eb72fb8b9e5eef1a18edbc6deb2f009d`
  - Matches expected exactly.
- Byte size: `6273493`
  - Matches expected 6,273,493 exactly.
- NF_SHIP_EE — precise counts (both readings reported, not smoothed):
  - Valued token `NF_SHIP_EE:1513`: **exactly 1 occurrence** — matches expected.
    - Line 65221: `const NF_SHIP_EE = "NF_SHIP_EE:1513";`
    - `grep -o "NF_SHIP_EE:[0-9]*" | sort | uniq -c` = `1 NF_SHIP_EE:1513` — no other valued stamp exists.
  - Raw substring `NF_SHIP_EE` (any context): **4 occurrences** in total, the normal variable-definition + references pattern:
    - `NF_SHIP_EE` (variable definition name, line 65221)
    - `NF_SHIP_EE:1513` (the valued string, line 65221)
    - `NF_SHIP_EE.split(":")[1]` (line 65222)
    - `NF_SHIP_EE` inside a template string at line 77466
  - Verdict on this item: valued-token count/value met; raw substring count 4 is not extra stamps.

## 5. Delta footprint — 97d43ad..8226b6f

- Feature commit: `8226b6ff3ae8f955850fbed9aacb0e010e362751`
- Delta base: `97d43ad9e7f92dd8f9e55dd5b453d48e41289b9a` (HEAD parent, matches expected)
- `git diff --shortstat 97d43ad..8226b6f`:
  - **1175 files changed, 1881463 insertions(+), 0 deletions**
  - (`git diff --numstat` totals agree: files=1175, insertions=1881463, deletions=0.)
- Files outside `builds/demo98/`: **0** — confirmed; outside list is `(none)`.
- Of the 1175 files, 1108 are under `builds/demo98/assets/`.
- This is a whole-new-tree delta: demo98 is added as a new tree against the demo97-stamp parent, so every demo98 file appears as a new file in the diff. That is the actual footprint; it is not a small hand-edit-only diff.
- Expected key files — all present in the footprint (count=1 each):
  - `builds/demo98/world.js` — present
  - `builds/demo98/game3.js` — present
  - `builds/demo98/test3.mjs` — present
  - `builds/demo98/index.html` — present
  - `builds/demo98/lite.html` — present
  - `builds/demo98/_built_module3.mjs` — present
  - `builds/demo98/assets/…` — present (1108 files)
- Hand-edited vs regenerated split:
  - From prior records (task brief / BUILD tick EE 1517): hand-edits were `world.js`, `game3.js`, `test3.mjs` in builds/demo98 (39 new `reach:` checks); regenerated were `index.html`, `lite.html`, `_built_module3.mjs`, `assets/`.
  - That split is consistent with the footprint (all named files are in it), but it is **not derivable from this commit alone** — the git diff adds the entire tree. Reported as prior-record-sourced, not as confirmed by this read-only git evidence.

## 6. Earlier-queued merge requests / stack

- From DEV-LOOP-LOG.md (local, `~/workspace/nova-fox-restructure/DEV-LOOP-LOG.md`): THE BLOOM's MR was carried by the EE 1513 consumer build, shipped at EE 1513, and closed at EE 1514. Subsequent ticks (EE 1515 HARVEST, EE 1516 DESIGN, EE 1517 BUILD, EE 1519–1520 TEST) each record "no merge request pending". No earlier-queued MR is ahead of THE REACH.
- Hub-side top-level `*.md` evidence is consistent: REBASE-NEEDED total 0 (§2); MR-ENTRY.md is the historical EE 1351 entry noted in prior ticks, not a pending MR.

## 7. Current EE (hub-side)

Formula: `EE = floor((now_unix − 1795327200)/420)+1`

- First hub sample: now_unix = 1795965496, date `2026-11-29T09:18:16-06:00` → **EE 1520**
- Last hub sample: now_unix = 1795965500 → **EE 1520**

## Verdict

**MERGE-READY — stack rebase is a NO-OP for THE REACH.**

- The feature commit `8226b6ff3ae8f955850fbed9aacb0e010e362751` IS the current exo head: HEAD == origin/exo == ls-remote exo, all three identical, after a clean fetch (exit 0).
- REBASE-NEEDED total = 0, tracked tree clean (0 tracked-dirty), and no earlier-queued MR ahead of it (§6).
- Therefore rebasing THE REACH onto the stack (current head + earlier-queued deltas) moves **0 bytes**. Per the MERGE-READY rule, tests are **NOT re-run** (no byte moved); the TEST evidence from EE 1519–1520 stands.
- All expected values matched: HEAD, parent/delta base, index.html sha256, index.html byte size, and the single valued stamp `NF_SHIP_EE:1513`.
- Named plainly: raw `NF_SHIP_EE` substring count is 4, not 1 — the "exactly 1" holds for the valued token `NF_SHIP_EE:1513` (§4). Hand-edited/regenerated split is prior-record-sourced, not derivable from the commit alone (§5).

## MERGE REQUEST (full data — producer WAITS for the consumer)

- Item: **THE REACH** (monster stream)
- Tree: **demo98** (`builds/demo98/`)
- Feature commit: `8226b6ff3ae8f955850fbed9aacb0e010e362751` — "demo98: THE REACH (monster stream) — build, unit 1814/0"
- Delta base: `97d43ad9e7f92dd8f9e55dd5b453d48e41289b9a` — "demo97: stamp NF_SHIP_EE:1513" (HEAD parent)
- Delta footprint (intent-to-ship broadcast): **1175 files changed, 1,881,463 insertions, 0 deletions; 0 files outside `builds/demo98/`; 1108 files under `builds/demo98/assets/`**
  - Hand-edited (per BUILD record, not derivable from commit alone): `builds/demo98/world.js`, `builds/demo98/game3.js`, `builds/demo98/test3.mjs`
  - Regenerated (per BUILD record): `builds/demo98/index.html`, `builds/demo98/lite.html`, `builds/demo98/_built_module3.mjs`, `builds/demo98/assets/…`
  - demo98 index.html: 6,273,493 bytes, sha256 `4ec8fe01eb9947e27e71af16423d3e83eb72fb8b9e5eef1a18edbc6deb2f009d`, valued stamp `NF_SHIP_EE:1513` exactly once (producer tree, unstamped for demo98)
- Test evidence (from TEST tick EE 1519–1520, `test-ee1518-reach/RESULT.md`; not re-run this tick because rebase moved 0 bytes):
  - Unit hub-side (demo98, `node test3.mjs`): **1814 passed / 0 failed**, exit 0, including 39 new `reach:` checks
  - Jenkins e2e: job **nova-fox-e2e #103**, SUCCESS, **265 passed / 0 failed**, duration 321,704 ms, queue item 729, trigger HTTP 201, PORT 9595, params TREE=builds/demo98, HARNESS=cdp_test3.mjs
  - Baseline comparison: lineage baseline #102 = 265/0, empty failure set; #103 = 265/0 — **no new failure names**
- Stack rebase: NO-OP (feature is exo head, no earlier-queued MR, 0 bytes moved)
- Producer status: WAITS for the consumer merge window. No staging, no stamp, no push performed by this producer tick.
