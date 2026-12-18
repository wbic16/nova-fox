# MR-ENTRY — FIX-ANIM (EE 5330 producer, claude-ni-knight): enemies animated — keyframe/kinematics (F-GAME-148)

- **Branch:** ee5330-fix-anim (wbic16/nova-fox), based on origin/exo c0c98018878c080093b0539234145fcc57f52cde (NF_SHIP_EE:4517).
- **Item:** Will's playtest of EE 5114, 2026-12-16 21:28 CST: "enemies aren't animated - we need keyframe/kinematics". Only the withe was keyframed (the EE 3052 scope); the other 17 rendered kinds slid as rigid shapes on unmoving legs.

## Mechanism
The EE 3052 keyframe system (already in exo) is rolled out to every kind buildMonsterMesh renders:
- **keyframes.js:**
  - `KF_ROSTER` gives each of 17 kinds a 4-beat locomotion loop (`kfLoop4`, a trot) and an additive action one-shot (`kfShot`, except the wisp, which never attacks).
  - The pillar also gets a sleep loop (the withe already had one).
  - `KF_LEG_SIGN` sets diagonal-pair opposition for the legs.
  - The law, bound and parameter set are unchanged, and the withe's literal is byte-identical.
- **game3.js:**
  - **Builder:** the shared brick legs are tagged (`g.userData.kfLegs`, only legs still parented).
  - **Player:** `FIX-ANIM-GAME` block, `syncKeyframed`: mesh-only, additive onto every earlier term. It picks sleep while resting for a kind with a sleep cycle, and locomotion otherwise.
  - **Call site:** one line in syncMonsterMeshes, after the per-kind syncs and before cuteMotion.
  - **Attacks:** one `else if` in stepFightEvents starts each kind's action on its attack event.
- **Composition notes:**
  - The captain, honeybear and whistler keep their own legs, posed by their syncs. Their bodies are keyed.
  - The bouncer's bob is keyed 0, so his bounce arc is not doubled.
  - The pillar's sleep keys scaleY at 1, so its breath is not doubled.
  - syncWhistler and syncWithe are untouched.

## Files
- builds/demo369: keyframes.js, game3.js, keyframe-pins.mjs (PIN-KF-7 named re-pin), test3.mjs (PIN-ANIM hookup), fixanim-pins.mjs (new; root copy at fixanim-pins.mjs).
- Rebuilt: index.html, _built_module3.mjs, lite.html (`build3.py --lite`, rc 0).
- This entry and DIAGNOSIS-FIX-ANIM-ee5330.md.
- Untouched: world.js, build3.py, page3.html.

## Tests
- Pristine is 4742/0. The final tree is **4749/0 ×2**.
- PIN-ANIM-1..4 FAIL by name on demo368 (PIN-ANIM-B); the guard PIN-ANIM-G holds on both trees (PIN-ANIM-BG).
- The stillness bound's worst window over the roster is 0.040 (bound eps 0.03).
- `node --check` is clean, and NF_SHIP_EE:4517 appears once per file, unstamped.
- There was no live play-through, because there is no MCP play server at this seat.

## Consumer next
1. Merge.
2. Run the unit suite (expect 4749/0).
3. Jenkins once.
4. Stamp, archive and deploy.
5. Will plays F-GAME-148 on the carrying build: enemies should walk, strike and sleep in keyed cycles, not slide.

**Conflict surface:**
- keyframes.js: the tail after the withe's cycles.
- game3.js: three one-line sites (the builder legs loop, the syncMonsterMeshes per-kind sync run, the stepFightEvents withe line) plus the new block after KEYFRAME-ANIM-GAME-END.
- test3.mjs: the tail.
- An EXTRACT-* branch that wraps byte guards does not touch these regions.
