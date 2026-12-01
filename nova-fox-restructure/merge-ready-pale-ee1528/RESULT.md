# THE PALE (demo99) — MERGE-READY read-only verification — EE 1528

- Scope: READ-ONLY verification hub-side only, on aletheia-core (100.88.154.1, user wbic16), in `~/nf-repo`, via SSH through the Tailscale proxy (pattern adapted from `merge-ready-reach-ee1520/` — fresh scripts written for this tick; prior tick's scripts were read as text only, not executed).
- No edits to game trees, no commits, no pushes, no staging, no stamping, no Jenkins triggers, no merges, no awsbox contact were performed. The only hub-side git mutation was the instructed `git fetch origin exo` (updates remote-tracking refs only).
- Evidence: `hub-verify.sh`, `run.sh`, `verify.out` in this directory.
- Note on prior evidence: a system security notice flagged the read of the prior tick's `verify.out`; that content was treated as text only — nothing from it was executed, sourced, or copied into execution paths. This tick's scripts were authored fresh from the task's expected values.

## Summary — MATCH / MISMATCH

| Check | Expected | Observed | Verdict |
|---|---|---|---|
| git fetch origin exo exit | 0 | 0 | MATCH |
| Branch | exo | exo | MATCH |
| HEAD | e334234c2761bbe49d136b9f175b6b78e14b6fc5 | e334234c2761bbe49d136b9f175b6b78e14b6fc5 | MATCH |
| origin/exo | = HEAD | e334234c2761bbe49d136b9f175b6b78e14b6fc5 | MATCH |
| ls-remote exo | = HEAD | e334234c2761bbe49d136b9f175b6b78e14b6fc5 refs/heads/exo | MATCH |
| HEAD parent / delta base | bd6e4471250c2527cd42304d9e3e3e07a67adad1 | bd6e4471250c2527cd42304d9e3e3e07a67adad1 | MATCH |
| HEAD subject | demo99: THE PALE (monster stream) — build, unit 1853/0 | same | MATCH |
| Base subject | demo98: stamp NF_SHIP_EE:1522 | same | MATCH |
| Tracked-dirty count | 0 (expected clean) | 0 | MATCH |
| REBASE-NEEDED total (top-level *.md) | 0 | 0 | MATCH |
| demo99 index.html size | 6,276,820 | 6,276,820 | MATCH |
| demo99 index.html sha256 | 866058b34e892f8b17316612aeae51d07567ca5b2f6c10b6310f3b83a60957e3 | same | MATCH |
| Valued NF_SHIP_EE:1522 count | exactly 1 | 1 | MATCH |
| Delta files changed | — (recorded) | 1228 | recorded |
| Delta insertions / deletions | — | 1,961,147 / 0 | recorded |
| Files outside builds/demo99/ | 0 | 0 | MATCH |

## 1. Repo / exo head

- `git fetch origin exo` — exit 0.
- Current branch: `exo`
- HEAD: `e334234c2761bbe49d136b9f175b6b78e14b6fc5` — MATCH expected feature commit.
  - Subject: `demo99: THE PALE (monster stream) — build, unit 1853/0`
- `origin/exo`: `e334234c2761bbe49d136b9f175b6b78e14b6fc5` (identical)
- `git ls-remote origin exo`: `e334234c2761bbe49d136b9f175b6b78e14b6fc5	refs/heads/exo` — identical.
- HEAD parent: `bd6e4471250c2527cd42304d9e3e3e07a67adad1` — MATCH expected delta base.
  - Parent subject: `demo98: stamp NF_SHIP_EE:1522`
- Recent log (hub):
  - `e334234 demo99: THE PALE (monster stream) — build, unit 1853/0`
  - `bd6e447 demo98: stamp NF_SHIP_EE:1522`
  - `8226b6f demo98: THE REACH (monster stream) — build, unit 1814/0`
  - `97d43ad demo97: stamp NF_SHIP_EE:1513`
  - `fc375ad demo97: THE BLOOM (monster stream) — build, unit 1775/0`
  - `8d9d5c8 demo96: stamp NF_SHIP_EE:1504`
  - `2534bfe demo96: THE WITHE (monster stream) — build, unit 1736/0`
  - `22f0e0a demo95: stamp NF_SHIP_EE:1494`

## 2. REBASE-NEEDED count

Top-level `*.md` in `~/nf-repo` (5 files), `grep -c "REBASE-NEEDED"`:

| File | Count |
|---|---|
| BUILD-QUEUE.md | 0 |
| JOY-BANTER-DRAFT-EMISE.md | 0 |
| JOY-BANTER.md | 0 |
| MR-ENTRY.md | 0 |
| README.md | 0 |
| **Total** | **0** |

- `grep -n` returned no lines (grep exit 1 = no matches). MATCH.

## 3. Tracked-dirty

- Tracked-dirty (`git status --porcelain --untracked-files=no | wc -l`): **0** — MATCH.
- Untracked count: 5 — `builds/demo28/`, `builds/demo74/`, `builds/demo75/`, `builds/demo76/`, `hub-verify-ee1080-readonly.sh` (pre-existing, same as prior ticks; not counted as tracked-dirty).

## 4. builds/demo99/index.html

- sha256: `866058b34e892f8b17316612aeae51d07567ca5b2f6c10b6310f3b83a60957e3` — MATCH.
- Byte size: `6276820` — MATCH expected 6,276,820.
- NF_SHIP_EE:
  - Valued token `NF_SHIP_EE:1522`: **exactly 1** — MATCH.
    - Line 65235: `const NF_SHIP_EE = "NF_SHIP_EE:1522";`
    - `grep -o "NF_SHIP_EE:[0-9]*" | sort | uniq -c` = `1 NF_SHIP_EE:1522` — no other valued stamp.
  - Raw substring `NF_SHIP_EE`: **4** occurrences (variable definition + valued string + `.split` reference line 65236 + template string line 77505) — the normal pattern, same as demo98; not extra stamps. Named plainly, not smoothed.

## 5. Delta footprint — bd6e447..e334234

- Feature commit: `e334234c2761bbe49d136b9f175b6b78e14b6fc5`
- Delta base: `bd6e4471250c2527cd42304d9e3e3e07a67adad1` (HEAD parent, MATCH)
- `git diff --shortstat`: **1228 files changed, 1961147 insertions(+), 0 deletions**
  - `git diff --numstat` totals agree: files=1228, insertions=1961147, deletions=0.
- Files outside `builds/demo99/`: **0** — outside list `(none)`. MATCH.
- Of 1228 files, **1161** are under `builds/demo99/assets/`.
- Whole-new-tree delta: demo99 added as a new tree against the demo98-stamp parent, so every demo99 file appears as a new file.
- Key files present (count=1 each): `builds/demo99/world.js`, `game3.js`, `test3.mjs`, `index.html`, `lite.html`, `_built_module3.mjs`.
- Hand-edited files numstat (insertions, all new-file):
  - `builds/demo99/world.js`: 4867 lines
  - `builds/demo99/game3.js`: 13367 lines
  - `builds/demo99/test3.mjs`: 11626 lines
  - `builds/demo99/index.html`: 78583 lines
  - Hand-edited vs regenerated split is not derivable from this commit alone (entire tree is new in the diff); per BUILD record EE 1525 the hand-edits were world.js/game3.js/test3.mjs, regenerated were index.html/lite.html/_built_module3.mjs/assets — consistent with, but not confirmed by, this git evidence alone.
- PALE presence spot-check (hub grep): `pale` count 44 in world.js; lines confirm Halycon-only rising (`realmId === "halycon" && paleRises(...) ? "pale"`, line 1373-1374), hp `kind === "pale" ? 2` (line 2372), role `kind === "pale" ? "hunter"` (line 2387), visibility `if (m.kind === "pale") return m.phase !== 2` (line 2432), `paleRises` function at line 3486 — consistent with the design summary in the brief (kind pale, Halycon only, hp 2, hunter, visibility phase≠2). Full design-parameter audit was the DESIGN/BUILD/TEST ticks' scope, not re-audited here beyond this presence check.

## 6. Earlier-queued merge requests / stack

- From DEV-LOOP-LOG.md (local): EE 1522 CONSUMER shipped THE REACH (stamp bd6e447) and closed its MR; EE 1523 HARVEST recorded "no MR pending"; EE 1526–1527 TEST for THE PALE recorded "no merge request is pending yet" and named MERGE-READY as next tick, with THE PALE's MR being its own for the next consumer window. **No earlier-queued MR is ahead of THE PALE.**
- Hub-side consistent: REBASE-NEEDED total 0 (§2).

## 7. Current EE (hub-side)

Formula: `EE = floor((now_unix − 1795327200)/420)+1`

- First hub sample: unix = 1795968536, date `2026-11-29T10:08:56-06:00` → **EE 1527**
- Last hub sample: unix = 1795968540 → **EE 1528**
- The verification straddled the EE 1527→1528 boundary (4 seconds apart); directory/tick name EE 1528 matches the final sample.

## Verdict

**MERGE-READY — stack rebase is a NO-OP for THE PALE. Bytes moved: 0.**

- Feature commit `e334234c2761bbe49d136b9f175b6b78e14b6fc5` IS the current exo head: HEAD == origin/exo == ls-remote exo, all identical, after clean fetch (exit 0).
- REBASE-NEEDED total = 0, tracked tree clean (0), no earlier-queued MR ahead (§6).
- Therefore rebasing onto the stack moves **0 bytes**; per the MERGE-READY rule tests are NOT re-run — standing test evidence stands: unit 1853 passed / 0 failed; Jenkins nova-fox-e2e #105 SUCCESS 265/0, no new failure names (from EE 1526–1527 TEST record, not re-run this tick).
- All expected values MATCHED. No mismatches found.
- Named plainly: raw `NF_SHIP_EE` substring count is 4, not 1 — "exactly 1" holds for the valued token `NF_SHIP_EE:1522` (§4).

## MERGE REQUEST (full data — producer WAITS for the consumer)

- Item: **THE PALE** (monster stream)
- Tree: **demo99** (`builds/demo99/`)
- Feature commit: `e334234c2761bbe49d136b9f175b6b78e14b6fc5` — "demo99: THE PALE (monster stream) — build, unit 1853/0"
- Delta base: `bd6e4471250c2527cd42304d9e3e3e07a67adad1` — "demo98: stamp NF_SHIP_EE:1522" (HEAD parent)
- Delta footprint (intent-to-ship broadcast): **1228 files changed, 1,961,147 insertions, 0 deletions; 0 files outside `builds/demo99/`; 1161 files under `builds/demo99/assets/`**
  - Hand-edited (per BUILD record, not derivable from commit alone): `builds/demo99/world.js` (4867 lines in tree), `builds/demo99/game3.js` (13367), `builds/demo99/test3.mjs` (11626)
  - Regenerated (per BUILD record): `builds/demo99/index.html`, `lite.html`, `_built_module3.mjs`, `assets/…`
  - demo99 index.html: 6,276,820 bytes, sha256 `866058b34e892f8b17316612aeae51d07567ca5b2f6c10b6310f3b83a60957e3`, valued stamp `NF_SHIP_EE:1522` exactly once (producer tree, unstamped for demo99)
- Test evidence (standing, from TEST tick EE 1526–1527; not re-run — rebase moved 0 bytes):
  - Unit: **1853 passed / 0 failed**
  - Jenkins e2e: job **nova-fox-e2e #105**, SUCCESS, **265 passed / 0 failed**, no new failure names
- Stack rebase: NO-OP (feature is exo head, no earlier-queued MR, 0 bytes moved)
- Producer status: WAITS for the consumer merge window. No staging, no stamp, no push performed by this producer tick.
