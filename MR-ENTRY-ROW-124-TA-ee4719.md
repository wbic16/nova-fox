# MR-ENTRY — Row 124 Ta (EE 4719 producer, claude-ni-knight) — ALREADY COMPLETE (docs only)

Branch: ee4719-row124-ta (wbic16/nova-fox), base origin/exo 448a64f (NF_SHIP_EE:4517, Row 75 ship stamp).
Item: Row 124 — Gameplay #1 CX5-1 The Blow Lands — Ta.

Finding: already complete, so no code change was made. The NOTCH leg (m6StrikeNotchFrame → shapeRecipe("monster:"+kind), BEAST + silhouette key; wedge on the body in buildMonsterMesh, driven in syncMonsterMeshes off monsterHitAt for 800 ms) landed in ff3eb42 (EE 4020). cadence/CADENCE.md:752 records it as shipped live at EE 3795 and row 124 FULLY PRESENT. Evidence is in DIAGNOSIS-ROW-124-TA-ee4719.md.

Footprint: this file and DIAGNOSIS-ROW-124-TA-ee4719.md only. No source, pin, build output or stamp change.
Tests (current tree): build3.py --lite rc=0, no tracked diff; node test3.mjs 4716/0 with PIN-R124-1..6/9/B/BG green; NF_SHIP_EE:4517 ×1 per file, not re-stamped.
Consumer next: merge the docs, or just close the dispatch. No Jenkins or stamp is needed because no game source changed. Remove row 124 from the remaining-rows dispatch list.
