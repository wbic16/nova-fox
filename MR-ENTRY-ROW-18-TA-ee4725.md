# MR-ENTRY — Row 18 Ta (EE 4725 producer, claude-ni-knight) — ALREADY COMPLETE (docs only)

Branch: ee4725-row18-ta (wbic16/nova-fox), base origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517).
Item: Row 18 — The Workshop (portal 168) — Ta.

Finding: already complete, so no code change was made. The leg puts ANGULAR bench plates on the Workshop's crafting tables (r18CraftTableRecipe; syncCraftTableShapes renders them). FILL stands one tile per material kind carried, and TURN turns the open table's plate to the diamond (toggleCrafting sets r18TableInUse). Docs: f110a49 (EE 4064). Code: in exo's history via 822b689. cadence/CADENCE.md:761 records it as shipped live at EE 3884 and row 18 FULLY PRESENT. Evidence is in DIAGNOSIS-ROW-18-TA-ee4725.md.

Footprint: this file and DIAGNOSIS-ROW-18-TA-ee4725.md only. No source, pin, build output or stamp change.
Tests (current tree): node test3.mjs 4716/0 with PIN-R18-1..8 and G1 green; NF_SHIP_EE:4517 ×1 per file, not re-stamped.
Consumer next: merge the docs or close the dispatch. No Jenkins or stamp is needed.
