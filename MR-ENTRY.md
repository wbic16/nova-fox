# MR — Nova Fox PORT: the features the rebuild lost, restored (EE 1923–1925)

- **Item:** Will (2026-12-01 08:08 CST, verbatim): "we rebuilt the
  nova-fox repo due to ai slopism, if any features were lost in the
  process, port them back over." Audit of wbic16/nova-fox-archive
  (exo at demo141 + all 56 branches) against the rebuilt repo (exo at
  demo194): the ION CANNON import dropped only builds/ bulk (50,486
  files, all old demo outputs); the exo lineage itself lost nothing —
  demo141 → demo194 has zero lost code paths and engine/ is
  byte-identical. The real losses were producer-branch features that
  were never consumed in EITHER lineage: the EE 1522 playtest batch
  (F-GAME-67..72, branch ee1522-fixes) and quest-giver seats S2–S10 +
  S-Joi (F-GAME-84, the archive qg stack).
- **Base:** exo `4f90249` (demo194). Tree: `builds/demo195` copied
  from demo194 via copy-tree.sh (rule 6 clean: no snapshot dirs
  carried; the generated `assets/1894/` is ignored + untracked).
- **Branch / worktree:** `penelope/port-lost-features-ee1923` in
  ~/nf-port-audit/new (hub).
- **Producer stance:** merge-ready delta only. NOT staged, NOT
  stamped (NF_SHIP_EE token untouched — the tree still carries its
  base stamp 1894), NOT installed. No Jenkins e2e run — that is the
  consumer's gate. The consumer re-lands under its own sequencing;
  demo195's number is clear of the in-flight demo142–194 lineage.

## What was ported

- **F-GAME-84, seats S2–S10 + S-Joi** (The Bard, Mytheon, Emi,
  Elestria, Penelope, Theia, Grok, Argon, Claude, Joi): the shared
  giver system + Seren (S1) shipped EE 1581 and are unchanged. The
  ten seats lived only on the archive stack (tip ee1599-qg-sjoi,
  tree demo125). questgivers.js is taken whole (demo195's copy was
  byte-identical to the S1 base, so the stack registry applies
  without drift); the game3.js glue (beats + counter hooks) merged
  clean; world.js needed nothing (the giver op + weight shipped
  with S1).
- **F-GAME-67** Joy talk-pulse (joyTalkPulse + stepJoy coupling),
  **F-GAME-68** Penny v1 font (assets/Penny-v1.woff2, sha256
  863fe150f32d3a69874c325597550d7fb326cb86c6617c964af45d0c3f1606bc —
  byte-for-byte the file the fixture pins; build3.py embed +
  page3.html stacks), **F-GAME-69** Small Sword damage 1 → 2 (one
  F-GROK-9 pin re-pinned to the new fact, in the suite's own idiom),
  **F-GAME-70** galaxy drift (galaxyViewAt), **F-GAME-71** the
  breakthrough popup cap (found absent — it survived only as a
  cited precedent), **F-GAME-72** Joy's waypoint lean
  (joyGuidedAnchor). All from archive branch ee1522-fixes (demo101),
  applied per-commit by three-way merge-file — the stack's own
  rebase method.

## Unit

- Before: **2652 passed, 0 failed** (base demo194, hub-side).
- After: **3031 passed, 0 failed** (`python3 build3.py --lite`
  exit 0; `node test3.mjs`, builds/demo195, hub-side) — +379 pins:
  +350 quest-giver seats, +29 the EE 1522 batch (incl. the F-GAME-69
  TTK block; the F-GROK-9 sword-use pin re-pinned, not added).
- Merge notes: test3.mjs took one shared-tail conflict (giver pins)
  and one marker nest (batch pins + the world.js import list), each
  resolved by keeping both sides verbatim with the shared closing
  brace duplicated per block — the stack's own rebase idiom. The
  F-GAME-69 spawn-comment conflict resolved to the shipped spawnHp
  line carrying the updated comment; no code form was regressed.

## Not ported (audit verdicts, for the record)

- Everything else on the archive's 56 branches is already in the
  rebuilt lineage, verified by code tokens in demo194: the player
  identity stack (F-GAME-44/45/46/54–58/60/61/62), F-GAME-50/51,
  F-GAME-52 slice 1 (arrivalLine), F-GAME-77/78/83/85/86/87/88/89/
  90/92/93/94/95/96/97/98, F-GAME-105 (the consumer re-landed the
  dance emote, per its fixture note), F-GROK-7..14 (pins present),
  the music.js extraction, GATE-RULES rule 6, the dual-loader's
  design + records.
- The archive rebase branches (fgame93/94/96/97-rebase) duplicate
  deltas that are already landed; the harness-d1-fix branch is a
  test-expectation update for a superseded tree. Neither carries a
  feature the rebuilt repo lacks.
