# MR-ENTRY — Row 7 To+Sm+Ta (EE 4730 producer, claude-ni-knight) — presence fix: the music's touch is keyed to the transition

Branch: ee4730-row7-tosmta (wbic16/nova-fox), base origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517).
Item: Row 7 — Music wiring MW-1..MW-4 — To+Sm+Ta. All three legs are already shipped (27e3bc7, EE 4173; CADENCE.md:890 FULLY PRESENT). This return is the strengthening diff the brief requires.

Change: the To leg used to sound one record touch (M8 / A7 / 0.4) on every transition. It is now keyed to the transition. row7TransitionTouch(from, to) scales the force by the Q5-weight move (DERIVED: 0.4 × (1 + Δ/6) — BASE→BOSS 0.6, BOSS→BASE 0.2, level 0.4) with the same material and action. row7MusicTransition passes the state it leaves, and the new NOVA_FOX3.musicTouch7 hook exposes the touch. Sm, Ta, Q5, the engine, and the null M4 / M4B / BA-2 records are unchanged (named deviation in the diagnosis).

Files: builds/demo369/game3.js (+27 −3), test3.mjs (+21), row7touchx-pins.mjs (new, + root copy), and rebuilt index.html / _built_module3.mjs / lite.html (LOADER hash).
Tests: pristine 4716/0, this tree 4722/0 ×2 (PIN-R7X-0..2/G/B/BG). The shipped PIN-R7-* pins are all green. node --check clean ×4. NF_SHIP_EE:4517 ×1 per file, unstamped.
Consumer next: merge, unit (expect 4722/0), Jenkins, stamp, deploy. Expected play read: entering a fight touches harder than leaving one; NOVA_FOX3.musicTouch7() names from / to / motion / force.
