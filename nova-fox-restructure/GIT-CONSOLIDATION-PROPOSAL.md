# Nova Fox — Git Consolidation Proposal (EE 1632)

**Status: PROPOSAL ONLY. No history has been rewritten, nothing deleted.**
History replacement happens only on Will's explicit per-case direction
(standing fork discipline). This document prices the options so the
direction, if given, is given with the blast radius in numbers.

Trigger (Will, main chat EE ~1636): "nova-fox should not be abusing git
like that — consolidate the checkins and stop shipping tons of duplicate
content to different filenames." The forward fix (stop the pattern) has
already landed as producer branch `ee1631-git-snapshot-discipline`
@ `9ed5ac1` with GATE-RULES rule 6 — see DEV-LOOP-LOG EE 1631–1632.
This proposal covers only the ~4 GB already on exo.

## What is actually in the repo (measured EE 1631–1632, hub clone ~/nf-repo, origin/exo @ a55d61d)

| Measure | Value |
|---|---|
| exo HEAD tree size | **11,435,815,795 B (11.44 GB)**, ~48–51K files |
| builds/ share of HEAD | 11,317,068,314 B (**98.9%**) |
| Per-EE snapshot files at HEAD — `nova-fox.phext` | 792 files · **1,564,626,081 B** |
| Per-EE snapshot files at HEAD — `nova-fox.phext.gz` | 792 files · 355,257,090 B |
| Per-EE snapshot files at HEAD — music/voice/film/manifest | 40,708 files · **7,651,751,156 B** |
| **All per-EE snapshot content at HEAD** | **42,292 files · ≈9.57 GB (83.7% of HEAD)** |
| Same-content tree copies at HEAD — index.html | 109 files · 676,317,393 B |
| Same-content tree copies at HEAD — _built_module3.mjs | 107 files · 668,094,696 B |
| Unique blobs, ALL refs (the object store's real content) | 2,316 blobs · **3,163,382,900 B** |
| Unique blobs under snapshot paths, all refs | 278 blobs · **197,052,967 B (6.2% of unique content)** |
| — of which the game phext alone | 80 blobs · 158,488,694 B |
| Commits on exo | 206 |
| Branches | 55 on origin · 132 local in ~/nf-repo |
| Hub worktrees/clones of this repo | **16** (nf-repo, nf-cadence-wt, nf-ee1522, nf-wt-fgame98, 12× nf-a2-*) + nf-ship-* staging dirs (not repos) |
| Hub clone .git | 1.9 GB (1.51 GiB loose objects) |
| Repo size as reported with the directive (GitHub side) | ~4 GB (not independently re-measured this pass) |
| Meter evidence (as reported) | 168,219,051 of today's 168,239,403 phext net lines (99.99%) are wbic16/nova-fox; each demo commit added ~2.16–2.32M duplicated lines; PR #9/#10 re-counted +23.7M lines each; PR #10's diff carried 314 accumulated snapshot files |

**The shape of the disease, precisely:** every per-EE snapshot file is
*byte-identical* across all ~110 demo trees (git stores it once — hence
only 197 MB of unique snapshot content), but it is *re-added under a new
path* by every demo commit (`builds/demoNNN/assets/<EE>/…`), so every
diff, checkout, PR, and line-meter sees it again at full size. The costs
are therefore: (1) an 11.44 GB checkout on every clone/worktree;
(2) diffs and PRs drowned in duplicate files (a producer branch carries
1,573–4,719 snapshot adds against a delta of ~100 real files);
(3) the meter's line counts. The object-store cost is real but small
(6.2%) — any option promising a dramatic *pack* shrink from snapshot
removal alone is overselling, and the options below are priced
accordingly.

## Option A — Leave history; forward fix only (+ optional A2)

**A (already in flight):** LEG 1 / GATE-RULES rule 6 stops all new
snapshot commits. History untouched.

**A2 (one consumer commit, needs Will's go — it deletes 42,292 tracked
files from the HEAD tree):** `git rm -r` every `builds/*/assets/<EE>/`
dir on exo, in one commit on top of current HEAD.

- Resulting size: HEAD tree 11.44 GB → **≈1.86 GB**; every fresh
  checkout/worktree sheds 9.57 GB. History and pack unchanged
  (GitHub side stays ~4 GB); meter noise going forward already zero
  under A.
- What breaks: nothing that reads the files — build3.py regenerates
  them, staging copies from disk (proven EE 1632: a staged site carried
  hash-verified phext bytes git never held). One honest cost: checking
  out an *old* tree for repro/e2e yields a tree without its assets
  until a build regenerates them (one `build3.py --lite` run).
- Open branches / consumer stack: untouched. Producer branches based
  pre-A2 still carry snapshot adds; rule 6 already instructs the
  consumer to exclude `assets/[0-9]+/` at land (fgame98's demo140 is
  the live case). PRs #9/#10 are merged — unaffected. Cadence worktree,
  hub clones: a normal fetch/pull; no re-make.
- Recovery: total. The files remain in history at every pre-A2 commit;
  any path restores with one `git checkout <pre-A2> -- <path>` or a
  rebuild.
- Cost: ~1 consumer window (the deletion commit + the standard gates).

## Option B — filter-repo rewrite removing snapshot paths from all history

`git filter-repo --path-glob 'builds/*/assets/[0-9]/*' --invert-paths`
across all refs, force-push to exo (force-push only under Will's
explicit direction for this case).

- Resulting size: object store −197 MB of unique content → GitHub side
  ~4 GB → **~3.8 GB (est.)**. Because the paths are removed from ALL
  history including the tip, HEAD tree → ≈1.86 GB, the same tree effect
  as A2. B's *additional* effect over A2 is only the −197 MB of
  historical object content and the removal of snapshot files from
  every historical tree.
- What breaks: **every SHA in the repo.** All 16 hub worktrees/clones
  must be re-made (their object stores hold the old history); all 55
  origin branches are rewritten; the consumer's standing stack
  (fgame98 MR, portal rebase, dual-loader branch, this discipline
  branch if unlanded) must be re-created by re-applying small deltas
  onto the new history; any PR still open against exo must be
  re-created; cadence records and DEV-LOOP-LOG cite SHAs throughout
  (8bf735e, 4cb8b3a, a55d61d…) that would dangle — the written record
  keeps pointing at a history that no longer exists on the remote.
- Recovery: a pre-rewrite mirror (hub-side mirror clone + the old
  history preserved under a backup repo name) keeps every old SHA
  resolvable — in the mirror, not in wbic16/nova-fox.
- Cost: the rewrite itself is minutes of compute. The real cost is
  coordination: 16 worktree re-makes + stack re-application + record
  drift, est. **6–10 EE** plus per-node clone chores on the ranch.
- Verdict input: ~5% pack shrink and historical-tree hygiene, bought
  with a full-history identity break. Poor value on its own numbers.

## Option C — Fresh repo, single squashed import; old repo archived

Create the successor repo with ONE import commit, and rename the
current repo to an archive (read-only). Two variants:

- **C1 — full-lineage import:** import = current exo HEAD tree with
  snapshot dirs excluded (A2 applied at import). Tree ≈1.86 GB; repo
  starts at ≈1.9 GB and grows only by real deltas.
- **C2 — current-tree-only import:** import = root sources + the
  current demo tree only (older demo trees stay behind in the
  archive, which remains the lineage of record). Tree ≈100 MB class;
  repo starts near **~0.1 GB** — the only option that shrinks the
  repository by an order of magnitude.

- What breaks: repo identity — every reference to wbic16/nova-fox in
  docs, skills, cadence records, DEV-LOOP-LOG, and the hub scripts
  must be re-pointed (a finite, greppable set); all clones re-made
  (same chore as B); open PRs stay behind in the archive (the
  trackdown set is already dispositioned close-as-superseded, so
  little of value is stranded); in-flight deltas re-apply as patches
  (small: fgame98 ≈ 3 source files + regenerated outputs; dual-loader
  = 4 files; the discipline branch = 4 root files + a tree).
  The consumer stack restarts clean on the new repo — mid-flight, that
  is arguably a benefit, not a cost.
- Recovery: the strongest of the three — the old repo is untouched,
  archived whole; every SHA, PR, and tree remains exactly as it was,
  under the archive name. The import commit cites its source SHA.
- Cost: import is one command; re-pointing + clone re-makes est.
  **4–8 EE**.

## Recommendation

**Adopt A now (landed as a producer branch, EE 1632) and A2 at the
next consumer window with Will's explicit go.** Together they remove
the disease's every symptom — no new duplicate checkins (rule 6 +
guard), a 1.86 GB checkout instead of 11.44 GB (A2), clean diffs and
meter counts — at the cost of one ordinary, fully recoverable commit,
with zero history risk.

**Hold B.** On its own measured numbers it buys ~197 MB of object
store and historical-tree hygiene at the price of every SHA, every
clone, and the written record's citations. If a rewrite is ever
ordered, C dominates it: same clone churn, stronger recovery, and a
repo that is actually smaller.

**Keep C (variant C2) in the drawer** as the standing answer if
clone/fetch weight or meter optics still bite after A2 — it can be
executed at any time from the archived lineage, and nothing in A/A2
forecloses it.

### Blast radius, one line each

- A: zero. A2: one commit; 42,292 files leave the HEAD tree; history,
  branches, PRs, clones all intact.
- B: 55 branches rewritten · 16 hub worktrees re-made · every external
  clone re-made · all SHA citations in cadence + DEV-LOOP-LOG dangle ·
  open PRs re-created · consumer stack re-based by hand.
- C: 16 hub worktrees re-made · repo references re-pointed · open PRs
  remain in the archive · consumer stack restarts clean · old repo
  fully preserved under its archive name.

*Measured EE 1631–1632 on aletheia-core (~/nf-repo, origin/exo
a55d61d). GitHub-side ~4 GB figure as reported with the directive, not
independently re-measured. No history was rewritten in the making of
this proposal.*
