# Producer Harness BUILD (return) EE 1595 — RESULT: PASS

## Verdict
**PASS — harness-only fix built in fresh tree demo123, unit fully green, committed and pushed to its branch. NOT merged to exo, NOT stamped, NOT staged.**
This updates the one stale e2e expectation that blocked the EE 1591 consumer build demo120 (Jenkins nova-fox-e2e #121, 264/1, new failure `clean UI: quest, score and sync lines are optional, off by default`). No game code changed. E2E was NOT run directly and Jenkins was NOT triggered — e2e is the consumer's gate on the next tick, which should re-gate this lineage and ship if green.

- Tree: **demo123** (fresh hub worktree `~/nf-harness-ee1595`, `cp -a` copy of builds/demo120)
- Branch: **ee1595-harness-d1-fix**
- Commit: **911f7764c4675c6279d716eb967c4286abba2037** (1452 files, all under builds/demo123/)
- Push verification: ls-remote `ee1595-harness-d1-fix` == local HEAD == 911f7764c4675c6279d716eb967c4286abba2037; ls-remote exo unchanged == 3f396ea1862615beb0f24f82f411e009e8d45131. Never forced, never pushed to exo head.
- Unit: **2058 passed / 0 failed** (hub-side `node test3.mjs` in demo123, exit 0 — exactly the expected count)
- NF_SHIP_EE: **1581 exactly once** in demo123/index.html — unchanged, unstamped (inherited from demo120)
- Completed EE: **1595**

## 1. Recon (recon.out) — PASS
- Hub `~/nf-repo`: HEAD == origin/exo == ls-remote == **3f396ea1862615beb0f24f82f411e009e8d45131** — head had NOT moved from the coordinator-verified value.
- Tracked-dirty 0. REBASE-NEEDED total across top-level *.md: **0**.
- demo120 present; NF_SHIP_EE:1581 exactly once.
- Tree number: full scan of all hub worktrees + `~/nf-repo/builds` + remote branches found demo121 and demo122 already taken (in other worktrees, e.g. nf-qg-s9 lineage); max demo number anywhere = 122. **demo123 was free everywhere** and was chosen (the brief expected demo121+ but directed verify-never-assume).

## 2. Exact edit (build.out) — ONLY builds/demo123/cdp_test3.mjs
Old check (line 1353 in demo120):
- Name: `clean UI: quest, score and sync lines are optional, off by default`
- Assertions: `#questline` display === "none" && `#scoreline` display === "none" && `#syncline` display === "none"

New check:
- Name: `clean UI: quest and score lines render by default, sync line is optional, off by default`
- Assertions: `#questline` display !== "none" && `#scoreline` display !== "none" && `#syncline` display === "none"

This is the D1-ruled behaviour (F-GAME-88 D1 un-gated #scoreline and #questline; #syncline remains extras-gated). Strength preserved: the check still asserts all three lines — default visibility of score+quest AND sync-line gating — not deleted, skipped, or weakened. No other check touched; no directly-coupled helper/assertion for this check exists elsewhere in the harness (neighbouring extras-toggle legs pass under D1 unchanged and were not modified).

Unified diff (only hunk):
```
-  check("clean UI: quest, score and sync lines are optional, off by default",
-    await evalJs("getComputedStyle(document.getElementById('questline')).display") === "none" &&
-    await evalJs("getComputedStyle(document.getElementById('scoreline')).display") === "none" &&
+  check("clean UI: quest and score lines render by default, sync line is optional, off by default",
+    await evalJs("getComputedStyle(document.getElementById('questline')).display") !== "none" &&
+    await evalJs("getComputedStyle(document.getElementById('scoreline')).display") !== "none" &&
     await evalJs("getComputedStyle(document.getElementById('syncline')).display") === "none");
```

## 3. Verification (build.out)
- `node --check builds/demo123/cdp_test3.mjs`: **OK**
- `diff -rq demo120 vs demo123`: **ONLY cdp_test3.mjs differs**
- Byte-identical to demo120 (cmp): game3.js, page3.html, world.js, economy.js, test3.mjs, index.html, _built_module3.mjs — all IDENTICAL. build3.py was NOT run (no rebuild needed / performed for harness-only).
- Unit hub-side in demo123: **2058 passed / 0 failed**, exit 0.
- demo120 and all staged/live trees were never edited.

## 4. Explicit non-actions
- Not merged to exo (exo head still 3f396ea, verified post-push).
- Not stamped (NF_SHIP_EE remains 1581, exactly once).
- Not staged; awsbox untouched.
- No Jenkins trigger; no direct e2e run.

## Evidence files (this directory)
RESULT.md, recon.out, inspect.out, build.out, commit.out, hub-recon.sh, hub-inspect.sh, hub-build.sh, hub-commit.sh, run-recon.sh, run-inspect.sh, run-build.sh, run-commit.sh. Hub-side unit log: /tmp/unit-ee1595.log on aletheia-core.

## Next step (consumer, not this tick)
A fresh consumer window re-gates the demo120 lineage with this harness fix (unit + ONE Jenkins nova-fox-e2e trigger against a build carrying the fixed cdp_test3.mjs); if the named failure set introduces no new names vs baseline, stamp + stage per the Consumer Gate Standard. THE MESA + F-GAME-88 D1 + F-GAME-77 XS-1 remain landed in exo (3f396ea, demo120) and PENDING SHIP until then.
