# Build EE 1576 — demo111 producer harness BUILD (EE 1575 diagnosis of Jenkins #117) — RESULT

## Verdict
- **BUILD COMPLETE, committed + pushed.** Fresh tree demo111 copied from demo110 on exo head `75a50f867b8ad130fa1296c87c2ed81366c877ce`; harness-only, ONE change in `builds/demo111/cdp_test3.mjs`: the console-close resume leg's fixed 900 ms W-hold is replaced by the suite's own poll idiom — hold W and poll `NOVA_FOX3.state.pos` until `hypot(pos − resumePos) > 0.5` or a 60 s patience expires, release W, then read `resumePos2` and run the check — exactly as prescribed in §7 of `diagnosis-ee1575-j117-consoleclose/RESULT.md`. The assertion is byte-unchanged. No game-code changes, no frame-counter instrumentation, no other harness change.
- Unit hub-side **1938 passed / 0 failed** (exactly as expected). Committed on exo as `3aee7e45fc354952e9fa63da630b344d7b568533` and pushed (never forced); ls-remote read-back matches; tracked-dirty 0 after.
- **No e2e / no Jenkins trigger this tick** (BUILD tick), no NF_SHIP_EE stamp, no staging, no awsbox contact, no PR merges.
- **Next step: item returns to CONSUMER RE-GATE with ONE Jenkins trigger on demo111; F-GAME-87 remains PENDING SHIP** (landed on exo, carried by demo110 and now demo111; the #117 failure was charged to the demo110 consumer build's harness state, not the feature).
- Evidence class: **read-back** (hub files, hashes, unit output, git push + ls-remote). Scripts/outputs in this directory: hub-recon.sh/recon.out, hub-inspect.sh/inspect.out, hub-inspect2.sh/inspect2.out, hub-build.sh/build.out, hub-verify.sh/verify.out, hub-unit.sh/unit.out, hub-commit.sh/commit.out (each with its run-*.sh wrapper).
- Timing: recon/inspect/build/verify/unit executed at EE 1575 (hub clock 2026-11-29T15:42:47–15:44:14-06:00); the commit phase landed at EE 1576 (15:46:42-06:00) — recorded plainly, following the EE 1571 build's precedent. No stamp was applied to any build.

## 1. Recon (hub-side, aletheia-core, recon.out) — ALL MATCH, no stop condition
- Fetch exit 0; branch `exo`; HEAD == origin/exo == ls-remote == `75a50f867b8ad130fa1296c87c2ed81366c877ce` — matches the expected head exactly.
- Tracked dirty: **0** (untracked only the pre-existing set: builds/demo28/, demo74/, demo75/, demo76/, hub-verify-ee1080-readonly.sh).
- demo111 absence re-verified: NOT on exo HEAD (`git ls-tree`), directory did not exist, absent from every hub git worktree's builds/ (full ~90-worktree scan in recon.out), absent from every remote branch (branch scan found none; `git ls-remote origin` shows no demo111 line).
- demo110/index.html sha256 `4bcd3c323545c9654a18f13a04a636f125dfb0100f00e4c34e249e97bceb4213`; valued `NF_SHIP_EE:1562` exactly 1×.
- Inspect (inspect.out, inspect2.out): the resume leg sits at demo110 L2173–2180 exactly as the diagnosis cites it (Backquote close L2169, close assertion L2171–2172, `resumePos` read L2173, `keyDown` L2174, `sleep(900)` L2175, `keyUp` L2176, `resumePos2` L2177, check L2178–2180). The suite's poll idiom is in-file: `walkThroughRift` (L150–156, `waitFor(..., 60000, ...)` with W released the moment the condition lands, A2-HARNESS pace comment L143–149) and the touch-crossing poll loop (L1511–1525, `while (Date.now() - touchT0 < 60000)` polling state between keyDown/keyUp). `sleep(900)` occurs exactly twice in the file (L1734, another leg — untouched; L2175, this leg).

## 2. The one change — builds/demo111/cdp_test3.mjs ONLY (build.out, verify.out)
The anchor (the full 4-line block: `resumePos` read + `keyDown` + `sleep(900)` + `keyUp`) matched exactly 1 occurrence before applying (python, abort-on-mismatch). Unified diff demo110→demo111: 26 lines total, **+16 / −1, one hunk** at demo111 L2175–2191 — the `sleep(900)` line replaced by a 10-line comment (naming the EE 1575 diagnosis, the 0.42 one-frame quantum, and the pacing-fix-only nature) plus the 6-line poll:

```js
  const resumeT0 = Date.now();
  while (Date.now() - resumeT0 < 60000) {
    const resumePoll = await evalJs("({ x: NOVA_FOX3.state.pos.x, z: NOVA_FOX3.state.pos.z })");
    if (Math.hypot(resumePoll.x - resumePos.x, resumePoll.z - resumePos.z) > 0.5) break;
    await sleep(100);
  }
```

- Byte-unchanged, verified in verify.out: the Backquote close and its assertion (now L2184–2187 area, outside the hunk), the `resumePos` read (demo111 L2173), the `resumePos2` read (L2192), and the check itself (L2193–2195):
  - `Math.hypot(resumePos2.x - resumePos.x, resumePos2.z - resumePos.z) > 0.5,` — grep-verbatim present.
  - `` `${JSON.stringify(resumePos)} -> ${JSON.stringify(resumePos2)}` `` — grep-verbatim present.
- This is a pacing fix, NOT a weakening: the check still asserts play genuinely resumes and the fox genuinely walks > 0.5 blocks after the console closes; the leg simply stops betting on how many frames a fixed 900 ms wall window contains. If the leg ever fails after a full 60 s of polling, that failure would evidence a real resume defect (per diagnosis §7).
- The other `sleep(900)` at L1734 is untouched (verify.out confirms it is the only remaining one).

## 3. Byte-identity evidence (verify.out)
- `diff -rq builds/demo110 builds/demo111`: **only cdp_test3.mjs differs**.
- sha256 identical demo110 vs demo111:
  - game3.js `bcdcbc0f6c373dc563e321b5f267b13f25c9aa5ba66d3df85df805919f2ae233`
  - world.js `c18b59ff31877f797e6dfab0961879a6826823b69e9cf1f2e6c1d17a44265146`
  - test3.mjs `61fd3e4f66d6cbff1e346aafeea19817bf41301bbe1d4a72dccaabceb8536fb3`
  - build3.py `9e8757976c29bde3bcc39b481ae8de3c64b52dfeab006d99d1e248c08bd7d2dc`
  - index.html `4bcd3c323545c9654a18f13a04a636f125dfb0100f00e4c34e249e97bceb4213`
  - page3.html `0a540f97cfd6a6a440e82501782abbfbfdd0e35e2dd30789b2849ec69c06cf1b`
- `node --check builds/demo111/cdp_test3.mjs`: exit 0, clean.
- demo111/index.html valued token `NF_SHIP_EE:1562` occurs exactly 1×, unchanged — not stamped this tick.

## 4. Unit (hub-side, demo111, unit.out)
- `node test3.mjs` exit 0 — **1938 passed, 0 failed** (exactly the expected count for a harness-only build; the F-GAME-87 pins are green in the tail).

## 5. Commit + push (commit.out)
- `git add builds/demo111` — 1339 files staged, 0 files outside builds/demo111/.
- Commit: `3aee7e45fc354952e9fa63da630b344d7b568533` — "demo111: producer harness build EE1576 - console-close resume leg polls state.pos to >0.5 with 60s patience instead of fixed 900ms hold (EE1575 diagnosis of Jenkins #117)" (1339 files changed, 2,121,206 insertions — the new tree, same shape as prior harness-build commits).
- Push: `75a50f8..3aee7e4 exo -> exo`, push_exit=0, never forced. ls-remote read-back: `3aee7e45fc354952e9fa63da630b344d7b568533 refs/heads/exo` == HEAD. Tracked dirty after: 0.

## 6. Deviations
- None in scope, strings, or outcomes. One plain note: recon through unit executed at EE 1575 although the tick/directory are named EE 1576 (see Verdict timing note); the commit landed at EE 1576.

## 7. Not done, by design
- No Jenkins trigger, no e2e, no consumer re-gate, no staging, no awsbox contact, no webroot install, no PR merges, no force-push. Rulings preserved: the Lance stays unruled/dormant, token parameters (n)/(o) keep draft behavior, price is $6 via Gumroad only — nothing here touches them.
