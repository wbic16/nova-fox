# Build EE 1571 — demo110 producer harness BUILD (EE 1570 diagnosis of Jenkins #116) — RESULT

## Verdict
- **BUILD COMPLETE, committed + pushed.** Fresh tree demo110 copied from demo109 on exo head `e5c75c2c74b419b3a4688e62c2635675e258c22a`; harness-only, ONE change in `builds/demo110/cdp_test3.mjs`: the slope-probe carve leg's entry hp is pinned to full immediately after the `teleportTo(terrain.steep)` and before the `foxSnapBefore` capture, exactly as prescribed in §6 of `diagnosis-ee1570-j116-slope/RESULT.md`. No game-code changes. Unit hub-side **1938 passed / 0 failed** (exactly as expected). Committed on exo as `75a50f867b8ad130fa1296c87c2ed81366c877ce` and pushed (never forced); ls-remote read-back matches; tracked-dirty 0 after.
- **No e2e / no Jenkins trigger this tick** (BUILD tick), no NF_SHIP_EE stamp, no staging, no awsbox contact, no PR merges.
- **Next step: item returns to CONSUMER RE-GATE with ONE Jenkins trigger on demo110; F-GAME-87 remains PENDING SHIP** (landed on exo at e5c75c2, carried by demo109/demo110; the #116 failure was charged to the demo109 consumer build's harness state, not the feature).
- Evidence class: **read-back** (hub files, hashes, unit output, git push + ls-remote). Scripts/outputs in this directory: hub-recon.sh/recon.out, hub-inspect.sh/inspect.out, hub-build.sh/build.out, hub-verify.sh/verify.out, hub-unit.sh/unit.out, hub-commit.sh/commit.out (each with its run-*.sh wrapper).
- Timing: recon/inspect/build/verify/unit executed at EE 1571 (hub clock 2026-11-29T15:14:05–15:14:51-06:00); the commit phase landed at EE 1572 (15:18:17-06:00) — recorded plainly. No stamp was applied to any build.

## 1. Recon (hub-side, aletheia-core, recon.out) — ALL MATCH, no stop condition
- Fetch exit 0; branch `exo`; HEAD == origin/exo == ls-remote == `e5c75c2c74b419b3a4688e62c2635675e258c22a` — matches the expected head exactly.
- Tracked dirty: **0** (untracked only the pre-existing set: builds/demo28/, demo74/, demo75/, demo76/, hub-verify-ee1080-readonly.sh).
- demo110 absence re-verified: NOT on exo HEAD (`git ls-tree`), directory did not exist, absent from every hub git worktree's builds/ (full worktree scan in recon.out), absent from every remote branch (branch scan found none; `git ls-remote origin` shows no demo110 line).
- demo109/index.html sha256 `4bcd3c323545c9654a18f13a04a636f125dfb0100f00e4c34e249e97bceb4213`; valued `NF_SHIP_EE:1562` exactly 1×.

## 2. The one change — builds/demo110/cdp_test3.mjs ONLY (inspect.out, build.out, verify.out)
The anchor (demo109 L2114, the slope leg's `teleportTo`) matched exactly 1 occurrence before applying (python, abort-on-mismatch). Unified diff demo109→demo110: 15 lines total, **+6 / −0, one hunk** — five comment lines plus the single pin line, inserted at demo110 L2115–2120, immediately after the teleport (L2114) and before both the token setItem and the `foxSnapBefore` capture (now L2127):

```js
await evalJs("NOVA_FOX3.state.hp = NOVA_FOX3.state.maxHp; NOVA_FOX3.state.dead = false;");
```

- This follows the harness's existing evaluate idiom in the same file (e.g. demo109 L215 `await evalJs("NOVA_FOX3.state.gravDir = 1;")` — a direct `NOVA_FOX3.state` field write through `evalJs`), and `NOVA_FOX3.state` is the game's live state object, so the write lands on the real fox. The direct write was used as prescribed; the fallback full-restore idiom was **not** needed (the write's placement is read-back-verified in verify.out's context dump, and the existing `foxSnapBefore` snapshot will verify hp=20/20 in any future gate run's failure detail).
- The assertion `/PASS\s+crossed/.test(slopeOut)` is byte-unchanged (demo110 L2155, present in verify.out as an unchanged line outside the single diff hunk); `foxSnapBefore`/`foxSnap` captures are byte-unchanged; no other harness change; no game code touched.

## 3. Byte-identity evidence (verify.out)
- `diff -rq builds/demo109 builds/demo110`: **only cdp_test3.mjs differs**.
- sha256 identical demo109 vs demo110:
  - game3.js `bcdcbc0f6c373dc563e321b5f267b13f25c9aa5ba66d3df85df805919f2ae233`
  - world.js `c18b59ff31877f797e6dfab0961879a6826823b69e9cf1f2e6c1d17a44265146`
  - test3.mjs `61fd3e4f66d6cbff1e346aafeea19817bf41301bbe1d4a72dccaabceb8536fb3`
  - build3.py `9e8757976c29bde3bcc39b481ae8de3c64b52dfeab006d99d1e248c08bd7d2dc`
  - index.html `4bcd3c323545c9654a18f13a04a636f125dfb0100f00e4c34e249e97bceb4213`
  - page3.html `0a540f97cfd6a6a440e82501782abbfbfdd0e35e2dd30789b2849ec69c06cf1b`
- `node --check builds/demo110/cdp_test3.mjs`: exit 0, clean.
- demo110/index.html valued token `NF_SHIP_EE:1562` occurs exactly 1×, unchanged — not stamped this tick.

## 4. Unit (hub-side, demo110, unit.out)
- `node test3.mjs` exit 0 — **1938 passed, 0 failed** (exactly the expected count for a harness-only build; the F-GAME-87 pins are green in the tail).

## 5. Commit + push (commit.out)
- `git add builds/demo110` — 1339 files staged, 0 files outside builds/demo110/.
- Commit: `75a50f867b8ad130fa1296c87c2ed81366c877ce` — "demo110: producer harness build EE1571 - slope-probe entry hp pin to full before foxSnapBefore (EE1570 diagnosis of Jenkins #116)" (1339 files changed, 2,121,191 insertions — the new tree, same shape as prior harness-build commits).
- Push: `e5c75c2..75a50f8 exo -> exo`, push_exit=0, never forced. ls-remote read-back: `75a50f867b8ad130fa1296c87c2ed81366c877ce refs/heads/exo` == HEAD. Tracked dirty after: 0.

## 6. Deviations
- None in scope, strings, or outcomes. One plain note: the commit phase executed at EE 1572 although the tick/directory are named EE 1571 (see Verdict timing note).

## 7. Not done, by design
- No Jenkins trigger, no e2e, no consumer re-gate, no staging, no awsbox contact, no webroot install, no PR merges, no force-push. Rulings preserved: the Lance stays unruled/dormant, token parameters (n)/(o) keep draft behavior, price is $6 via Gumroad only — nothing here touches them.
