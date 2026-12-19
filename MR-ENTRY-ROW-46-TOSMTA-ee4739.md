# MR-ENTRY — Row 46 To+Sm+Ta (EE 4739 producer, claude-ni-knight)

Branch: ee4739-row46-tosmta (wbic16/nova-fox), base origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517).
Item: Row 46 — F-GAME-87 Joy hum cue — missing To, Sm, Ta (census EE 3080, PACKET-3). Genuinely open: no CADENCE line, no prior code. Ti (humPhraseStep) untouched.

Mechanism (the cue's own stuff, DERIVED: Joy's recorded octahedron core is a crystal's form → CRYSTAL):
- To: row46HumTouch, impactRecipe(M8 glimmer, A7, 0.3), at the first note of each sounding hum episode, on the line after humTone in humTick; counted in sfx.stats.r46TouchRows.
- Sm: S-GLIMMER = scentClassForBlock("CRYSTAL"), hex from SCENT_CLASSES via scentUiAccent on the hum mark.
- Ta: shapeRecipe("joy") (ROUND, octahedron-torus), FILL in twelfths of the notes sung over the 16-note episode cap. Drawn as the ba2-46 round mark in #bottombar while the hum sounds ("Joy hums · k/16"), hidden at the episode's end or on a hush.
- row46StepHum rides animate(). Play hook NOVA_FOX3.humCue46. M4_ROWS[46] / M4B_ASSIGN[46] seam:null are unchanged (guard-pinned).

Files: builds/demo369/game3.js (+151), test3.mjs (+21), row46tosmta-pins.mjs (new, + root copy), and rebuilt index.html / _built_module3.mjs / lite.html (LOADER hash).
Tests: pristine 4716/0, this tree 4724/0 ×2 (PIN-R46-0..4/G/B/BG). Legs fail by name on demo368 and the guard passes. node --check clean ×4. NF_SHIP_EE:4517 ×1 per file, unstamped.
Consumer next: merge, unit (expect 4724/0), Jenkins, stamp, deploy, Rule 18 re-score of row 46 (expected FULLY PRESENT). There is a trivial textual neighbour with the unmerged ee4736-row26-smtati (adjacent hook and step lines).
