# MR-ENTRY — Row 26 Sm+Ta+Ti (EE 4736 producer, claude-ni-knight)

Branch: ee4736-row26-smtati (wbic16/nova-fox), base origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517).
Item: Row 26 — Player identity (F-GAME-45) — missing Sm, Ta, Ti (census EE 3080, PACKET-2). Genuinely open: no CADENCE line, no prior code.

Mechanism (on the board's "Your account" section, renderIdentity):
- Sm: S-GLIMMER = scentClassForBlock("CRYSTAL"), the identity's own recorded stuff (M4_ROWS[26] blockname:CRYSTAL; touch and smell agree). Hex from SCENT_CLASSES, worn via scentUiAccent on the token fill and the section's left rule.
- Ta: the M6 credit token (ANGULAR shield-hex), TURNed to the player's number on the twelve-step dial: ((n − 1) mod 12) × π/6, DERIVED.
- Ti: the record renews itself each EE since arrival (renewal count). Within the EE the token FILLs in staged twelfths (35 s each) and empties at each renewal. row26StepIdentity rides animate() beside row75StepGrid.
- renderIdentity calls row26RenderIdentity at both section writes. Play hook NOVA_FOX3.identity26.

Files: builds/demo369/game3.js (ROW26SMTATI pure block, ROW26-RUNTIME block, 2 render calls, 1 step line, 1 hook), test3.mjs (+21), row26smtati-pins.mjs (new, + root copy), and rebuilt index.html / _built_module3.mjs / lite.html (LOADER hash).
Tests: pristine 4716/0, this tree 4724/0 ×2 (PIN-R26-0..4/G/B/BG). Legs fail by name on demo368 and the guard passes. node --check clean ×4. NF_SHIP_EE:4517 ×1 per file, unstamped.
Consumer next: merge, unit (expect 4724/0), Jenkins, stamp, deploy, Rule 18 re-score of row 26 (expected FULLY PRESENT).
