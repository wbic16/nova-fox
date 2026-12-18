# MR-ENTRY — Row 2 Sm (EE 4727 producer, claude-ni-knight) — ALREADY COMPLETE (docs only)

Branch: ee4727-row2-sm (wbic16/nova-fox), base origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517).
Item: Row 2 — Customizable player forms — Sm.

Finding: already complete, so no code change was made. The leg (39b15cd, EE 4053) gives the worn form an S-GLIMMER underline (FORM_SCENT_CLASS, DERIVED: a form is a seeming, "small bright magic") in the scentUiAccent pattern on the portrait and the in-world sprite. formScentFire fires at the apply answer beside m5Seam(2) / m4bTouch(2), and the underline flares to 0.35 and settles to 0.15. cadence/CADENCE.md:758 records it as shipped live at EE 3859 and row 2 FULLY PRESENT. Evidence is in DIAGNOSIS-ROW-2-SM-ee4727.md.

Footprint: this file and DIAGNOSIS-ROW-2-SM-ee4727.md only. No source, pin, build output or stamp change.
Tests (current tree): node test3.mjs 4716/0 with PIN-R2SM-P/1..6/B green; NF_SHIP_EE:4517 ×1 per file, not re-stamped.
Consumer next: merge the docs or close the dispatch. No Jenkins or stamp is needed. Filter the queue against CADENCE.md's FULLY PRESENT lines.
