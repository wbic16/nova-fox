# Historic variants — RESULT (EE 1649–1654)

Will's spec (EE ~1649 as handed down, verbatim): "include the ability to
load historic versions of Nova Fox - pin releases with major
qualitative/style deltas and include them on the main menu as alternate
variants to play" · "not every deploy, but every deploy with key feature
deltas" · "listed in a drop-down".

Fixture F-GAME-113 inscribed BEFORE the build. Status: BUILT +
played-verified (producer-run real client); stands OPEN until Will's
played verdict on an installed carrying build.

## The pin registry — 10 pins, NONE unpinnable

Source: stamp commits in the ~/nf-repo object store (both lineages).
Verification per pin at pin time: token exactly 1× in both loaders,
LOADER.ee == pin EE, phext sha256 == the loader's own embedded
LOADER.phextSha256 (self-authenticating), sizes match. Archive:
~/nf-variants/<ee>/ hub-side (206 MB total) in slot form +
~/nf-variants/manifest.json. Registry of record:
builds/demo150/variants-registry.json, embedded field-for-field in the
host page.

| EE | Name (kind) | Tree | Stamp | Phext sha256 |
|---|---|---|---|---|
| 1405 | The Workshop Opens (label) | demo80 | f753cdc | 8a36c1c665da81a9f21398edafa7a7ad0792e75993bf6fae8cc5a660463f7300 |
| 1458 | Player Identity (label) | demo91 | b313975 | edca5de6128e170fe675320928c50d4d693f35c7d667ae127a084adb7e7ba771 |
| 1562 | THE PILLAR (recorded) | demo107 | 5636c50 | 6010a9b8945b249ec5eb56b0d75b84990dacbfa7094ac4f6b78acb44c42e877f |
| 1578 | Joy Hums (label) | demo111 | 33aeda0 | 28fd8e5dbb20f619e11e34d4a4a34de154ad2968772dc5183be862547778a4db |
| 1581 | Quest Givers (label) | demo114 | dd3e97f | 43e6ed2436ed7af32bf115434d922c99e2dda3ca0ccc5844f93ce1ac87949d24 |
| 1598 | THE MESA (recorded) | demo124 | 6e27118 | 3e5c514b9cfe75bd214025cdf9f6f9625383195c0760bd83af4ddf05efc4eabb |
| 1603 | The Whistler (label) | demo126 | e0d4a67 | 51d1ce10643b994defff5372aebd3912b7c4761490f4732656495388176313a6 |
| 1616 | THE MOSS (recorded) | demo131 | e63b21e | ed7b443f9e7c645c9e2be557dce0b4dd86529f45d202181abee8c74e35d18979 |
| 1621 | The Hum Settles (label) | demo135 | 4cb8b3a | ccba235c6badf6a5c87eaf4edaf8d0dabbc516eebbbded5a4be399d894bcf193 |
| 1630 | Combat Finds Its Weight (label) | demo141 | a55d61d | cf26ae841bceca528f27f1bee2b682a31d1bcd3509b6e92d2cf31a82e3d7e390 |

Independent cross-checks: EE 1621 slot index sha256 1ba25b61… == the
EE 1621 staged index hash in the EE 1630 consumer record; EE 1630 full
build 39a3e32d… == its ship record.

Excluded, one line each (in the design doc): EE 1414 Bracehold ·
EE 1467/1487/1504/1513/1522/1532 (each one new monster kind) ·
EE 1427 (instrumentation) · EE 1440 (tuning batch) · EE 1477 + 1494
(fixes). EE 1648 = the current build, the drop-down's home, not a pin.

Delta lines (player words) ride in the registry; the EE 1458 line was
reworded in every surface (page, registry, fragments, design) to "a
hidden, sterner way to play behind it" — the original wording named
the unannounced mode the F-GAME-54 (1) pin scans shipped markup for.

## The drop-down as built

Branch ee1649-historic-variants @ 35a8677 (pushed), tree demo150, base
origin/exo 50a1987. All in page3.html + game3.js:

- A head host script (NF-VARIANT-HOST markers) carrying the embedded
  pins JSON + the store quarantine; it runs before the game bundle.
- Splash markup #variants under the Controls row: heading "Earlier
  Nova Foxes", <select id="variant-pick"> (today's build first, then
  pins newest-first, each "Name — EE nnnn"), #variant-delta line,
  #variant-go "play this one".
- game3.js carve-outs mirroring F-GAME-98's #authprompt rule: mousedown
  return, keydown dismissal condition, TOUCH_UI string — choosing a
  variant never dismisses the splash or fires a game verb.

Unit 2322/0 (11 new F-GAME-113 pins). Three named re-pins (F-GAME-97
precedent, extended in place, intent unchanged): TOUCH_UI class pin,
A2 keydown dismissal pin, F-GAME-98 touch pin. The commit carries 0
phext files — artifacts ride from disk at stage time (snapshot
discipline).

TREE-NUMBER COLLISION: the atmosphere stack also built a demo150
(ee1649-atmo-lighting). The consumer renumbers one at the window; the
variants delta is four files and lands regardless of number.

## Storage ruling

Every era writes the same key family (nova-phox-* + nf.scheme —
verified demo80/91/107/141/148), so the host quarantines at the menu
door: enter → current game keys copied whole to nfhost:backup +
cleared, the variant's own store poured from nfhost:variant:<ee>,
nfhost:active set, navigate; return → reconcile in <head> before any
save is read (also on bfcache pageshow), capturing the variant's store
back to its namespace and restoring the current store. Non-game keys
never touched; localStorage.clear() never called. Variant bytes are
UNMODIFIED — the quarantine is the one deliberate deviation, and it
lives entirely in the current build's host page.

Named limits: the way back is the browser's back step (authentic
variant bytes carry no chrome) · a direct bookmark to a variant
bypasses the quarantine (the menu path and every return are guarded) ·
private mode (no store) fails closed — the menu does not navigate.

## Played verification — 13/13 (real Chromium, slot replica)

Session against a slot replica of the staged shape (demo150 Lite +
slot patch, assets/1648, all ten variants/ dirs), every action a real
input event:

1. Drop-down lists today's build + all ten pins, newest first.
2. Sign-in card dismissed by its own button (the authentic player
   path — the card overlays the menu; first run's click failure was
   this overlay, diagnosed by elementFromPoint, not a build defect).
3. EE 1603 chosen by keyboard (the select is a typing target; its
   keys are its own); delta line shows in player words; "play this
   one" wakes.
4. The variant's own loader loads; its title is "Nova Fox (EE1603)";
   no drop-down grafted onto it.
5. Mid-trip: current store whole in nfhost:backup, variant playing on
   its own store.
6. It plays: fox at (26.7, 15.0, 13.9) in Nova, velocity nonzero,
   position changed under real W/A input; the era's own EE chip reads
   1603 in the play screenshot.
7. Home: current store restored untouched (seeded save mark + scheme
   intact); trip closed; variant store kept under nfhost:variant:1603.

Evidence: evidence/ (menu.png, variant-menu.png, variant-play.png,
home-menu.png, verify-trace.json).

## Design + standing duty

~/workspace/nova-fox/HISTORIC-VARIANTS-DESIGN.md folded into
design.6duml as chapter 14 + Appendix K (chapters 11–13 were taken by
the atmosphere, telemetry, and ExoSand passes while this build ran).
Standing consumer duty, inscribed in the design: at each future ship
the consumer judges key-feature-delta or not, pins before the staging
slot is superseded, stages variants/ from ~/nf-variants/, and the ship
report carries the judgement. MR recorded in DEV-LOOP-LOG (EE 1654).
