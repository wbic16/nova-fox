# THE BLOOM (demo97) — MERGE-READY read-only verification

- Scope: READ-ONLY verification hub-side only, on aletheia-core (100.88.154.1, user wbic16), in `~/nf-repo`, via `~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash -c '…'`.
- No edits, commits, pushes, staging, stamping, Jenkins triggers, or awsbox contact were performed by this worker. The only hub-side git mutation in scope was the instructed `git fetch origin` (updates remote-tracking refs only).
- Task directory name says EE 1510; the EE computed hub-side at verification time was EE 1511 (see §6). That is a naming/epoch-boundary difference, not a repo mismatch.

## 1. Repo / exo head

- `git fetch origin` — exit 0.
- Current branch: `exo`
- HEAD: `fc375adfa727bdd46235267ff1457fbcfce8b704`
  - Matches expected HEAD exactly.
  - Commit subject: `demo97: THE BLOOM (monster stream) — build, unit 1775/0`
- `origin/exo`: `fc375adfa727bdd46235267ff1457fbcfce8b704` (identical to HEAD)
- `git ls-remote origin exo`: `fc375adfa727bdd46235267ff1457fbcfce8b704	refs/heads/exo` — exit 0, identical to HEAD.
- Tracked-dirty count (`git status --porcelain`, excluding `??` untracked): **0**
- Untracked count (for completeness, not counted as tracked-dirty): 5
  - `builds/demo28/`, `builds/demo74/`, `builds/demo75/`, `builds/demo76/`, `hub-verify-ee1080-readonly.sh`
- Recent log (hub):
  - `fc375ad demo97: THE BLOOM (monster stream) — build, unit 1775/0`
  - `8d9d5c8 demo96: stamp NF_SHIP_EE:1504`
  - `2534bfe demo96: THE WITHE (monster stream) — build, unit 1736/0`
  - `22f0e0a demo95: stamp NF_SHIP_EE:1494`
  - `f4afc59 demo95: classifyStroke closing-segment seam fix (engine stream) — build, unit 1697/0`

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

- Matches expected 0. A follow-up `grep -n "REBASE-NEEDED" *.md` returned no lines (grep exit 1 = no matches).

## 3. builds/demo97/index.html

- sha256: `3dc89b0e9730ee6bb828c77d1ab2c3cfd9d07e18d8c23bf335f72aa794c7bb65`
  - Matches expected exactly.
- Byte size: `6270275`
  - Matches expected 6,270,275 exactly.
- NF_SHIP_EE — precise counts (both readings reported, not smoothed):
  - Valued token `NF_SHIP_EE:1504`: **exactly 1 occurrence** — matches expected `1 × NF_SHIP_EE:1504`.
    - Line 65208: `const NF_SHIP_EE = "NF_SHIP_EE:1504";`
  - Raw substring `NF_SHIP_EE` (any context): **4 occurrences** in total, because the token is also referenced as a variable:
    - `NF_SHIP_EE` (variable definition name, line 65208)
    - `NF_SHIP_EE:1504` (the valued string, line 65208)
    - `NF_SHIP_EE.split(":")[1]` (line 65209, via `const SHIP_EE = NF_SHIP_EE.split(":")[1];`)
    - `NF_SHIP_EE` inside a template string at line 77429 (`${NF_SHIP_EE}`)
  - Verdict on this item: the expected valued-token count/value is met; the raw substring count is 4, which is the normal variable-definition + references pattern, not extra stamps. No second valued stamp (no other `NF_SHIP_EE:<number>` value) exists in the file.

## 4. Delta footprint — fc375ad vs parent

- Feature commit: `fc375adfa727bdd46235267ff1457fbcfce8b704`
- Parent / delta base: `8d9d5c83f01fc7a1cba50145daabe3e933083058`
  - Matches expected delta base exactly.
  - Parent subject: `demo96: stamp NF_SHIP_EE:1504` (the EE 1504 stamp, on demo96 — as recorded in the log).
- `git diff --shortstat 8d9d5c8… fc375ad…`:
  - **1122 files changed, 1801815 insertions(+), 0 deletions**
  - (`git diff --numstat` totals agree: files=1122, insertions=1801815, deletions=0.)
- Files outside `builds/demo97/`: **0** — confirmed (`git diff --name-only` filtered for non-`builds/demo97/` prefix = 0).
- Of the 1122 files, 1055 are under `builds/demo97/assets/`.
- This is a whole-new-tree delta: demo97 is added as a new tree against the demo96-stamp parent, so every demo97 file appears as a new file in the diff. That is the actual footprint; it is not a small hand-edit-only diff.
- Expected key files — all present in the footprint:
  - `builds/demo97/world.js` — present
  - `builds/demo97/game3.js` — present
  - `builds/demo97/test3.mjs` — present
  - `builds/demo97/index.html` — present
  - `builds/demo97/lite.html` — present
  - `builds/demo97/_built_module3.mjs` — present
  - `builds/demo97/assets/…` — present (1055 files)
- Hand-edited vs regenerated split — NOT derivable from this commit alone:
  - The task's expected split (hand-edited: `world.js`, `game3.js`, `test3.mjs`; regenerated: `index.html`, `lite.html`, `_built_module3.mjs`; plus `assets/` files) is consistent with the footprint (all named files are in it), but the git evidence here cannot confirm that split: the diff adds the entire tree, and a search for "hand-edit / hand edit" in `builds/demo97/*.md` and top-level `*.md` found no marker, and no BLOOM producer report naming the hand-edited subset was found in the repo docs searched. This is reported as unverified-by-this-evidence, not as a mismatch and not as confirmed.

## 5. Earlier-queued merge requests ahead of THE BLOOM

Evidence from the top-level `*.md` files grepped above:

- `grep -i "pending" *.md`: **no matches in any top-level .md file.**
- `grep -i "merge request" *.md`: **no matches.**
- `grep -i "bloom" *.md`: **no matches** — THE BLOOM itself is not mentioned in any top-level .md file in ~/nf-repo.
- The only MR-named top-level file is `MR-ENTRY.md`, and it is an old entry, not a pending BLOOM-ahead queue item:
  - Title: `# MR — Nova Fox LEG B: X-FACTOR GAME SURFACES (EE 1351)` — demo73 / xfactor work, base `c51efdd`, branch `x-surfaces`.
  - It is not marked "pending" anywhere, carries no REBASE-NEEDED flag, and does not mention THE BLOOM.
- Conclusion, strictly on this evidence: **no other merge request is recorded as pending in the repo top-level *.md files, and nothing in those files records an MR queued ahead of THE BLOOM.** Note the boundary of this evidence: the canonical dev-loop pipeline log (DEV-LOOP-LOG.md) lives in `~/workspace/nova-fox-restructure/` on this machine, not in ~/nf-repo, and was outside the hub-side grep scope instructed for this check.

## 6. Current EE (hub-side)

Formula: `EE = floor((now_unix − 1795327200)/420)+1`

- First hub sample: now_unix = 1795961479 → **EE 1511**
- Last hub sample: now_unix = 1795961531 → **EE 1511**
- Hub clock at last sample: Sun Nov 29 08:11:59 CST 2026 (14:11:59 UTC).

## Verdict

**Stack rebase is a NO-OP for THE BLOOM.**

- The feature commit `fc375adfa727bdd46235267ff1457fbcfce8b704` IS the current exo head: HEAD == origin/exo == ls-remote exo, all three identical, after a clean fetch (exit 0).
- REBASE-NEEDED total = 0, tracked tree clean (0 tracked-dirty), and no earlier-queued MR is recorded as pending in the repo top-level docs (§5, with the MR-ENTRY.md EE 1351 nuance noted).
- Therefore rebasing THE BLOOM onto the stack (current head + earlier-queued deltas) moves **0 bytes**: there is nothing ahead of it to rebase onto and nothing earlier-queued to stack beneath it in the evidence checked.
- All expected values matched: HEAD, parent/delta base, index.html sha256, index.html byte size, and the single valued stamp `NF_SHIP_EE:1504`.
- Two things named plainly, neither smoothed over:
  1. Raw `NF_SHIP_EE` substring count in index.html is 4, not 1 — the "exactly 1" holds for the valued token `NF_SHIP_EE:1504` (§3).
  2. The hand-edited/regenerated file split is not derivable from commit fc375ad (whole-tree addition, 1122 files / 1,801,815 insertions / 0 deletions); all expected files are present in the footprint, but the split itself is unverified by this read-only git evidence (§4).
