# THE MOSS — MERGE-READY stack verification (EE 1613)

Producer stance only. Read-only hub-side verification on aletheia-core. No rebase performed (no-op — see §3), no commits, no pushes, no staging, no NF_SHIP_EE stamp, no awsbox contact, no Jenkins trigger, no merge to exo, no force-push. DEV-LOOP-LOG.md NOT edited by this worker — the coordinator records the log entry from the draft MR in §7.

Evidence: `hub-verify.sh` (hub script), `run.sh` (scp+ssh runner, fleet pattern via proxy to 100.88.154.1), `verify.out` (full raw output, runner exit 0).
Hub: aletheia-core (100.88.154.1, wbic16), repos `~/nf-repo` and producer worktree `~/nf-moss-ee1608`, remote `origin` = `git@github.com:wbic16/nova-fox.git`.
Measured at: 2026-11-29T20:06:11-06:00 to 20:06:26-06:00, unix 1796004371–1796004386, EE_NOW=1613 throughout.

## 1. Hub verification — ~/nf-repo (all exits 0 unless noted)

- `git fetch origin exo` — fetch_exit=0
- branch: `exo`
- HEAD: `e0d4a6702e30dc715cc02b3fa868ee9129982868`
- origin/exo: `e0d4a6702e30dc715cc02b3fa868ee9129982868`
- ls-remote origin exo: `e0d4a6702e30dc715cc02b3fa868ee9129982868 refs/heads/exo` (lsremote_exit=0)
- HEAD == origin/exo == ls-remote == expected delta base e0d4a67 — ALL MATCH. HEAD has NOT moved beyond e0d4a67.
- Top log: `e0d4a67 demo126: stamp NF_SHIP_EE:1603` / `3e0ccd0 demo126: consumer EE1600 land …` / `6e27118 demo124: stamp NF_SHIP_EE:1598`
- tracked-dirty: **0** (`git status --porcelain --untracked-files=no | wc -l`). Untracked only (pre-existing): `builds/demo28/`, `builds/demo74/`, `builds/demo75/`, `builds/demo76/`, `hub-verify-ee1080-readonly.sh`.

## 2. Hub verification — producer worktree ~/nf-moss-ee1608

- `git fetch origin exo` exit 0; `git fetch origin ee1608-moss` exit 0
- branch: `ee1608-moss`
- HEAD: `58215d2bea0c8df92a6dcf014c529081948ba3db` — MATCHES expected producer commit
- origin/exo (from producer): `e0d4a6702e30dc715cc02b3fa868ee9129982868`
- ls-remote origin ee1608-moss: `58215d2bea0c8df92a6dcf014c529081948ba3db refs/heads/ee1608-moss` (exit 0) — MATCHES local HEAD
- ls-remote origin exo (from producer): `e0d4a6702e30dc715cc02b3fa868ee9129982868` — MATCHES
- tracked-dirty: **0**; full `git status --porcelain` empty (worktree fully clean, no untracked entries shown)
- demo127 status (`git status --porcelain -- builds/demo127/`): empty

### demo127 tree verification (producer worktree)

- `builds/demo127` present
- index.html sha256: `69ffeeb7e6e27aec1cc11a5f554853d1eaa355f29a7eb83e56bf55dcd9aa57cc` — MATCHES expected
- index.html size: **6,488,951 bytes** — MATCHES expected
- NF_SHIP_EE: `NF_SHIP_EE:1603` exactly **once** (stamp_count_1603=1, stamp_total_valued=1, stamp_all shows only NF_SHIP_EE:1603) — MATCHES expected (inherited from delta base demo126; producer did not re-stamp)

## 3. REBASE-NEEDED check

- Grep in `~/nf-repo` top-level `*.md` (BUILD-QUEUE.md, JOY-BANTER-DRAFT-EMISE.md, JOY-BANTER.md, MR-ENTRY.md, README.md): no file matched, grep_files_exit=1, **rebase_total=0** — as expected.

## 4. Stack determination — NO-OP

- MOSS commit `58215d2bea0c8df92a6dcf014c529081948ba3db` exists in ~/nf-repo: `git cat-file -t` = `commit`, exit 0
- MOSS parent: `e0d4a6702e30dc715cc02b3fa868ee9129982868` (single parent, directly on delta base)
- MOSS log line: `58215d2 demo127: THE MOSS (monster stream) — build, unit 2164/0`
- merge-base(58215d2, HEAD) = `e0d4a6702e30dc715cc02b3fa868ee9129982868` — equals both the delta base and current HEAD
- head_equals_base: **YES**
- Intervening commits `58215d2..HEAD`: count **0**, log empty
- Commits `HEAD..58215d2`: count **1** (the MOSS feature commit itself)
- `git merge-base --is-ancestor e0d4a67 58215d2` exit 0 (yes); `--is-ancestor e0d4a67 HEAD` exit 0 (yes)

Earlier-queued MR deltas ahead of MOSS: **none**. Reasoning verified against hub state: exo HEAD is still exactly the delta base e0d4a67, so there is no intervening head commit to rebase onto, and per the coordinator's log reading the MRs recorded after the MOSS build (PRESENCE FIX, F-GAME-45, F-GAME-92) all queue BEHIND MOSS in log order — they are not part of MOSS's stack. F-GAME-92 explicitly stacked on top of MOSS, confirming MOSS is earlier. No discrepancy found between the coordinator's reasoning and actual hub state.

Queue-behind branches verified live via ls-remote (all exit 0), matching the short hashes in the brief:
- `ee1609-exosand-presence` @ `9db96123f9be3415cac45878e612af1f7be773e8` (brief: 9db9612) — note: this is a separate demo127 tree in a different worktree; not confused with the MOSS demo127 verified above in ~/nf-moss-ee1608
- `ee1611-fgame45-account` @ `9240f06b1d44d39492d31b7b2accdd43a6be2148` (brief: 9240f06)
- `ee1611-hum-bound` @ `55480d04ba067d5fe6228c5c4108ce4c15ac4175` (brief: 55480d0)

**Conclusion: the stack rebase is a NO-OP. No byte moves, so no test re-run is required and the EE 1611–1612 test evidence stands. No push was made (none needed).**

## 5. Delta footprint — demo127 vs demo126 (producer worktree, hub-side)

`diff -rq builds/demo126 builds/demo127`: **5 files differ, 0 only-in-demo126, 0 only-in-demo127** (diff_rq_count=5, differ=5). Exactly the expected set.

Per-file (size126 → size127, diff output lines, sha256):

| file | sizes (B) | identical | diff lines | sha256 demo126 → demo127 |
|---|---|---|---|---|
| world.js (hand-edited) | 271,201 → 272,857 | NO | 69 | 60c488f35589a678da1f767ff983c7fa31f2d0f5e61c3d5c46b09d31b3a34dcc → 2ab2d12664f29b56e37a5b7c1f249aab26bff3f46de3741e77ffff2ff89b40ba |
| game3.js (hand-edited) | 645,800 → 647,553 | NO | 50 | 00252e1c29a391e0a2d7e9b69752a9d998f312dd85d7ec86790c24102e1433c6 → c153ce4fa211251c243df6902104df1d039e9032f6f7fdd1f760cd2e2b707538 |
| test3.mjs (hand-edited) | 750,681 → 764,481 | NO | 256 | baa1edf02b691f384d2c0ed20d1a8ed5c3fe3373deaace7d5a867d0201db6a81 → 47df3f947420b9890d2f5801a1f46729886825ec01494491e8cc54540fbfe139 |
| build3.py | 26,844 → 26,844 | YES (byte-identical) | 0 | 874cfcc8457768e470e3afff7019ff78d8953c1bc849db2757b028850952ff3c → same |
| index.html (regenerated) | 6,485,549 → 6,488,951 | NO | 119 | fb663f85301f0ab593546279e68c04ca966962eb33b674a4abbc372f1fd77ecb → 69ffeeb7e6e27aec1cc11a5f554853d1eaa355f29a7eb83e56bf55dcd9aa57cc |
| _built_module3.mjs (regenerated) | 6,419,195 → 6,422,597 | NO | 119 | 87a2fe7079439392b6326edc6f13ee19478850446d37852dc13e8dbf453b32c0 → 615b78b3feae5f5f918a6b5a073658a1d29906ca77ae7a7b3c14a188c7c4d9cc |

This matches the BUILD entry expectation exactly: world.js, game3.js, test3.mjs hand-edited; build3.py byte-identical; index.html and _built_module3.mjs regenerated.

Note on commit stat: `git show --stat 58215d2` reports 1564 files changed / 2,445,929 insertions — that is the whole new demo127 tree as one commit relative to its parent (which did not contain demo127). The intent-to-ship footprint is the 5-file demo126→demo127 delta above; the remaining demo127 files are the carried-over demo126 tree.

## 6. Test evidence carried forward (EE 1611–1612, not re-run — no byte moved)

- Unit (hub-side, producer worktree demo127): **2164 passed / 0 failed**, exit 0, including 43 moss: checks
- Jenkins nova-fox-e2e **#124**: **SUCCESS, 265 passed / 0 failed**, duration 397,404 ms, queue 779 — zero new failure names vs #123 baseline (empty set vs empty set)
- Evidence: ~/workspace/nova-fox-restructure/test-ee1611-moss/RESULT.md

## 7. Draft MERGE REQUEST block (for coordinator to paste into DEV-LOOP-LOG.md)

```
MERGE REQUEST — THE MOSS (monster stream) — EE 1613
Item: THE MOSS — monster stream, demo127.
Tree: builds/demo127 (producer worktree ~/nf-moss-ee1608 on aletheia-core).
Branch / commit: ee1608-moss @ 58215d2bea0c8df92a6dcf014c529081948ba3db (ls-remote verified == local HEAD).
Delta base: exo e0d4a6702e30dc715cc02b3fa868ee9129982868 (demo126, NF_SHIP_EE:1603).
Stack rebase (EE 1613): NO-OP — exo HEAD still == delta base e0d4a67; merge-base(58215d2, HEAD) == e0d4a67; MOSS parent == e0d4a67; intervening commits 58215d2..HEAD = 0; no earlier-queued MR delta ahead of MOSS; REBASE-NEEDED total 0; no byte moved, no test re-run, no push.
Delta footprint (demo127 vs demo126, diff -rq: 5 files differ, 0 only-in either tree):
  - builds/demo127/world.js — hand-edited, 271,201 -> 272,857 B, diff 69 lines
  - builds/demo127/game3.js — hand-edited, 645,800 -> 647,553 B, diff 50 lines
  - builds/demo127/test3.mjs — hand-edited, 750,681 -> 764,481 B, diff 256 lines
  - builds/demo127/index.html — regenerated, 6,485,549 -> 6,488,951 B, diff 119 lines, sha256 69ffeeb7e6e27aec1cc11a5f554853d1eaa355f29a7eb83e56bf55dcd9aa57cc, NF_SHIP_EE:1603 exactly once (inherited, unstamped)
  - builds/demo127/_built_module3.mjs — regenerated, 6,419,195 -> 6,422,597 B, diff 119 lines
  - builds/demo127/build3.py — byte-identical to demo126 (26,844 B), not part of the delta
  All other demo127 files are the carried-over demo126 tree.
Test evidence (EE 1611-1612, carried forward): unit 2164 passed / 0 failed (incl. 43 moss: checks); Jenkins nova-fox-e2e #124 SUCCESS, 265 passed / 0 failed, zero new failure names vs #123 baseline.
Hub state at EE 1613: ~/nf-repo HEAD == origin/exo == ls-remote exo == e0d4a67, tracked-dirty 0; producer worktree tracked-dirty 0.
Producer stance: producer work ends here — WAITS for the consumer merge window. No staging, no stamp, no exo merge by producer.
Queue state: MRs pending BEHIND MOSS in log order: (1) ExoSand PRESENCE FIX (ee1609-exosand-presence @ 9db96123f9be3415cac45878e612af1f7be773e8), (2) F-GAME-45 (ee1611-fgame45-account @ 9240f06b1d44d39492d31b7b2accdd43a6be2148), (3) F-GAME-92 hum (ee1611-hum-bound @ 55480d04ba067d5fe6228c5c4108ce4c15ac4175, stacked on top of MOSS).
Evidence: ~/workspace/nova-fox-restructure/merge-ready-ee1613-moss/RESULT.md + verify.out.
```

## Verdict

**MERGE-READY: NO-OP rebase — THE MOSS is ready for the consumer merge window.** All hub values match expectations, no discrepancy found, no byte moved, test evidence stands.
