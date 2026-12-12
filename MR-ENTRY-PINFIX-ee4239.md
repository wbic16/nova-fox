# MR-ENTRY — ee4239-pinfix: pin/comment-only fix for the 8 merge-lane pin collisions

- Producer branch `ee4239-pinfix`, EE 4239, 2026-12-12. Base: origin/exo
  `9c90e73fc90dbdcdd1b075541e38a1f6bf46c51f` (EE 4213 stamp tip, incl. PR #47 Row 14).
- Spec: DIAG-PIN-COLLISIONS (EE 4236–4238),
  `~/workspace/nova-fox-restructure/diag-pin-collisions-ee4236/DIAGNOSIS.md`.
- Pin/comment-only. NO game-behaviour change; the only game-source edit is a
  comment reword. Producer does not stamp, ship, deploy, or fire Jenkins —
  the Row 75 consumer ship consumes this branch.

## Edits (per DIAGNOSIS fix spec 1–7)

1. `builds/demo369/game3.js` — Row 28 header comment (ROW28SMTA-BEGIN block)
   reworded: the literals `sfx.` and `m5Seam(28,` removed from the comment
   prose ("(the captainRoar player, the M5 "own" record)"). Clears P12 Q4
   (GUARD) and PIN-CL1-28. Built files regenerated (build3.py + --lite):
   game3.js / index.html / _built_module3.mjs / lite.html each carry the same
   one-line change; NF_SHIP_EE:4213 still x1 (producer does not re-stamp).
2. `builds/demo369/test3.mjs` PIN-M4-rows — `80` added to DESIGN_ROWS,
   count 75 -> 76, label updated. Row 80's M4 record (PR #42) is legitimate.
3. `builds/demo369/test3.mjs` longears — the `syncLE` slice narrowed to the
   `syncLongEars` function body only (stops at its closing brace, not at
   `syncMonsterMeshes`); RE-PINNED comment inline. Clears the longears
   no-reuse failure (the ROW80_HANG header's "hum" sat between the two
   functions, outside syncLongEars).
4. `row35all6-pins.mjs` (root + demo369) PIN-R35-G — see DEVIATION below.
5. `row37shape-pins.mjs` (root + demo369) PIN-R37-G — RE-PINNED EE 4239:
   rewritten to demo368-true shipped surfaces only (STROKE_FADE_MS = 1800,
   the M4_ROWS[37] seam:null record line, `sfx.uiSound("press");`). The
   original clauses (row37TrailStrokeStyle / row37Touch) were introduced by
   the ROW-37-TOSM ship (EE 3963), after pristine demo368, so G could never
   pass on the named baseline. Reason comment in the module.
6. `row96tati-pins.mjs` (root + demo369) PIN-R96T-G — RE-PINNED EE 4239:
   rewritten to the two verified count clauses only (m5Seam(96,"ui","dodge")
   x2, m4Touch(96,{kind:(m|best).kind}) x2 — true on demo368 and in-tree).
   The dropped step-slice clauses read row96StepScatter, introduced by the
   Row 96 Sm ship after demo368. Reason comment in the module.
7. `row14glyph-pins.mjs` (root + demo369) PIN-R14G-G — RE-PINNED EE 4239:
   rewritten to baseline-true clauses only (the `now` read: scent S-COLD,
   glyph FILL; plus recipe/section presence). The dropped `mid` aging
   clauses and the NOTCH-literal clause restated leg behaviour graded by
   PIN-R14-2 / PIN-R14G-1 and are absent on demo368. Reason comment in the
   module.

## DEVIATION from the literal spec, item (3) — recorded plainly

DIAGNOSIS #5 prescribed PIN-R35-G `length === 75` -> `=== 76` with the label
"(76 records)". Applied literally, unit went 4655/1: PIN-R35-BG failed,
because PIN-R35-BG requires this same G to PASS on pristine demo368, whose
shipped M4 set is 75 records — no single count equality holds on both trees
(the diagnosis treated R35-G as a mechanism-A stale pin and missed its BG
coupling). Resolution, same class and no weaker in composition: the clause
is re-expressed as completeness of the shipped set — every one of the 75
baseline design ids still present in M4_ROWS (true on demo368 and in-tree;
fails if any shipped record is dropped) — while the exact in-tree total of
76 (incl. Row 80) is pinned by PIN-M4-rows in test3.mjs (edit 2 above). The
label reads "(all 75 records of the shipped set still present)" and a
RE-PINNED comment in the module records this deviation and its reason.

## Verification (hub, aletheia-core, ~/nf-repo)

- Collision check EE 4239: no consumer/e2e/Chrome processes, ports
  9532/9533 free, HEAD == origin/exo == ls-remote == 9c90e73 at branch start.
- Live build before: fox.phext.io 11,071 B, sha256
  8ae2d1ac8abc3fd0ce461eaa544b229a875481d4649458e18c8d1dd35502f40f,
  NF_SHIP_EE:4213 x1.
- Unit suite (`node test3.mjs`, builds/demo369 layout, all 10 baselines
  present): **4656 passed / 0 failed**, twice consecutively (4648+8 vs the
  EE 4237 diagnosis run).
- Baseline BG behaviour, modules run standalone against pristine demo368:
  row37shape 0/1/2 FAIL + G PASS; row96tati 0/1/2 FAIL + G PASS;
  row14glyph 0/1/2 FAIL + G PASS; row35all6 0–7 FAIL + G PASS.
- `node --check` clean on every edited file.
