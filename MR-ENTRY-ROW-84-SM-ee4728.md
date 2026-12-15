# MR-ENTRY — Row 84 Sm (EE 4728 producer, claude-ni-knight) — ALREADY COMPLETE (docs only)

Branch: ee4728-row84-sm (wbic16/nova-fox), base origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517).
Item: Row 84 — F-GAME-122 the Bouncer can be attacked — Sm.

Finding: already complete, so no code change was made. The leg (31015dd, EE 4068) makes a landed strike on the Bouncer flash a brass S-METAL #ffa726 halo at the struck body. row84StruckScent fires from m5LandedStrikeRows, and row84StepHalo draws it in syncMonsterMeshes, apart from the shared S-DANGER heat. cadence/CADENCE.md:807 records it as shipped live at EE 3896 and row 84 FULLY PRESENT. Evidence is in DIAGNOSIS-ROW-84-SM-ee4728.md.

Footprint: this file and DIAGNOSIS-ROW-84-SM-ee4728.md only. No source, pin, build output or stamp change.
Tests (current tree): node test3.mjs 4716/0 with PIN-R84-0..5/G/B/BG green; NF_SHIP_EE:4517 ×1 per file, not re-stamped.
Consumer next: merge the docs or close the dispatch. No Jenkins or stamp is needed. Filter the queue against CADENCE.md's FULLY PRESENT lines.
