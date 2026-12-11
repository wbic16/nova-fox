# DIAGNOSIS — ROW-84-SM: F-GAME-122, the Bouncer can be attacked — the missing smell→colour leg (EE 4068)

- Item: Row 84 (F-GAME-122), missing exactly Sm per the EE 3080 census (PACKET-4, demo333).
- Branch: `ee4068-row84-sm`, base origin/exo `30d62e8397cc4a483935cc52e73e8392010d3b4f` (demo369, NF_SHIP_EE:3889).
- Port source: `ee3272-row84-sm` @ `a4715a80ef0f1868f0e08ab00b43ae737d5a4fa0`, mechanism commit `3af2263` (demo346). Ported by exact-string splice onto demo369 (every replacement asserted in the producer's port.py); mechanism, constants and sites unchanged from the EE 3272 design. Comment tags in ported lines read EE 4068.

## Already-complete check (before coding) — FAILED as expected, port proceeded

Demo369 carried no row-84 scent assignment: the search for `R84 / ROW-84 / row84 / 84-scent` in demo369 game3.js and test3.mjs found nothing; the only colour response to a landed strike on the Bouncer was the generic S-DANGER hit-heat (`RED_HOT = STRUCK_AIR_SCENT`, syncMonsterMeshes), which is row 57/M3's mechanism — INDIRECT does not count. The Bouncer's resting scent halo (kind presence) likewise is not this row's leg. Census verdict held.

## Mechanism (file + symbol + line, demo369 ported tree)

- Pure block `// ROW84-SM-BEGIN` game3.js :1025–1084 (after CANDLEGS1-END):
  - `ROW84_SM` record :1049 — row 84, leg Sm, kind `bouncer`, landed-strike site.
  - `ROW84_FLASH_MS = 450` :1051 — shorter than the 700 ms S-DANGER heat, so the brass beat reads first and apart. `ROW84_FLASH_TIER = 0.75` (GROK-1B peak tier, the Bouncer apex), `ROW84_HALO_SIZE = 2.4`, `ROW84_HALO_Y = 0.82` (body centre, mesh-local).
  - `row84ScentClass(kind)` :1059 — `scentClassFor(kind)` for `bouncer` only, null for every other kind.
  - `row84FlashHex(kind)` :1062 — `SCENT_CLASSES[cls].hex` for a non-state class: bouncer → **S-METAL #ffa726** (GROK-1B anchor, KEPT). No hex written by hand; never S-DANGER.
  - `row84FlashK(age, dist)` :1069 — `scentHaloK(0.75, dist) × (1 − age/450)²`; 0 before the strike, 0 at/after 450 ms, under M3's distance law and 0.85 cap.
  - `row84StruckScent(m, now)` :1077 — the event: records `ROW84_SEAMS[84]` and arms the flash (`row84StruckAt.set(m.id, now)`); returns the class or null.
- Event wiring: `m5LandedStrikeRows` game3.js :975 calls `row84StruckScent` on the line after `if (m && m.kind === "bouncer") m5Seam(84, "own");` — one call site in all. `applyStrikeHit` and `tryStrike` call `m5LandedStrikeRows` only inside their landed branch (`(hurtSeq||0) > hurtBefore`), so a glance or dodge never fires it.
- Runtime block `// ROW84-RUNTIME-BEGIN` game3.js :11018–11063, immediately before the syncBouncer section:
  - `row84HaloTexture()` :11025 — one shared radial CanvasTexture, made on first use.
  - `row84StepHalo(m, mesh, now)` :11039 — one additive THREE.Sprite per Bouncer mesh (created on first landed strike, parented to the mesh so it rides the bounce arc), colour = class hex, opacity = `row84FlashK`; hidden and record cleared when spent. The sprite lives outside `mesh.userData.mats`, so the S-DANGER heat lerp on the body never touches it and it never touches the body — red body, brass halo, hues never mix (colour must not lie). No light is created.
  - Called at the end of `syncBouncer` :11118, which `syncMonsterMeshes` runs for every visible Bouncer every frame.
  - Cleanup :11470 — `row84StruckAt.delete(id)` when a monster mesh is removed: a flash never outlives its Bouncer's mesh.
- Player path: attack the Bouncer (F-GAME-122) and land a strike — beside the red hit-heat, a brass S-METAL halo flashes at the struck body and fades over 450 ms. That flash is the Bouncer's own scent made visible at this row's event.
- Scope held: smell→colour only. No sound, shape, touch or TIME mechanism touched; world.js untouched; tryStrike/applyStrikeHit bodies unchanged apart from reaching the shipped recorder.

## Pins (builds/demo369/row84sm-pins.mjs, run by test3.mjs)

| Pin | Asserts |
|---|---|
| PIN-R84-0 | the ROW84-SM block exists; its record names row 84, leg Sm, kind bouncer, a landed-strike site |
| PIN-R84-1 | class from GROK-1B: S-METAL, #ffa726, never S-DANGER / STRUCK_AIR_SCENT; every other kind null |
| PIN-R84-2 | the event fires only for the Bouncer, records row 84 once, arms the flash at that monster's id |
| PIN-R84-3 | time law: peak 0.75, strictly falling, spent at 450 ms, distance law + cap, shorter than the 700 ms heat |
| PIN-R84-4 | wiring: single call site in m5LandedStrikeRows; both strike paths reach it only in their landed branch; syncBouncer draws it |
| PIN-R84-5 | runtime (fake THREE): nothing before a strike; brass additive halo at k 0.75 outside the body mats; fades, hides, clears at 450 ms; sprite re-used; no light |
| PIN-R84-G (GUARD) | shared S-DANGER heat and row 84's So record as shipped |
| PIN-R84-B / -BG | pristine demo368 fails 0–5 by name, passes the GUARD |

## Tests (this run, hub-side aletheia-core)

- Baseline pristine demo369: **4191 passed / 0 failed**.
- Ported: **4200 passed / 0 failed ×2** (+9). Standalone pins on demo369: 7 passed / 0 failed.
- Fail-on-baseline vs demo368: standalone pins 1 passed / 6 failed — PIN-R84-0..5 FAIL by name, PIN-R84-G PASS; in-suite PIN-R84-B and PIN-R84-BG both ok. demo368 untouched by this item (read-only comparison).
- `node --check` clean on game3.js, test3.mjs, row84sm-pins.mjs, _built_module3.mjs; `python3 build3.py --lite` rc=0; NF_SHIP_EE:3889 ×1 unstamped in game3.js, index.html, _built_module3.mjs, lite.html.

## Deviations from the EE 3272 original

1. Comment tags read EE 4068, not EE 3272; mechanism, constants, sites unchanged.
2. Fail-on-baseline tree is demo368 (demo369's predecessor) instead of demo345, per the serial-run template; the in-tree B/BG checks run the pins against demo368.
3. The EE 3272 play screenshots/script are not re-created at producer level (no browser automation); consumer e2e is the played/read gate (F-R84-NO-PLAY, producer-level naming only).

## NOT DONE (producer level, by instruction)

No merge to exo, no NF_SHIP_EE stamp, no staging, no deploy, no awsbox contact, no Jenkins e2e, no Gumroad, no wiki-sync, no work measure — all consumer stages next run, with the Rule 18 strict six-channel re-score of Row 84 in the ship entry.
