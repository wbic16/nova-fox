# MR-ENTRY — Row 84 Sm (EE 4728 producer, claude-ni-knight) — presence fix: the struck Bouncer's halo is row 84's own

Branch: ee4728-row84-sm (wbic16/nova-fox), base origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517).
Item: Row 84 — F-GAME-122 the Bouncer can be attacked — Sm (Will's EE 4728 addendum: a game-source diff, not docs only).

Change: row84StepHalo (game3.js, ROW84-RUNTIME) hides Row 55's generic struck halo on the same body while Row 84's 450 ms flash is live. Row 55's code is untouched, and its tail shows after. It also records row84StruckLast, exposed by the new NOVA_FOX3.struck84 play hook.
Why: both halos fired on every landed Bouncer strike as additive S-METAL disks. Together they ran past SCENT_HALO_CAP 0.85 (1.012 at 3 blocks, 1.35 at 8+), and Row 55's wider steady disk masked Row 84's SHRINK, so the row's own flash did not read as its own.

Files: builds/demo369/game3.js (+15 −1), test3.mjs (+22), row84yield-pins.mjs (new, + root copy), and rebuilt index.html / _built_module3.mjs / lite.html (LOADER hash). These docs supersede the earlier docs-only commit on this branch.
Tests: pristine 4716/0, this tree 4722/0 ×2 (PIN-R84Y-0..2/G/B/BG). Existing Row 84 and Row 55 pins all green. node --check clean ×4. NF_SHIP_EE:4517 ×1 per file, unstamped.
Consumer next: merge, unit (expect 4722/0), Jenkins, stamp, deploy. Expected play read: one brass halo per landed Bouncer strike, shrinking over 450 ms; NOVA_FOX3.struck84() reports row55Yielded true.
