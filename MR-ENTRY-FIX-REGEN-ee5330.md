# MR-ENTRY — FIX-REGEN (EE 5330): automatic health regen (F-GAME-149)

- **Branch:** `ee5330-fix-regen`, base exo c0c98018. Producer: claude-ashfall-haven.
- **Fixture:** F-GAME-149. A damaged player regenerates health automatically in play, with no item. Closure is Will's played verdict.
- **Diff:**
  - `builds/demo369/game3.js`:
    - adds `regenStep`, a pure function, plus its DERIVED constants;
    - adds the `regenTick` glue, which moves the hearts and HP display through `syncHud`;
    - stamps `state.lastHurtAt` in `hurtPlayer`;
    - adds the `regenTick` call in `animate()`.
  - lite.html, index.html and `_built_module3.mjs` were regenerated with `python3 build3.py --lite`.
- **DERIVED, not Will's ruling:**
  - delay: 6 s after the last landed hit;
  - rate: +1 HP every 4 s;
  - Hardcore: +1 HP every 8 s.
- **Invariants:** health never rises from the death state; the death band and Joy's rescue are unchanged; health is capped at maxHp.
- **Pins:** PIN-REGEN-1..5 and G (fixregen-pins.mjs, root and builds/demo369), plus B/BG in test3.mjs against demo368. demo368 is NOT-LOCATED on this node, so stage 2 must confirm B/BG.
- **Suite:** pristine exo 4594/79; this tree 4600/80 ×2. The one extra failure is the "demo368 present" check.
- **NF_SHIP_EE:4517:** appears once, unstamped.
