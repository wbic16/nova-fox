# Nova Fox MERGE-READY verify — The Bouncer (monster stream, new kind `bouncer`) — demo177

Tick: EE 1790 (scheduled 2026-11-30 16:35 CST); verification executed hub-side on aletheia-core.
EE measured at execution: **1789** — hub clock Mon Nov 30 16:40:01–16:40:05 CST 2026 (22:40:01–22:40:05 UTC), unix 1796078401→1796078405; EE = floor((1796078401 − 1795327200)/420)+1 = 1789 at both start and end of the verify run. (The tick is named EE 1790 in the brief; the measured EE at execution time was 1789.)
Item: The Bouncer, tree demo177, hub worktree ~/nf-build-ee1783, branch ee1783-bouncer.
Mode: READ-ONLY except `git fetch origin`. No commit, push, merge, rebase, file edit on the hub, staging, stamping, awsbox, Jenkins, Gumroad, or wiki.
Evidence: verify.out, hub-verify.sh, runner.sh in this directory (pattern mirrored from merge-ready-ee1777-earflick/).

## Verdict: ALL-MATCH

## 1. Stack / exo state (verify.out)

- `git fetch origin` exit code: **0**
- HEAD before fetch: `85e533267e42318ea61d6921a6ad9b4902ab02dd`
- HEAD after fetch: `85e533267e42318ea61d6921a6ad9b4902ab02dd` (unchanged; matches expected HEAD)
- Parent of HEAD: `4d88d85d16e22a22ae87b9dd7cbbe72f46ff7f6c` (matches expected base / EE 1779 stamp head)
- origin/exo before fetch: `4d88d85d16e22a22ae87b9dd7cbbe72f46ff7f6c`
- origin/exo after fetch: `4d88d85d16e22a22ae87b9dd7cbbe72f46ff7f6c`
- `git ls-remote origin exo`: `4d88d85d16e22a22ae87b9dd7cbbe72f46ff7f6c refs/heads/exo`
- `git ls-remote origin ee1783-bouncer`: `85e533267e42318ea61d6921a6ad9b4902ab02dd refs/heads/ee1783-bouncer` (feature branch present on origin at HEAD)
- **EXO_MOVED=NO** — exo has not moved vs `4d88d85d16e22a22ae87b9dd7cbbe72f46ff7f6c`.
- Branch: `ee1783-bouncer` (matches expected)
- `git status --porcelain`: **0 lines — clean** (feature is committed as the single HEAD commit)
- merge-base HEAD origin/exo: `4d88d85d16e22a22ae87b9dd7cbbe72f46ff7f6c` (= origin/exo = parent of HEAD)
- rev-list HEAD..origin/exo count: **0**; rev-list origin/exo..HEAD count: **1** (`85e533267e42318ea61d6921a6ad9b4902ab02dd` — the feature commit alone ahead)

## 2. REBASE-NEEDED count (~/nf-repo top-level *.md)

- Files scanned (5): BUILD-QUEUE.md, JOY-BANTER-DRAFT-EMISE.md, JOY-BANTER.md, MR-ENTRY.md, README.md
- Per-file `grep -c REBASE-NEEDED`: 0 in every file.
- **Total: 0** (no file contains the flag)
- (~/nf-repo checked-out HEAD remains the pre-existing `b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38`, unchanged by this read-only verify.)

## 3. demo177 hashes — all MATCH (8/8)

| file | size (bytes) | sha256 | verdict |
|---|---|---|---|
| index.html | 6675264 | 72ed2e47fccb8542bd508b893e1ca828556f024203818680cef765c625a2606d | MATCH |
| lite.html | 10870 | 46a02d40863973f7789783627d73c4fbcb130217e3e2bed6dae2eee7a0ee9c27 | MATCH |
| world.js | 347280 | 744ce1ce1242ec7ec06e79f21557cd814e18cbe7d6367641a512f4c8172ad8b8 | MATCH |
| game3.js | 725771 | 56a4887d10dcc8286fadf46be4fd376c72ab93d77add6210f0cc04bddaffd853 | MATCH |
| test3.mjs | 931216 | f9ba00b7891b9268c9e71417c39e3c05e13530057bb1cfd8626e4936d77945f3 | MATCH |
| _built_module3.mjs | 6592867 | 2b9475894d9056768dd935198e08c8b53c4c46cd020fcbb6f274a0f9ede13790 | MATCH |
| build3.py | 28882 | 821e5fba367b539a2a24ece69df2b7ca42651ac8e1510154f78f0451abf1c537 | MATCH |
| page3.html | 82417 | d7174ac8a26d2889314fc6c8d7eba1bae90bdf0d3f91f809ba5baeb4ca4fe284 | MATCH |

## 4. NF_SHIP_EE token

Valued tokens (`NF_SHIP_EE:[0-9]*`, sorted uniq -c) — exactly as expected, value 1779 only, exactly 1× each:
- index.html: 1× `NF_SHIP_EE:1779`; no other NF_SHIP_EE value
- lite.html: 1× `NF_SHIP_EE:1779`; no other NF_SHIP_EE value
- game3.js: 1× `NF_SHIP_EE:1779`; no other NF_SHIP_EE value

Note: bare `NF_SHIP_EE` string occurrences (grep -o 'NF_SHIP_EE' | wc -l) are 4 in index.html and 4 in game3.js, 1 in lite.html — the additional occurrences carry no `:value` (code references to the token name); the valued-token check above is the stamp check and holds exactly.

## 5. Delta footprint vs demo176 (~/nf-build-ee1783/builds/demo176, same worktree)

`diff -rq` lines (7 total in the non-`assets/` grep, of which 6 are file diffs and 1 is the assets snapshot line below):
- source changes: **world.js, game3.js, test3.mjs** differ (only)
- built outputs regenerated: **index.html, lite.html, _built_module3.mjs** differ
- `Only in …/builds/demo177/assets: 1779` — the tree's own new assets/1779 build snapshot directory (the `assets/` grep filter does not match this line's `assets:` spelling; it is an assets-snapshot line, not a source diff)
- cmp-verified byte-identical: **build3.py, page3.html** — both identical.
- Footprint matches the expected footprint exactly: source only world.js + game3.js + test3.mjs; built outputs regenerated; build3.py/page3.html byte-identical.

## 6. EE at execution

- Hub clock: Mon Nov 30 16:40:01 CST 2026 at start, 16:40:05 CST at end (22:40 UTC).
- unix_now: 1796078401 (start), 1796078405 (end).
- EE computed: **1789** at both measurements.

## 7. Rebase verdict

**Byte no-op.** exo is unmoved (EXO_MOVED=NO, origin/exo == ls-remote exo == parent of HEAD == merge-base == 4d88d85d16e22a22ae87b9dd7cbbe72f46ff7f6c, rev-list 0 behind / 1 ahead — the feature commit alone), and per the brief the queue ahead is empty. The stack is therefore the current exo head alone, and HEAD's parent is exactly that head, so rebasing the feature onto the stack moves no byte of the feature — no rebase action and no test re-run are required by the stack state. No rebase was performed by this verifier (read-only task).
