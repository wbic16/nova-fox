# Nova Fox MERGE-READY verification — The Prince (Mesa redesign, F-GAME-90 slice 5) — EE 1765 tick

Read-only / fetch-only verification. No edit, commit, push, rebase, build, or stage. Only hub mutation: `git fetch origin` in the build worktree.
All execution hub-side on aletheia-core (100.88.154.1, wbic16) in worktree `~/nf-build-ee1761` (branch `ee1761-prince-mesa-redesign`), tree `builds/demo173`.
Evidence class: read-back. Evidence files in this directory: `hub-verify.sh`, `runner.sh`, `verify.out` (runner exit 0).
Hub snapshot: 2026-11-30T13:50:47-06:00 → 13:50:51-06:00, hub-computed EE_NOW=1765 at both start and end (unix 1796068247 → 1796068251; EE = floor((unix−1795327200)/420)+1). No read/transport errors.

Prior evidence relied on (per coordinator brief, not re-run):
- Feature commit `dc65ba3e7a759bc075a5ce98ba961e4d45a6f010`, pushed, ls-remote verified at BUILD.
- TEST EE 1763–1764: unit 2520/0, Jenkins nova-fox-e2e #152 SUCCESS 265/0, failure set empty.

## 1. REBASE-NEEDED scan — 0 ✅
Grep for `REBASE-NEEDED` across top-level `*.md` (5 files each: BUILD-QUEUE.md, JOY-BANTER-DRAFT-EMISE.md, JOY-BANTER.md, MR-ENTRY.md, README.md):
- `~/nf-repo` (HEAD `b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38`): count = **0**
- `~/nf-build-ee1761` (HEAD `dc65ba3e7a759bc075a5ce98ba961e4d45a6f010`): count = **0**
- **REBASE-NEEDED total = 0**

## 2. Exo head — NOT moved ✅
- HEAD before fetch: `dc65ba3e7a759bc075a5ce98ba961e4d45a6f010`; after fetch: same.
- `origin/exo` before fetch: `bba1e5648515553d92170dc7d25e570f029c284a`; after `git fetch origin` (fetch exit 0): `bba1e5648515553d92170dc7d25e570f029c284a`
- `git ls-remote origin exo`: `bba1e5648515553d92170dc7d25e570f029c284a	refs/heads/exo` (exit 0)
- `git ls-remote origin ee1761-prince-mesa-redesign`: `dc65ba3e7a759bc075a5ce98ba961e4d45a6f010	refs/heads/ee1761-prince-mesa-redesign` (exit 0) — feature branch on origin at the feature commit.
- Expected exo head (EE 1757 stamp head): `bba1e5648515553d92170dc7d25e570f029c284a` — exact match.
- Branch: `ee1761-prince-mesa-redesign`
- `git status --porcelain`: empty (porcelain_count=0, tracked=0) — clean.
- **EXO_MOVED = NO**
- Head log: `dc65ba3 demo173: The Prince — Mesa redesign (F-GAME-90 slice 5, EE 1761 BUILD)` on top of `bba1e56 demo172: stamp NF_SHIP_EE:1757`.

## 3. Git ancestry ✅
- Merge-base of HEAD and `origin/exo`: `bba1e5648515553d92170dc7d25e570f029c284a`
- `rev-list --count HEAD..origin/exo` = **0**; `rev-list --count origin/exo..HEAD` = **1** (feature commit alone; `git log origin/exo..HEAD` lists only dc65ba3).
- Feature commit's parent: `bba1e5648515553d92170dc7d25e570f029c284a` (PARENT_IS_BASE=YES) — single feature commit sits directly on the expected exo head.
- HEAD_IS_FEATURE_COMMIT=YES.

## 4. demo173 index.html hash + NF_SHIP_EE tokens ✅
- `index.html` sha256 = `ba3e5cce7a82918efbbb0bdf5d1e08543351b910b46325751c0a2c7eb01c0377` — **SHA_MATCH=YES** vs expected.
- Size = **6,662,368 B** — **SIZE_MATCH=YES** vs expected.
- Other hashes (hub-measured): world.js `5b2202ca6627a81cb03e852411dc745ef15e9a913e8bcc8a02a674051b606f25` (340,991 B); test3.mjs `ddc985b6efc65b0d30feb4146a4115bba05cac7425b79bea31c017982eb1dd67` (909,980 B); lite.html `724bbf168c67539d20feeaf3788af4cccf842ae49d45e428fa35c7a5547c0a7e` (10,870 B); _built_module3.mjs `d3229b34d2589cd15c5f525395d96cb0b9830d5ba1442bcf695039a5966babf0` (6,579,971 B); game3.js `e461800ae835588b4dc37f4a3c3ea53776cc38a24597d64fba9f74037d3946a5` (718,996 B); build3.py `821e5fba367b539a2a24ece69df2b7ca42651ac8e1510154f78f0451abf1c537` (28,882 B); page3.html `a147ffe1c06fb647c7755ca7f615d58ff6ecc8e3e9aa0432df267d14dca08c38` (82,417 B).
- NF_SHIP_EE valued token `NF_SHIP_EE:1757` — **exactly 1× in each** of index.html, lite.html, and game3.js (count_valued=1, count_1757=1 per file; values listing `1 NF_SHIP_EE:1757` per file). No other NF_SHIP_EE value in any of the three. Producer never stamped (1757 is the inherited demo172 stamp).

## 5. Delta footprint vs demo172 ✅
Comparison base: same-worktree `builds/demo172` in `~/nf-build-ee1761`. `diff -rq` raw output (7 lines):
```
Only in builds/demo173/assets: 1757
Files builds/demo172/_built_module3.mjs and builds/demo173/_built_module3.mjs differ
Files builds/demo172/game3.js and builds/demo173/game3.js differ
Files builds/demo172/index.html and builds/demo173/index.html differ
Files builds/demo172/lite.html and builds/demo173/lite.html differ
Files builds/demo172/test3.mjs and builds/demo173/test3.mjs differ
Files builds/demo172/world.js and builds/demo173/world.js differ
```
Per-file cmp verdicts:
- **Changed source (expected, only these three):** `world.js` DIFFER (332,699 → 340,991 B; sha172 `9a56c614…` → sha173 `5b2202ca…`), `game3.js` DIFFER (710,915 → 718,996 B; `46108826…` → `e461800a…`), `test3.mjs` DIFFER (903,440 → 909,980 B; `14740583…` → `ddc985b6…`)
- **Regenerated built outputs (expected):** `index.html` DIFFER (6,646,212 → 6,662,368 B), `_built_module3.mjs` DIFFER (6,563,815 → 6,579,971 B), `lite.html` DIFFER (same size 10,870 B, hash changed)
- **Byte-identical (expected):** `build3.py` IDENTICAL (sha `821e5fba…`, 28,882 B both), `page3.html` IDENTICAL (sha `a147ffe1…`, 82,417 B both)
- Assets: sole `Only in` entry is `builds/demo173/assets/1757/` (the new tree's snapshot dir, same pattern as prior ticks).
- **Delta footprint confirmed: exactly world.js + game3.js + test3.mjs (source) + index.html, _built_module3.mjs, lite.html (regenerated built outputs); build3.py and page3.html byte-identical to demo172.**

## 6. Rebase verdict — byte NO-OP, no test re-run required ✅
- Feature commit's parent = merge-base = current `origin/exo` (after fetch) = ls-remote exo = `bba1e5648515553d92170dc7d25e570f029c284a`; rev-list counts HEAD..origin/exo = 0, origin/exo..HEAD = 1 (feature commit only).
- MR queue ahead is EMPTY (per coordinator brief), so the stack = current exo head alone.
- **Explicit verdict: exo has NOT moved since the feature's base, so rebasing The Prince feature onto the stack (current exo head alone) is a byte no-op — zero bytes of the feature would move, and no test re-run is required per the loop rule (re-run only if the rebase moves any byte).** No rebase was performed (this tick was read-only/fetch-only).

## Verdict summary
**ALL-MATCH.** MERGE-READY verification **PASSES on all checks**: EXO_MOVED=NO (origin/exo == ls-remote == feature parent == merge-base == bba1e56…), single feature commit dc65ba3… on the base with clean status and rev-list 0/1, demo173 index.html sha256 ba3e5cce… and size 6,662,368 B exact-match expected, NF_SHIP_EE:1757 exactly 1× in index.html/lite.html/game3.js with no other value, delta footprint exactly world.js+game3.js+test3.mjs (source) + index.html+_built_module3.mjs+lite.html (regenerated) with build3.py/page3.html byte-identical, REBASE-NEEDED = 0, rebase onto stack = byte no-op.
