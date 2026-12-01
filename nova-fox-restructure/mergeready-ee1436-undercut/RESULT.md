# MERGE-READY recon — THE UNDERCUT (monster stream, demo85) — EE 1436 tick

Read-only hub-side recon on aletheia-core (`~/nf-repo`, branch `exo`), via
fleet-ssh.sh + scp'd scripts (hub-*.sh in this dir). No edits, commits, pushes,
rebases, stamps, staging, Jenkins triggers, or test runs this tick.
Evidence: recon.out (git state), fgame.out (branches/worktrees/MRs),
footprint.out (undercut footprint + hashes), clean.out (per-tree blob-compare
footprints + MR-ENTRY/BUILD-QUEUE reads).

## 1. Exo head state — the feature IS the head

- HEAD == origin/exo == `git ls-remote origin exo` ==
  **d941342774b2769d79ab49fb76e247370370e5e8**
  ("demo85: THE UNDERCUT (monster stream) — build, unit 1446/0").
- Tracked dirty: **0**. (Untracked, pre-existing, not tracked state:
  builds/demo28/, builds/demo74/, builds/demo75/, builds/demo76/,
  hub-verify-ee1080-readonly.sh — 5 entries.)
- `git log --oneline d941342..HEAD`: **empty (0 commits)** — there are NO
  intervening commits since the feature commit, so nothing intervening touches
  builds/demo85/ or world.js/game3.js/test3.mjs in any tree.
- Recent lineage: d941342 → d115c74 (demo82 stamp NF_SHIP_EE:1427) → 2089be0
  (cadence EE 1420) → c8e7068 (crossHome) …

## 2. Ancestor status

- `git merge-base --is-ancestor d941342 HEAD` → exit 0, and
  **d941342 == HEAD** (yes). The undercut feature was already pushed to exo at
  its BUILD tick (EE 1430–1432); it is not a side branch awaiting landing.

## 3. REBASE-NEEDED

- Grep count in ~/nf-repo top-level *.md (BUILD-QUEUE.md,
  JOY-BANTER-DRAFT-EMISE.md, JOY-BANTER.md, MR-ENTRY.md, README.md):
  **0 in every file, total 0**. No REBASE-NEEDED flag is open.
- Note: the top-level MR-ENTRY.md / BUILD-QUEUE.md on the hub are older
  records (MR-ENTRY.md is the EE 1351 X-factor MR; F-GAME mentions there are
  F-GAME-17..24 era). They contain **no** F-GAME-50/51/52 entries — those MRs
  live in the local DEV-LOOP-LOG (EE 1421/1424/1426, F51 amended EE 1429) and
  on their hub branches/worktrees, verified below.

## 4. Earlier-queued chat MRs F-GAME-50/51/52 — ALL STILL PENDING (none landed)

None of their commits is an ancestor of the current exo HEAD
(`merge-base --is-ancestor` exit 1 for every commit checked, against both
HEAD and origin/exo). All three are based on the old head
2089be077a71bffba59e3764180f9eddbf68b1ea — i.e. they predate both the
d115c74 EE 1427 stamp and the undercut commit.

### F-GAME-50 — purge "The Barrow" (MR at EE 1421)
- Branch: **purge-barrow-name**; worktree **~/nf-hallname** (at e198dd7).
- Commit: **e198dd71cf2f4be68a9b522068e8dfff53575f52** — pushed;
  `ls-remote origin purge-barrow-name` == e198dd7.
- Ancestor of HEAD: **NO → PENDING**.
- Delta footprint (blob-compare demo83 vs demo82 at that commit, clean.out —
  matches the EE 1421 log record exactly): **7 files** — speedrun.js,
  game3.js, page3.html, test3.mjs, PLAN.md + regenerated index.html,
  _built_module3.mjs. (Raw `git show --stat` for the commit is whole-tree —
  demo83 is a new tree in that commit — so the demo-vs-demo compare is the
  meaningful footprint.)

### F-GAME-52 — portal routing fix (MR at EE 1424)
- Branch: **portal-routing-f52**; worktree **~/nf-portal52** (at 7825b2c).
- Commits: **ab70eebd325cc0c1fe08362a29adf1f055eac494** (routing fix) +
  **7825b2c6468176ed674fc941e2f00967b0f98941** (rise guard), tip 7825b2c.
- **NOT pushed**: `git ls-remote origin portal-routing-f52` is empty and
  there is no origin/portal-routing-f52 ref. The branch exists only on the
  hub — the consumer must land it from the local branch/worktree; it cannot
  be fetched from origin. (Flagged, not a defect this tick.)
- Ancestor of HEAD: **NO (both commits) → PENDING**.
- Delta footprint (blob-compare demo83 vs demo82 at tip, clean.out — matches
  the EE 1424 log record): **9 files** — world.js, game3.js, test3.mjs +
  regenerated index.html, lite.html, _built_module3.mjs,
  assets/1414/manifest.json, assets/1414/nova-fox.phext,
  assets/1414/nova-fox.phext.gz.

### F-GAME-51 — acceleration-controlled monster motion (MR at EE 1426, amended EE 1429)
- Branch: **accel-motion**; worktree **~/nf-accel** (at e1bd2d5).
- Commits: stack parent **c1ad58d** (unmodified cherry-pick of F-GAME-50's
  e198dd7) → feature **62fc391acf53a5e9e689f48dfa8124b4d7d5d18e** →
  EE 1429 ceiling amendment **e1bd2d5ffd386e9807f57060685879be89829fbb**
  (branch tip). Pushed; `ls-remote origin accel-motion` == e1bd2d5.
- Ancestor of HEAD: **NO (all three commits) → PENDING**.
- Delta footprint (blob-compare demo84 vs demo83 at tip, clean.out): **5
  files** — world.js, game3.js, test3.mjs + regenerated index.html,
  _built_module3.mjs. (EE 1426 record: same set; the EE 1429 amendment alone
  is world.js, test3.mjs + index.html, _built_module3.mjs.) Its delta is
  defined **against demo83**, i.e. it already stacks on F-GAME-50's content —
  log order for landing is F-50 → F-52 → F-51 per the MR records, with F-51's
  own stack parent carrying F-50.

## 5. THE UNDERCUT delta footprint — VERIFIED, with one addition to prior records

- Commit d941342 vs delta base d115c74: **750 files, all under
  builds/demo85/, 0 outside** (the new tree).
- Blob-compare demo82 vs demo85 **within** commit d941342 (footprint.out):
  exactly **9 files differ**:
  - Feature delta proper: **world.js, game3.js, test3.mjs** ✓ (as recorded).
  - Regenerated: **index.html, lite.html, _built_module3.mjs** ✓ (as recorded).
  - **Also regenerated (not in the prior record's list):**
    **assets/1427/manifest.json, assets/1427/nova-fox.phext,
    assets/1427/nova-fox.phext.gz** — the build3 bundle outputs under the
    EE 1427 asset dir, carrying the same regenerated content. Harmless, but
    the MR footprint should name all 9.
  - Everything else byte-identical (e.g. page3.html, build3.py same blob).
- builds/demo85/index.html sha256 (worktree AND git blob, identical):
  **a46482dcab148d58296dc2fe2dc787186d8b965e96e2cffaf0d5c9169bb99a46** ✓
  matches the expected value.
- NF_SHIP_EE in demo85/index.html: **exactly 1 × NF_SHIP_EE:1427** ✓
  (inherited stamp only — producer tree, unstamped, correct).

## 6. Overlap / stacking analysis

Filename-level overlap with THE UNDERCUT's footprint (world.js / game3.js /
test3.mjs + regenerated outputs):

| MR | world.js | game3.js | test3.mjs | Tree |
|---|---|---|---|---|
| F-GAME-50 | – | ✓ | ✓ | demo83 |
| F-GAME-52 | ✓ | ✓ | ✓ | demo83 |
| F-GAME-51 | ✓ | ✓ | ✓ | demo84 (vs demo83) |

- The MRs live in **different trees** (demo83/demo84) from the undercut
  (demo85), so there is no tree-level collision today: no shared working
  files, nothing to rebase in the producer sense.
- But the overlap **is file-level for the consumer**: when the consumer
  lands these deltas, they must be applied to the corresponding
  world.js/game3.js/test3.mjs of a tree built on the current head (the
  demo85 lineage), and regenerated outputs rebuilt — the three F-GAME
  deltas and the undercut delta all modify the same three source files.
  Per the log records the regions are largely disjoint (F-50: naming text;
  F-52: REALMS/chordTarget/doCross; F-51: monster movement — and F-51's
  record states its regions are disjoint from F-52's; the undercut adds a
  monster kind: rises table, fight tables, mesh/intro entries), but only
  the consumer's composed-tree unit run can prove the composition.

## 7. Would a rebase of the undercut onto HEAD + earlier MR deltas move any feature byte?

**No — for the undercut itself, there is nothing to rebase.**

- The undercut feature commit d941342 **is** the current exo HEAD (fetched
  and read back this tick). Rebasing it onto HEAD is a no-op: zero
  intervening commits, zero bytes moved, so its tests stand as recorded at
  the TEST tick (unit 1446/0 hub-side; Jenkins nova-fox-e2e #81 265/0 —
  from DEV-LOOP-LOG EE 1433–1435, not re-run in this read-only tick).
- The earlier-queued F-GAME-50/51/52 MRs are **not** part of the undercut's
  stack base and cannot be "stacked under" it without rewriting exo
  (they are side branches off 2089be0, behind HEAD). Stacking them is
  consumer work: land their deltas, in log order (F-50, F-52, F-51 — F-51
  already carrying F-50), onto the next tree built from the current head,
  and gate the composed tree. Any conflict from the shared
  world.js/game3.js/test3.mjs will surface there, not in a producer rebase
  of the undercut.
- **Conclusion for the MERGE-READY tick:** THE UNDERCUT is already at HEAD;
  its MERGE REQUEST can be recorded with delta base
  d115c749dc85e56f16daef5686350e7c5c9846c1, feature commit d941342, the
  9-file demo82→demo85 footprint above, and no rebase / no test re-run
  owed. The three chat MRs remain pending ahead of the consumer window,
  untouched by this item.

## Evidence files (this dir)
recon.out, fgame.out, footprint.out, clean.out; hub-recon.sh, hub-fgame.sh,
hub-footprint.sh, hub-clean.sh, run.sh (the exact scripts run on the hub).
