# MR-ENTRY — Row 10 Sm+Ta+Ti (EE 4734 producer, claude-ni-knight) — presence fix: every named portal code draws its own glyph

Branch: ee4734-row10-smtati (wbic16/nova-fox), base origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517).
Item: Row 10 — Portal codes from CYOA — Sm+Ta+Ti. All three legs are already shipped (bc54e1d, EE 4186; CADENCE.md:892). This return is the strengthening diff the brief requires.

Change: row10PortalShapeFrame's twelfths were the digit sum capped at 12, so 666 / 867 / 539 / 168 all drew the same full ba2-10 glyph (pristine exo: [12,12,12,8,12]). The sum is now read on the twelve-segment dial with wrap (DERIVED: ((sum − 1) mod 12) + 1), so the five named codes fill 6 / 9 / 5 / 8 / 3: five distinct glyphs. Family, verb, Sm, Ti and the doCross wiring are unchanged.

Files: builds/demo369/game3.js (+8 −1), row10smtati-pins.mjs (PIN-R10-2 expectations updated, tree + root copies), row10dial-pins.mjs (new, + root copy), test3.mjs (+21), and rebuilt index.html / _built_module3.mjs / lite.html (LOADER hash).
Tests: pristine 4716/0, this tree 4721/0 ×2 (PIN-R10D-0/1/G/B/BG, PIN-R10-2 updated). All other Row 10 pins green. node --check clean ×5. NF_SHIP_EE:4517 ×1 per file, unstamped.
Consumer next: merge, unit (expect 4721/0), Jenkins, stamp, deploy. Expected play read: crossing 666 and 867 leaves visibly different glyph fills; NOVA_FOX3.portalShape10() reports twelfths 6 / 9.
