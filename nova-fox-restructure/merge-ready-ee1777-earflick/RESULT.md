# Nova Fox MERGE-READY verify — Wire the Prince's dormant ear-flick trigger (engine stream) — demo175

Tick: EE 1777 (scheduled 2026-11-30 15:04 CST); verification executed hub-side on aletheia-core.
EE measured at execution: **1776** — hub clock Mon Nov 30 15:11:13–15:11:16 CST 2026 (21:11:13–21:11:16 UTC), unix 1796073073→1796073076; EE = floor((1796073073 − 1795327200)/420)+1 = floor(1775.888…)+1 = 1776 at both start and end of the verify run. (The tick is named EE 1777 in the brief; the measured EE at execution time was 1776.)
Item: ear-flick trigger wiring, tree demo175, hub worktree ~/nf-build-ee1773, branch ee1773-earflick.
Mode: READ-ONLY except `git fetch origin`. No commit, push, merge, rebase, file edit on the hub, staging, stamping, awsbox, or Jenkins.
Evidence: verify.out, hub-verify.sh, runner.sh in this directory (pattern mirrored from test-ee1775-earflick/).

## 1. Stack / exo state (verify.out)

- `git fetch origin` exit code: **0**
- HEAD before fetch: `07369836a7a2ccac2c01de9a1aa102662d1c3018`
- HEAD after fetch: `07369836a7a2ccac2c01de9a1aa102662d1c3018` (unchanged; matches expected EE 1768 stamp head)
- origin/exo before fetch: `07369836a7a2ccac2c01de9a1aa102662d1c3018`
- origin/exo after fetch: `07369836a7a2ccac2c01de9a1aa102662d1c3018`
- `git ls-remote origin exo`: `07369836a7a2ccac2c01de9a1aa102662d1c3018 refs/heads/exo`
- **EXO_MOVED=NO** — exo has not moved vs `07369836a7a2ccac2c01de9a1aa102662d1c3018`.
- Branch: `ee1773-earflick` (matches expected)
- `git status --porcelain`: exactly 1 line — `?? builds/demo175/` (feature UNCOMMITTED, per producer practice; matches expected exactly)
- merge-base HEAD origin/exo: `07369836a7a2ccac2c01de9a1aa102662d1c3018` (HEAD == origin/exo)
- rev-list HEAD..origin/exo count: **0**; rev-list origin/exo..HEAD count: **0** (no divergence either way; both rev-lists empty)

## 2. REBASE-NEEDED count (~/nf-repo top-level *.md)

- Files scanned (5): BUILD-QUEUE.md, JOY-BANTER-DRAFT-EMISE.md, JOY-BANTER.md, MR-ENTRY.md, README.md
- Per-file `grep -c REBASE-NEEDED`: 0 in every file.
- **Total: 0** (also 0 by the prior-tick `grep -h 'REBASE-NEEDED' ./*.md | wc -l` pattern; no file contains the flag)
- (~/nf-repo checked-out HEAD remains the pre-existing `b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38`, unchanged by this read-only verify.)

## 3. demo175 hashes — all MATCH

| file | size (bytes) | sha256 | verdict |
|---|---|---|---|
| index.html | 6662563 | 4b3cd43d1f0f22f7d4f5ed3a4b0963ab8fc754c168b6d8ff1b7dd56894978053 | MATCH |
| lite.html | 10870 | 1ce2670ad73892565addfb0370c1f5d388579c0b0ac3090eb989070f00ed9f46 | MATCH |
| game3.js | 719191 | 4d037d1c09e4b2c1665828985202762d41ac650a35910f47571a094c71231af6 | MATCH |
| test3.mjs | 912166 | 5f9f09fbd5f92c0970483fa2ccda38770c55885c1db0fb6850e194014c7d1926 | MATCH |
| world.js | 340991 | 5b2202ca6627a81cb03e852411dc745ef15e9a913e8bcc8a02a674051b606f25 | MATCH |
| _built_module3.mjs | 6580166 | b019a6698591189ac7af3b31ded25d97f25ea0b08917dd39a5057dd771ae6a1c | MATCH |

## 4. NF_SHIP_EE token

Valued tokens (`NF_SHIP_EE:[0-9]*`, sorted uniq -c) — exactly as expected, value 1768 only:
- index.html: 1× `NF_SHIP_EE:1768`; no other NF_SHIP_EE value
- lite.html: 1× `NF_SHIP_EE:1768`; no other NF_SHIP_EE value
- game3.js: 1× `NF_SHIP_EE:1768`; no other NF_SHIP_EE value

Note: bare `NF_SHIP_EE` string occurrences (grep -o 'NF_SHIP_EE' | wc -l) are 4 in index.html and 4 in game3.js, 1 in lite.html — the additional occurrences carry no `:value` (code references to the token name); the valued-token check above is the stamp check and holds exactly.

## 5. Delta footprint vs demo174 (~/nf-ship-ee1768/builds/demo174)

- `diff -rq` excluding assets/: exactly 5 differing files —
  - source changes: **game3.js, test3.mjs** (only)
  - built outputs: **index.html, lite.html, _built_module3.mjs** differ
- cmp-verified byte-identical: **world.js, build3.py, page3.html** — all three identical.
- assets/: 3 differing files, all inside the assets/1768 snapshot — manifest.json, nova-fox.phext, nova-fox.phext.gz (the tree's own regenerated build snapshot, as in prior ticks). No other assets differences.
- Footprint matches the expected footprint exactly.

## 6. EE at execution

- Hub clock: Mon Nov 30 15:11:13 CST 2026 at start, 15:11:16 CST at end (21:11 UTC).
- unix_now: 1796073073 (start), 1796073076 (end).
- EE computed: **1776** at both measurements.

## 7. Rebase verdict

**Byte no-op.** exo is unmoved (EXO_MOVED=NO, HEAD == origin/exo == ls-remote exo == 07369836a7a2ccac2c01de9a1aa102662d1c3018, merge-base == HEAD, 0/0 divergence), and per the coordinator the queue ahead is empty. The stack is therefore the head alone, and the feature branch already sits exactly on that head with the feature uncommitted as `?? builds/demo175/`. Rebasing onto the stack moves no byte of the feature — no rebase action and no test re-run are required by the stack state. No rebase was performed by this verifier (read-only task).
