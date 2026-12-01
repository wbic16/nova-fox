# Build EE 1567 — demo109 producer harness BUILD (EE 1566 diagnosis of Jenkins #115) — RESULT

## Verdict
- **BUILD COMPLETE, committed + pushed.** Fresh tree demo109 copied from demo108 on exo head `87bcf8275385f71609d669d6e7daf1b74868cdaf`; harness-only edits to `builds/demo109/cdp_test3.mjs` — exactly the two changes named in the EE 1566 diagnosis §6: (1) narration leg 27 → 28 beats with the `BEAT-dance` ready conjunct, (2) slope leg pre-probe `foxSnapBefore` entry-hp snapshot appended to the failure detail, assertion unchanged. No game-code changes. Unit hub-side **1938 passed / 0 failed** (exactly as expected). Committed on exo as `e5c75c2c74b419b3a4688e62c2635675e258c22a` and pushed (never forced); ls-remote read-back matches; tracked-dirty 0 after.
- **No e2e / no Jenkins trigger this tick** (BUILD tick pattern), no consumer re-gate, no staging, no NF_SHIP_EE stamp, no awsbox contact, no PR merges.
- **Next step: item returns to CONSUMER RE-GATE with ONE Jenkins trigger on demo109; F-GAME-87 remains PENDING SHIP** (landed on exo at 87bcf82, carried by demo108/demo109; both #115 failures were charged to the demo108 consumer build, not the feature).
- Evidence class: read-back (hub files, hashes, unit output, git push + ls-remote). Scripts/outputs in this directory: hub-recon.sh/recon.out, hub-inspect.sh/inspect.out, hub-build.sh/build.out, hub-verify.sh/verify.out, hub-unit.sh/unit.out, hub-commit.sh/commit.out (each with its run-*.sh wrapper).
- Timing / EE stamps: the task tick is named EE 1567 (directory named ee1567 per the task's naming rule); every hub phase actually executed at **EE 1568** on the hub clock — recon 2026-11-29T14:50:15-06:00, inspect 14:50:32, build 14:51:22, verify 14:51:32, unit start 14:51:44, commit 14:53:24 — recorded plainly (same EE-boundary crossing the EE 1566 diagnosis recorded for its own run). No stamp was applied to any build.

## 1. Recon (hub-side, aletheia-core, recon.out) — ALL MATCH, no stop condition
- Fetch exit 0; branch `exo`; HEAD == origin/exo == ls-remote == `87bcf8275385f71609d669d6e7daf1b74868cdaf` — matches the expected head exactly.
- Tracked dirty: **0** (untracked only the pre-existing set: builds/demo28/, demo74/, demo75/, demo76/, hub-verify-ee1080-readonly.sh).
- REBASE-NEEDED grep across top-level *.md in ~/nf-repo: **0 total** (BUILD-QUEUE.md, JOY-BANTER-DRAFT-EMISE.md, JOY-BANTER.md, MR-ENTRY.md, README.md — each 0).
- demo109 absence re-verified: NOT on exo HEAD (`git ls-tree`), directory did not exist, absent from **every** hub git worktree's builds/ (full worktree scan in recon.out, ~90 worktrees, all "No such file or directory"), and absent from every remote branch (local remote-tracking branch scan found no branch whose builds/ contains demo109; `git ls-remote origin` shows no demo109 branch).
- demo108/index.html: 6,429,403 bytes, sha256 `4bcd3c323545c9654a18f13a04a636f125dfb0100f00e4c34e249e97bceb4213` — matches the coordinator/diagnosis record; valued `NF_SHIP_EE:1562` exactly **1×**.

## 2. The two edits — builds/demo109/cdp_test3.mjs ONLY (inspect.out, build.out, verify.out)
Each replacement matched exactly 1 occurrence before applying (python, abort-on-mismatch): edit1-narration = 1, edit2a-slope-before = 1, edit2b-slope-detail = 1. Unified diff demo108→demo109: 37 lines total, grep counts `^+` = 11 / `^-` = 5 (including the +++/--- header lines; content: +10 / −4 across 3 hunks). All strings adapted from the actual demo108 lines read in inspect.out (narration L387–389; slope conRun at L2116; slopeSnap at L2141; detail at L2144), not guessed.

1. **Narration leg (demo108 L387–389 → demo109 L387–389):** check name "all 27 Joy beats ready" → "all **28** Joy beats ready"; `Object.keys(NOVA_FOX3.narration.manifest()).length === 27` → `=== 28`; the L389 ready conjunct extended by appending `&& NOVA_FOX3.narration.ready('BEAT-dance')` inside the same evalJs string (after `ready('BEAT-sandmelt')`). Fixes failure (1) deterministically; 28 is the new exact count, enforced build-side by build3.py's EXPECTED_BEATS assert. No assertion weakened — the count is raised to the new exact value and a ready conjunct is added (stronger).
2. **Slope leg (diagnosis §6 item 2; detail only, assertion UNCHANGED):**
   - Pre-probe snapshot (demo109 L2116–2121): immediately before `const slopeOut = await conRun("rift-slope");` (after the token setItem, the last statement before the probe), one read-only evaluate captures `foxSnapBefore` from `NOVA_FOX3.state` with exactly the same fields as the existing slopeSnap (pos x/y/z, hp/maxHp, dead, velY, onGround, realm), preceded by an EE1567 comment naming it as the entry-hp datum.
   - Failure detail (demo109 L2150): the existing detail string is extended with ` | foxSnapBefore pos=${foxSnapBefore.x},${foxSnapBefore.y},${foxSnapBefore.z} hp=${foxSnapBefore.hp}/${foxSnapBefore.maxHp} dead=${foxSnapBefore.dead} velY=${foxSnapBefore.velY} onGround=${foxSnapBefore.onGround} realm=${foxSnapBefore.realm}` appended after the existing `foxSnap … wentDown=…` segment.
   - The assertion line `/PASS\s+crossed/.test(slopeOut)` is byte-unchanged — it appears in the unified diff only as an unchanged context line. (Note: verify.sh's separate grep for the assertion used an over-escaped pattern and matched nothing; the unchanged assertion is established by the unified diff itself in verify.out, not by that grep.)

No other harness changes. No game code, no build3.py change.

## 3. Byte-identity evidence (verify.out)
- `diff -rq builds/demo108 builds/demo109`: **only cdp_test3.mjs differs**.
- sha256 identical demo108 vs demo109: game3.js `bcdcbc0f6c373dc563e321b5f267b13f25c9aa5ba66d3df85df805919f2ae233`, world.js `c18b59ff31877f797e6dfab0961879a6826823b69e9cf1f2e6c1d17a44265146`, test3.mjs `61fd3e4f66d6cbff1e346aafeea19817bf41301bbe1d4a72dccaabceb8536fb3`, build3.py `9e8757976c29bde3bcc39b481ae8de3c64b52dfeab006d99d1e248c08bd7d2dc`, index.html `4bcd3c323545c9654a18f13a04a636f125dfb0100f00e4c34e249e97bceb4213`, page3.html `0a540f97cfd6a6a440e82501782abbfbfdd0e35e2dd30789b2849ec69c06cf1b`.
- `node --check builds/demo109/cdp_test3.mjs`: exit 0, clean.

## 4. Unit (hub-side, demo109, unit.out)
- `node test3.mjs` exit 0 — **1938 passed, 0 failed** (exactly the expected count for a harness-only build; the F-GAME-87 pins, including "EXPECTED_BEATS includes BEAT-dance", are green in the tail).

## 5. Commit + push (commit.out)
- `git add builds/demo109` — 1339 files staged, 0 files outside builds/demo109/.
- Commit: `e5c75c2c74b419b3a4688e62c2635675e258c22a` — "demo109: producer harness build EE1567 - narration 28 beats (BEAT-dance), slope foxSnapBefore entry-hp snapshot (EE1566 diagnosis of Jenkins #115)" (1339 files changed, 2,121,185 insertions — the new tree, same shape as prior harness-build commits).
- Push: `87bcf82..e5c75c2 exo -> exo`, push_exit=0, never forced. ls-remote read-back: `e5c75c2c74b419b3a4688e62c2635675e258c22a refs/heads/exo` == HEAD. Tracked dirty after: 0.

## 6. NF_SHIP_EE (verify.out)
- demo109/index.html is byte-identical to demo108's (sha above); valued token `NF_SHIP_EE:1562` occurs exactly **1×**, value **1562**, unchanged — not stamped this tick.

## 7. Deviations
- None in scope, strings, or outcomes. Two plain notes: (a) all phases executed at EE 1568 although the tick/directory are named EE 1567 (see Verdict timing note); (b) verify.sh's assertion grep pattern matched nothing due to over-escaping — the assertion's unchanged status is proven by the unified diff in verify.out instead. No other deviation.

## 8. Not done, by design
- No Jenkins trigger, no e2e, no consumer re-gate, no staging, no awsbox contact, no webroot install, no PR merges, no force-push. Rulings preserved: the Lance stays unruled/dormant, token parameters (n)/(o) keep draft behavior, price is $6 via Gumroad only — nothing here touches them.
