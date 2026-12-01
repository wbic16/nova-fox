# Nova Fox BUILD — Wire the Prince's dormant ear-flick trigger (engine stream) — EE 1773 tick

**Verdict: BUILD GREEN — ready for TEST.** Builder's own checks only (not the TEST verdict).
All execution hub-side on aletheia-core (100.88.154.1, wbic16) via fleet-ssh.sh + scp'd
hub-*.sh/.py scripts (this directory). Nothing built on the hatch VM except this RESULT.md.
No e2e/Jenkins (TEST stage's job), **no commit, no push, no merge, no staging, no
NF_SHIP_EE stamp, no awsbox touch** — work left uncommitted in the hub worktree,
per the EE 1736 producer pattern.
Evidence: verify.out, create.out, inspect.out, baseline.out, fixture.out, fixture2.out,
build.out, final.out, hub-verify.sh, hub-create.sh, hub-inspect.sh, hub-baseline.sh,
hub-fixture.sh, hub-fixture2.sh, hub-edit-test.py, hub-edit-game.py, hub-build.sh,
hub-final.sh — all in this directory.

## Starting-state verification (verify.out, create.out)
- Hub `origin/exo` == `ls-remote origin exo` ==
  `07369836a7a2ccac2c01de9a1aa102662d1c3018` (EE 1768 stamp head, demo174 lineage) —
  exactly the briefed base; still unmoved at end of tick (final.out re-check).
- REBASE-NEEDED: **0** across all top-level `*.md` in ~/nf-repo.
- demo175 FREE hub-wide before use (find: no demo175 anywhere); worktree path
  `~/nf-build-ee1773` free; no prior `ee1773*` branch local or remote.
- demo174 identity (in `~/nf-ship-ee1768/builds/demo174`): index.html sha256
  `59b31efc8d0ba1b6047fa6c4ac034843485127aef4d10107bce6f7eb73cb1df2`,
  game3.js `2ef2ff2748c2ab695c902867d9aeea190a293c49fbfa5916581eecdcdee069e8`,
  world.js `5b2202ca6627a81cb03e852411dc745ef15e9a913e8bcc8a02a674051b606f25`,
  test3.mjs `ddc985b6efc65b0d30feb4146a4115bba05cac7425b79bea31c017982eb1dd67`,
  build3.py `821e5fba367b539a2a24ece69df2b7ca42651ac8e1510154f78f0451abf1c537`,
  page3.html `151a4954bc9dc543ce92ba5bf317b1ee9b066e1167851f1a62efaf28a6b6abf8`;
  `NF_SHIP_EE:1768` exactly 1× in game3.js / index.html / lite.html.
  Baseline unit in demo174: **2520 passed, 0 failed** (verify.out).
  demo174 verified untouched at end of tick (final.out hashes match start).

## Fresh tree demo175
- New hub worktree `~/nf-build-ee1773`, branch `ee1773-earflick`, at exo head 07369836.
- Copied with `bash ~/nf-ship-ee1768/copy-tree.sh builds/demo174 builds/demo175`
  ("left behind 0 generated snapshot dirs"). Post-copy hashes byte-identical to demo174.
  demo174 never edited.

## Fixture-first (fixture.out, fixture2.out)
- A fresh copy-tree tree cannot run the suite until the lite build regenerates the
  excluded assets snapshot: first run in demo175 crashed with
  `ENOENT …/demo175/assets/1768/manifest.json` (baseline.out) — the established
  pattern, not a defect. After `python3 build3.py` + `python3 build3.py --lite`
  on the **unmodified** demo175, pristine unit = **2520 passed, 0 failed**.
- The 5 new pins (below) were then inserted into test3.mjs **alone**, game3.js
  untouched, and the suite re-run: **2520 passed, 5 failed, exit 1** — the failures
  are exactly the 5 new ear-flick writer pins, nothing else:
  - `FAIL prince: ear-flick writer — a connecting spit writes the sound ledger (stepFightEvents)`
  - `FAIL prince: ear-flick writer — a landed strike writes the sound ledger (applyStrikeHit)`
  - `FAIL prince: ear-flick writer — a landed strike writes the sound ledger (tryStrike, best form)`
  - `FAIL prince: ear-flick writers are mesa-gated at every site`
  - `FAIL prince: ear-flick writers use the performance.now() clock — never Date.now() or the audio clock`

## What was built

### game3.js — three mesa-gated `_lastSoundAt` writers, nothing else (final.out diff)
Each writer is one line at its designed site, on the same line number as in demo174,
inside the site's existing sound gate, beside its sfx call, writing
`performance.now()` — never `Date.now()`, never `sfx.ctx.currentTime`:
1. **stepFightEvents spit site, game3.js:7648** (spit connects — the :7647
   damage/height gate):
   `if (ev.action === "spit" || ev.action === "shadow-spit") { sfx.noise({ peak: 0.18, decay: 0.14, freq: 1500 }); if (m.kind === "mesa") m._lastSoundAt = performance.now(); }`
2. **applyStrikeHit, game3.js:8186** (inside the hurtSeq gate):
   `if ((m.hurtSeq || 0) > hurtBefore) { sfx.monsterHurt(m.kind); if (m.kind === "mesa") m._lastSoundAt = performance.now(); }`
3. **tryStrike, game3.js:8322** (inside the hurtSeq gate, `best.` form):
   `if ((best.hurtSeq || 0) > hurtBefore) { sfx.monsterHurt(best.kind); if (best.kind === "mesa") best._lastSoundAt = performance.now(); } // A2-MONSTER: …`

Not wired, per design: branch-snap, morph/roar, nothing inside any sfx method.
`_lastSoundAt` in the fixed game3.js: the reader at :6486 plus exactly these
3 assignments (build.out grep).

### test3.mjs — 5 new `prince:` pins in the Prince block (all passing)
Inserted immediately after the pre-existing ear-flick helper pin (:8934–8936),
house source-string style with slice-scoped site anchors:
1. Spit writer pin — slice around the `sfx.noise({ peak: 0.18, … })` call asserts
   the spit action context and the exact `m._lastSoundAt = performance.now();`.
2. applyStrikeHit writer pin — slice from `function applyStrikeHit` asserts
   `sfx.monsterHurt(m.kind)` beside the exact `m._lastSoundAt = performance.now();`.
3. tryStrike writer pin — slice from `function tryStrike` asserts
   `sfx.monsterHurt(best.kind)` beside the exact `best._lastSoundAt = performance.now();`.
4. Mesa-gate pin — each site's slice asserts its full gated form
   (`if (m.kind === "mesa") m._lastSoundAt = …` ×2, `if (best.kind === "mesa") best._lastSoundAt = …`).
5. Clock pin — both assignment forms present, exactly 3
   `_lastSoundAt = performance.now();` assignments in the file, and no
   `_lastSoundAt = Date.now()` / `_lastSoundAt = sfx.ctx.currentTime` form.

No pre-existing pin was changed, weakened, or removed.

## Build + builder's unit checks (build.out, final.out)
- `python3 build3.py` exit 0 — NOT degraded: narration **38 beats embedded**
  (matches the demo174 lineage baseline); "intro film: NOT EMBEDDED" is the
  shipped EE 1232 behavior of this lineage.
- `python3 build3.py --lite` exit 0 (assets/1768 snapshot regenerated, 54 files + manifest).
- `node --check` clean: game3.js, test3.mjs.
- **Unit (builder's own check, final): `node test3.mjs` — 2525 passed, 0 failed,
  exit 0** = 2520 (demo174 baseline) + 5 new pins, all 5 ear-flick pins `ok`.
- **NF_SHIP_EE:1768 exactly 1× in demo175 index.html, 1× in lite.html, 1× in
  game3.js** — inherited stamp kept exactly as-is; producer did not stamp.

## Build hashes (final.out)
- demo175/index.html sha256 `4b3cd43d1f0f22f7d4f5ed3a4b0963ab8fc754c168b6d8ff1b7dd56894978053` (6,662,563 B)
- demo175/lite.html sha256 `1ce2670ad73892565addfb0370c1f5d388579c0b0ac3090eb989070f00ed9f46` (10,870 B)
- demo175/game3.js sha256 `4d037d1c09e4b2c1665828985202762d41ac650a35910f47571a094c71231af6` (719,191 B)
- demo175/test3.mjs sha256 `5f9f09fbd5f92c0970483fa2ccda38770c55885c1db0fb6850e194014c7d1926` (912,166 B)
- demo175/_built_module3.mjs sha256 `b019a6698591189ac7af3b31ded25d97f25ea0b08917dd39a5057dd771ae6a1c`
- demo175/world.js `5b2202ca6627a81cb03e852411dc745ef15e9a913e8bcc8a02a674051b606f25` (byte-identical to demo174)

## Delta footprint vs demo174 (final.out, `diff -rq`, assets snapshot excluded)
Exactly the hot files named at DESIGN: **game3.js, test3.mjs** changed;
built outputs **index.html, _built_module3.mjs, lite.html** regenerated by
build3.py only. **world.js, build3.py and page3.html byte-identical**
(cmp-verified). demo175/assets/1768/ is the git-ignored snapshot the tree's own
build regenerates. The game3.js diff is exactly the 3 lines above; the test3.mjs
diff is exactly the 5 inserted pins.

## Deviations named
1. **Brace-wrapping on the writer lines:** each designed site was a single-line
   `if (…) sfx.…;` statement; the writer had to live *inside* that existing gate
   as one line beside the sfx call, so each line now wraps its sfx call + writer
   in `{ … }` on the same single line (line numbers 7648 / 8186 / 8322 unchanged,
   gate conditions byte-identical, assignment strings exactly as designed).
   No multi-line restructuring, no new lines in game3.js.
2. **First fixture-script invocation missed its edit script:** hub-fixture.sh
   referenced `~/hub-edit-test-ee1773.py` but the file had been scp'd to
   `/tmp/hub-edit-test-ee1773.py`, so that run's edit step exited 2 and its unit
   run was just the pristine 2520/0 (fixture.out). Recovered in hub-fixture2.sh
   with the correct /tmp path; the true fixture-first evidence is fixture2.out
   (2520 passed / 5 failed, pins only). No tree state was harmed — the pins were
   inserted exactly once (test diff verified in final.out).
3. **Fresh-tree unit crash before the first lite build** (ENOENT
   assets/1768/manifest.json, baseline.out): the copy-tree snapshot exclusion,
   resolved by the established build-then-test order; recorded, not a defect.
4. **lite.html regenerated** — a necessary output of the `--lite` build the unit
   suite requires (the EE 1679 pattern), not a source edit.
5. **E2E was NOT run** — TEST stage runs it via Jenkins only, per the loop.

## State left for the TEST tick
- Uncommitted, exactly as producer practice requires: hub worktree
  `~/nf-build-ee1773` on branch `ee1773-earflick` at HEAD
  `07369836a7a2ccac2c01de9a1aa102662d1c3018`; `git status --porcelain` shows only
  `?? builds/demo175/`. exo unmoved at 07369836 (origin/exo == ls-remote, final.out).
  Nothing committed, pushed, staged, stamped, shipped, or installed; demo174 and
  every staged/live tree untouched.
- Ready for TEST: unit green on the builder's own checks (2525/0); Jenkins e2e is
  the TEST tick's to run. Rulings preserved: Lance unruled/dormant, token (n)/(o)
  draft behavior, price $6 via Gumroad only.
