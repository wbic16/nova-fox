# MERGE-READY — THE WITHE (monster stream), tree demo96

Tick: EE 1500 (coordinator label). Hub-side observation: 2026-11-29T06:52:19-06:00, unix 1795956739, EE computed hub-side = 1499 (formula floor((1795956739 − 1795327200)/420)+1). Evidence: verify.out in this directory (run.sh + hub-verify.sh, scp/ssh via hatch-egress-proxy to wbic16@100.88.154.1, ~/nf-repo). Read-only verification only — nothing built, tested, stamped, staged, merged, or pushed in this tick; DEV-LOOP-LOG.md not edited.

## Hub state (after `git fetch origin exo`, fetch_exit=0)
- branch: exo
- HEAD: 2534bfef98af0fa06649786043af8390b479f1fe
- origin/exo: 2534bfef98af0fa06649786043af8390b479f1fe
- git ls-remote origin exo: 2534bfef98af0fa06649786043af8390b479f1fe refs/heads/exo
- Expected HEAD (feature commit) 2534bfef98af0fa06649786043af8390b479f1fe — MATCH on all three surfaces.
- HEAD parent: 22f0e0ac5a1eb22bbf8cf9b61c479067d8c43461 — MATCHES expected delta base (EE 1494 stamp, demo95 lineage).
- git log --oneline -5:
  - 2534bfe demo96: THE WITHE (monster stream) — build, unit 1736/0
  - 22f0e0a demo95: stamp NF_SHIP_EE:1494
  - f4afc59 demo95: classifyStroke closing-segment seam fix (engine stream) — build, unit 1697/0
  - b658c76 demo94: stamp NF_SHIP_EE:1487
  - 07965ff demo94: remove build/unit logs swept into the build commit (precedent trees carry no logs)
- Tracked dirty count (git status --porcelain --untracked-files=no | wc -l): 0

## REBASE-NEEDED check
- grep -c "REBASE-NEEDED" across all top-level *.md in ~/nf-repo (BUILD-QUEUE.md, JOY-BANTER-DRAFT-EMISE.md, JOY-BANTER.md, MR-ENTRY.md, README.md): 0 in each; total = 0. No flag on this or any waiting feature.

## Delta footprint — 22f0e0ac5a1eb22bbf8cf9b61c479067d8c43461..2534bfef98af0fa06649786043af8390b479f1fe
- git diff --shortstat: 1069 files changed, 1722203 insertions(+)
- Total files: 1069 — MATCHES expected 1069 (one commit, per BUILD EE 1498 record).
- Files outside builds/demo96/: 0 — MATCHES expected 0; outside list: (none).
- Full name-only list and --stat are in verify.out.
- Hand-edited files present as expected (count 1 each in delta):
  - builds/demo96/world.js (4826 insertions in stat)
  - builds/demo96/game3.js (13292)
  - builds/demo96/test3.mjs (10950)
- Regenerated files present as expected (count 1 each in delta):
  - builds/demo96/index.html (78467), builds/demo96/lite.html (233), builds/demo96/_built_module3.mjs (77261)
- builds/demo96/assets/: 1002 files in the delta (name-only count).
- Remainder of the 1069 files is the rest of the new demo96 tree carried in by the single build commit (the delta base 22f0e0a is the demo95 stamp commit, so the whole new tree appears as additions).

## Producer tree stamp check — builds/demo96/index.html
- sha256: 09fd4595155197a08b4731da5a198eed8b2a5af1ed904a8447085f387c908e46 — MATCHES expected
- size: 6266989 — MATCHES expected
- NF_SHIP_EE:1494 occurrences: exactly 1; stamp_all / stamp_all_unique show NF_SHIP_EE:1494 as the only stamp present — MATCHES expected (producer tree carrying the demo95 lineage stamp 1494, unstamped for demo96).

## Key questions
1. Is feature commit 2534bfe exactly the current exo head, making the stack rebase a NO-OP (no earlier MR queued)?
   YES. HEAD == origin/exo == ls-remote == 2534bfef98af0fa06649786043af8390b479f1fe, the feature commit itself is the head, its parent is the delta base 22f0e0a, and no earlier merge request is queued ahead of this item (REBASE-NEEDED total 0; no pending MR ahead in the stack). Rebasing onto the stack (current head + zero earlier deltas) changes nothing.
2. Did the rebase move 0 bytes, so the EE 1499 test evidence stands without re-running?
   YES — 0 bytes moved (no rebase performed or needed; tree untouched, tracked dirty 0, index sha256 unchanged). The EE 1499 test evidence stands as-is: unit 1736/0, Jenkins nova-fox-e2e #98 SUCCESS 265/0. No unit tests or Jenkins were run in this tick, per instructions.

## Verdict
MERGE-READY confirmed as a no-op stack rebase. All expected values MATCH — no mismatches. Producer work complete; the item WAITS for the consumer merge window. Nothing was built, tested, stamped, staged, merged, or pushed in this tick. DEV-LOOP-LOG.md not edited (coordinator records the merge request).
