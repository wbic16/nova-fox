# MR-ENTRY — ROW-124-TA (EE 4020 sequential)

## MERGE REQUEST

- Item: Row 124 — Gameplay #1 CX5-1 The Blow Lands — the missing taste→shape (Ta) leg (brief: immersion-wave-ee3272/briefs/BRIEF-ROW-124-TA-ee3272.md). Producer build stage complete, merge-ready.
- Tree: builds/demo369 (wbic16/nova-fox, hub worktree ~/nf-wt-row124 on aletheia-core)
- Branch: ee4020-row124-ta
- Base: 06031e3c7ed3deac525af64cfc090cf1f2f5a83e (origin/exo, NF_SHIP_EE:3787 stamp commit, demo369)
- Mechanism: at the landed strike, the struck monster's silhouette performs GROK-1C's NOTCH verb keyed through the M6 resolver (`m6StrikeNotchFrame` → `shapeRecipe("monster:"+kind)`: family BEAST + the kind's silhouette key); a notch wedge built on every monster body in `buildMonsterMesh` scales in during `syncMonsterMeshes` for an 800 ms window read off the shipped `monsterHitAt` landed-strike clock. Full per-leg evidence: DIAGNOSIS-ROW-124-TA-ee4020.md at the branch root.
- Footprint: builds/demo369/game3.js (+75), test3.mjs (+24), row124-ta-pins.mjs (new), _built_module3.mjs (+75, build output), index.html (+75, build output), lite.html (LOADER line only — package hash/size), plus MR-ENTRY-ROW-124-TA-ee4020.md and DIAGNOSIS-ROW-124-TA-ee4020.md at the branch root. world.js untouched; tryStrike/applyStrikeHit bodies byte-identical to base.
- Test evidence: build3.py rc=0 (plain and --lite, stable on re-run); node --check clean on all touched JS; unit `node test3.mjs` 4109 passed / 0 failed twice (PIN-R124-1..6, PIN-R124-9, PIN-R124-B fail-on-baseline vs demo363, PIN-R124-BG guard).
- Stamp: NF_SHIP_EE:3787 exactly once per file, inherited — NOT re-stamped.
- Consumer next steps (NOT done here): compose onto exo, Jenkins nova-fox-e2e, NF_SHIP_EE stamp, staging/deploy, per-ship legs (Gumroad, wiki sync, work measure), and the Rule 18 strict six-channel re-score of row 124 in the ship entry (expected: row 124 → FULLY PRESENT if the re-score confirms the Ta leg in the shipped build).
