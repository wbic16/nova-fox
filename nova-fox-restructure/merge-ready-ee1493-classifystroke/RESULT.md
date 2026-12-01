# MERGE-READY — classifyStroke closing-segment seam fix (engine stream), tree demo95

Tick: EE 1493 (coordinator label). Hub-side observation: 2026-11-29T06:02:08-06:00, unix 1795953728, EE computed hub-side = 1492 (formula floor((1795953728 − 1795327200)/420)+1). Evidence: verify.out in this directory (run.sh + hub-verify.sh, scp/ssh via hatch-egress-proxy to wbic16@100.88.154.1, ~/nf-repo).

## Hub state (after `git fetch origin exo`, fetch_exit=0)
- branch: exo
- HEAD: f4afc5951f2bc48752dacc995a801d423e654f30
- origin/exo: f4afc5951f2bc48752dacc995a801d423e654f30
- git ls-remote origin exo: f4afc5951f2bc48752dacc995a801d423e654f30 refs/heads/exo
- Expected HEAD f4afc5951f2bc48752dacc995a801d423e654f30 — MATCH on all three surfaces.
- git log --oneline -5:
  - f4afc59 demo95: classifyStroke closing-segment seam fix (engine stream) — build, unit 1697/0
  - b658c76 demo94: stamp NF_SHIP_EE:1487
  - 07965ff demo94: remove build/unit logs swept into the build commit (precedent trees carry no logs)
  - 1593c00 demo94: THE THICKET (monster stream) — build, unit 1683/0
  - bbd9f32 demo93: stamp NF_SHIP_EE:1477
- Tracked dirty count (git status --porcelain --untracked-files=no | wc -l): 0

## REBASE-NEEDED check
- grep -c "REBASE-NEEDED" across all top-level *.md in ~/nf-repo (BUILD-QUEUE.md, JOY-BANTER-DRAFT-EMISE.md, JOY-BANTER.md, MR-ENTRY.md, README.md): 0 in each; total = 0. No flag on this or any waiting feature.

## Delta footprint — b658c761656a4a56e5546e9dc10b6938c31a7686..f4afc5951f2bc48752dacc995a801d423e654f30
- git diff --shortstat: 1016 files changed, 1642639 insertions(+)
- Files outside builds/demo95/: 0 (expected 0 — MATCH)
- Full name-only list and --stat are in verify.out.
- Non-asset hand-edited files present as expected:
  - builds/demo95/game3.js (13268 insertions in stat)
  - builds/demo95/test3.mjs (10726)
  - builds/demo95/cdp_test3.mjs (2557)
- Regenerated files present as expected:
  - builds/demo95/index.html (78430), builds/demo95/lite.html (233), builds/demo95/_built_module3.mjs (77224)
- builds/demo95/assets/1487/: 53 files in the delta (name-only count).
- Remainder of the 1016 files is the rest of the new demo95 tree carried in by the single build commit (the delta base b658c76 is the demo94 stamp commit, so the whole new tree appears as additions).

## Producer tree stamp check — builds/demo95/index.html
- sha256: 1fda39a6e93aa2d718ed7ced410845eb418497bf33fd372f393c987868d9d765 — MATCHES expected
- size: 6263786 — MATCHES expected
- NF_SHIP_EE:1487 occurrences: exactly 1 (only stamp present) — producer tree, unstamped for demo95, as expected.

## Key questions
1. Is feature commit f4afc59 exactly the current exo head, making the stack rebase a NO-OP?
   YES. HEAD == origin/exo == ls-remote == f4afc5951f2bc48752dacc995a801d423e654f30, the feature commit itself is the head, its parent is the delta base b658c76, and no earlier merge request is queued ahead of this item (REBASE-NEEDED total 0; no pending MR ahead in the stack). Rebasing onto the stack (current head + zero earlier deltas) changes nothing.
2. Did the rebase move 0 bytes of the feature, so the EE 1492 test evidence stands without re-running tests?
   YES — 0 bytes moved (no rebase performed or needed; tree untouched, tracked dirty 0, index sha256 unchanged). The EE 1492 test evidence stands as-is: unit 1697/0, Jenkins nova-fox-e2e #96 SUCCESS 265/0. No unit tests or Jenkins were run in this tick, per instructions.

## Verdict
MERGE-READY confirmed as a no-op stack rebase. Producer work complete; the item WAITS for the consumer merge window. Nothing was built, tested, stamped, staged, merged, or pushed in this tick. DEV-LOOP-LOG.md not edited (coordinator records the merge request).
