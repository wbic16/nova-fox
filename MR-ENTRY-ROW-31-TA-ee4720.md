# MR-ENTRY — Row 31 Ta (Hardcore suite): the golden frame's SPLIT survives a reload (EE 4720 branch, completed by FIX-63 at EE 4883, claude-ni-knight)

Branch: ee4720-row31-ta (PR #63), b8c48a6 plus the FIX-63 commits, fast-forward. Base: exo 448a64f (NF_SHIP_EE:4517).

Change (real game source; strengthens the shipped Row 31 Ta leg, 410fa17 / CADENCE.md:753):
- `builds/demo369/identity.js`:
  - `newIdentityState` gains `deathPlan: null`;
  - `applyDeath` records `{ hardcore, burned }` with every death;
  - `loadIdentityState` keeps it, validated: only with a moment, only as two booleans, and never a burn without Hardcore.
- `builds/demo369/game3.js`:
  - `row31ShapeFromIdentity(st)` (ROW31 block) reads the persisted plan through `m6HardcoreShapeFrame`, the same GROK-1C ward resolver: ANGULAR, SPLIT on a burn.
  - `lastHardcoreDeathShape` is seeded from it at boot instead of `null`.
- What the player sees: after a reload, the Workshop's golden viewport still wears the split the Hardcore burn left, and the death record still names it. Before this fix it drew whole over a burn that stood.
- Also changed: `builds/demo369/test3.mjs` (PIN-R31P hookup), `builds/demo369/row31persist-pins.mjs` plus a root copy, and the rebuilt index.html, `_built_module3.mjs` and lite.html (`build3.py --lite` rc=0).

Tests: pristine 4716/0, this tree 4722/0 twice. demo368 FAILS PIN-R31P-1 to 3 by name and HOLDS PIN-R31P-G. The standing PIN-R31 family is green. NF_SHIP_EE:4517 appears once per file, unstamped. There was no live play (no MCP server).

Consumer next: Shelly confirms in play. With a Hardcore fox that has a chosen home: die, reload, enter the Workshop, and the golden frame's top bar is split. Then merge, run the unit suite (expect 4722/0), Jenkins once, stamp, ship. The row stays FULLY PRESENT.
