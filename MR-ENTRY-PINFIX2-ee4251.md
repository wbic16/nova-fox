# MR-ENTRY — PINFIX2 (EE 4251) — producer branch, merge-ready

- Producer only: pin-module BG-guard fixes composed FRESH on
  origin/exo abba834a0790962a44fc17c6113cffcb4a376ca4. No merge,
  no stamp, no ship. Supersedes the composition plan for
  ee4239-pinfix (032b952), which is NOT merged by this branch;
  its surviving edits are re-applied here on the current exo text
  per reverify-pinfix-ee4248/RESULT.md.
- Problem: on exo alone, unit was 4659 passed / 5 failed — five
  guard-on-baseline (BG) checks failed because each row's G pin
  asserted surfaces introduced AFTER the pristine demo368
  baseline, so G could never pass on demo368.

## The five edits (each in BOTH copies: repo root + builds/demo369/)

1. row35all6-pins.mjs PIN-R35-G — BG-safe completeness
   re-expression (old pinfix edit 4), rebased onto PR #50's
   current (77 records) text: the count-equality clause is
   replaced by completeness of the shipped set (all 75 baseline
   design ids still present in M4_ROWS — true on demo368 and
   in-tree, fails if any shipped record is dropped). Rationale
   comment updated: the exact in-tree total pinned by
   PIN-M4-rows in test3.mjs is now 77 (incl. Row 80 the hang
   and Row 84 the landed strike), not 76. NOTE: on exo the two
   copies differed before this edit (PR #50 touched the demo369
   copy only); this edit restores them byte-identical.
2. row37shape-pins.mjs PIN-R37-G — unchanged from old pinfix
   edit 5 (RE-PINNED EE 4239): keeps sfx.uiSound("press"); other
   clauses are the demo368-true const STROKE_FADE_MS = 1800;
   and the M4_ROWS[37] seam:null record line.
3. row96tati-pins.mjs PIN-R96T-G — unchanged from old pinfix
   edit 6 (RE-PINNED EE 4239): the two verified count clauses
   only — m5Seam(96, "ui", "dodge") x2 and
   m4Touch(96, { kind: (m|best).kind }) x2; step-slice clauses
   dropped with reason comment.
4. row14glyph-pins.mjs PIN-R14G-G — old pinfix edit 7 rewrite
   (RE-PINNED EE 4239): baseline-true clauses only — the now
   read (scent S-COLD, glyph FILL) + recipe non-null +
   function ba2AppendSection( / ba2RenderWorld( presence; the
   mid aging clauses and the NOTCH-literal clause are dropped
   with reason comment. Composed UNDER PR #50's added
   PIN-R14G-3 pin, kept intact; no test3 change (R14G LEGS
   already include -3 on exo).
5. row84tati-pins.mjs PIN-R84T-G — NEW BG fix (RE-PINNED
   EE 4251): rewritten to baseline-true clauses only. The
   original G read the row84StepHalo slice
   (step.includes("row84FlashHex(m.kind)")), which is empty on
   pristine demo368 (row84StepHalo/row84FlashHex arrived with
   the Row 84 ship, after the baseline). The step-slice clause
   is dropped with reason comment; G now guards the shared
   S-DANGER hit-heat clauses the sibling PIN-R84-G guards
   (RED_HOT = STRUCK_AIR_SCENT #ff2418, the 0.55/0.85 lerps,
   the 700 ms heat — passing on demo368 via PIN-R84-BG) and
   the So record m5Seam(84, "own") for a Bouncer in
   m5LandedStrikeRows. PIN-R84T-3 still grades row84StepHalo
   in-tree.

## The three DROPS (absorbed; NOT in this branch)

- Old pinfix edit 1 (game3.js Row 28 comment reword) —
  ABSORBED by PR #51 (merge abba834): its reword removes the
  sfx. / m5Seam(28, literals from the comment; P12 Q4 GUARD
  and PIN-CL1-28 pass on exo alone.
- Old pinfix edit 2 (test3.mjs PIN-M4-rows 75 -> 76) —
  ABSORBED AND SUPERSEDED by PR #50 (merge c9b4e54): DESIGN_ROWS
  now enumerates 77 (75 + Row 80 + Row 84) and PIN-M4-rows
  passes on exo alone. The pinfix 76 version would regress it.
- Old pinfix edit 3 (test3.mjs longears syncLE slice narrowing) —
  ABSORBED IN EFFECT by PR #51: its Row 80 comment reword
  removed the offending "hum" from the scan's range; the
  longears no-reuse check passes on exo alone with the
  original slice.

## No rebuild leg

No game3.js edit survives (edit 1 dropped), and the pin
modules are loaded by the test harness, not inlined into the
build — so no _built_module3.mjs / index.html / lite.html
rebuild is needed or made by this branch.

## Verification (this branch, hub-side)

- Standalone BG: all five G pins PASS on pristine demo368,
  all their leg pins FAIL there; all pins PASS in-tree.
- Unit suite (builds/demo369 layout, node test3.mjs): see the
  producer RESULT for the measured counts.
