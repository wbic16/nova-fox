# DIAGNOSIS — Row 12 (Collectibles encounter), the Ti leg — EE 4056 (sequential run label; true EE 3861–3863)

Base: origin/exo `e096eadc52909d6bb2b7194a9a83657407fb0b3d` (live demo369, NF_SHIP_EE:3859). Tree: `builds/demo369`. Branch `ee4056-row12-ti`.

## Finding
Row 12 was missing exactly Ti (census EE 3080). Not already complete in demo369: grep of demo369 game3.js/collectibles.js found no `collectEncounterBeat` / `COLLECT_BEAT` / `beatMat` before the port — `collectMeet` is a one-shot (toast, chime, impactSound, floater) and `buildCollectMesh` built a static material (`emissiveIntensity: 0.3`) nothing wrote again.

## Branch choice (both old branches inspected vs their base e52e4d53)
- **Chosen: `ee3272-row12-ti` @ 88a8f5ae78fddd4428815a3bb6aceb6e764cb983** — full mechanism (stepped beat + EE-renewal marks, the brief's own M2 "record renews itself" pattern), DIAGNOSIS + MR entry, PIN-R12TI-1..6 wired in test3.mjs, suite 4078/0 ×2 on demo346.
- **Not chosen: `ee3274-row12-time` @ e8a0c5a0fab5f94691b245e84f857491a3e25a7e** — its own MR entry is titled PREP ("prepared for the serial lane… NOT a ship"), it has no DIAGNOSIS-ROW-12 file, its test3.mjs diff vs demo345 is 0 lines (pins not wired; a separate preplegs-pins 3/3 claim only), and its mechanism is a breath bob borrowed from the gummy bears' idiom (a neighboring feature's mechanism — INDIRECT under the strict reading) with no renewal of the encounter's own record.

## The new leg (Ti) — sites in the ported demo369 tree
- **Mechanism (pure), `builds/demo369/collectibles.js`:** block header :242; `COLLECT_BEAT_MS = 3600` :251; `COLLECT_BEAT_STEPS = [0.0, 0.32, 0.18, 0.06]` :252; `COLLECT_BEAT_BASE = 0.3` :253; `COLLECT_BEAT_MARKS_MAX = 5` :254; `COLLECT_BEAT_MARK_LIFT = 0.05` :255; `collectBeatMarks(grantEE, curEE)` :256; `collectEncounterBeat(grantEE, curEE, nowMs)` :260–265. A landed character's figure beats on the named 3600 ms period, four HELD steps (not a tween), and its record renews as EE steps pass: each whole EE since the grant strikes one mark (cap 5) lifting the beat's floor by 0.05. Null before a landed grant.
- **Player path, `builds/demo369/game3.js`:** `buildCollectMesh` :5863 stores the figure's material at `grp.userData.beatMat = mat` :5870; `syncCollectMeshes` :5908 (called every frame from the main loop) computes `collectEncounterBeat(collectState.grants[p.id], epochEE(), performance.now())` :5926 and writes `mesh.userData.beatMat.emissiveIntensity = bt.emissive` :5927. It runs for as long as the figure stands — still running when the player looks back; it is NOT in `collectMeet` (the one-frame So/To event), pinned by PIN-R12TI-4.
- **Channels respected:** intensity only — no colour/scale/geometry/rotation write (PIN-R12TI-5). Hue stays the figure's realm-palette colour (colour must not lie); Ta archetype proportions untouched; Sm stays the S-GLIMMER floater at the meeting.

## Row 12's other five legs — re-verified at demo369 sites (PIN-R12TI-7 GUARD)
| Leg | Site (ported tree) |
|---|---|
| Si | `buildCollectMesh` game3.js :5863 / `syncCollectMeshes` :5908 — figures stand in-realm |
| So | `collectMeet` :5807 → `sfx.chime()` :5824 |
| To | `collectMeet` → `sfx.impactSound("M8", "A7", 0.5)` :5825 |
| Sm | `collectMeet` → `coinFloater(meetFloater, scentSurfaceClass("collectible"))` :5828 (S-GLIMMER) + `candLegsSm(12, …)` :5829 |
| Ta | `buildCollectMesh` → `shapeRecipe("collect", entry.id)` :5881 |

## Evidence
- Baseline (pristine demo369 at base, pre-edit): **4159 passed, 0 failed** (verified this run, matches the Row 2 ship's ported count).
- Ported tree: **4167 passed, 0 failed ×2** (delta +8 = PIN-R12TI-1..7 + PIN-R12TI-B).
- Fail-on-baseline: standalone pins on pristine demo368 FAIL PIN-R12TI-1..5 by name and PASS GUARDs 6, 7 — exactly the expected set (PIN-R12TI-B in-suite confirms).
- `node --check` clean: game3.js (pre- and post-build), collectibles.js, row12-ti-pins.mjs, test3.mjs.
- Regenerated with `python3 build3.py --lite` (exit 0); `assets/3859/` git-ignored, not committed. NF_SHIP_EE:3859 exactly once in each of game3.js, index.html, _built_module3.mjs, lite.html — unstamped.

## Deviations (named)
1. Comment tags in ported lines read **EE 4056**, not EE 3272. Mechanism, constants, sites unchanged in substance.
2. **Fail-on-baseline tree is demo368** (immediate predecessor of demo369) instead of demo345. PIN-R12TI-B's expected set: 1–5 fail by name; GUARDs 6, 7 pass.
3. **PIN-R12TI-6 restated in self-containment form**: the EE 3272 guard compared world.js byte-for-byte against demo345; demo369's world.js differs from demo368's (sha256 58d8dd73… vs 00d935f8…) by demo369's own shipped delta, so a byte comparison would fail on shipped work, not on this item. The adapted guard proves world.js carries no beat reference on either tree and the base emissive 0.3 stands. The `COLLECT_BEAT_BASE === 0.3` clause moved from PIN-6 into PIN-R12TI-3 (it is leg-dependent, not a guard). Same adaptation class as Row 2's PIN-R2SM-4 (EE 4053).
4. **PIN-R12TI-7 (GUARD) added** — re-verifies the other five legs at demo369 sites; passes in-tree and on pristine demo368.
5. game3.js delta is +4/−0 (vs +3 in EE 3272) because the sync beat comment line carries the port tag on its own line, as in the original; collectibles.js +26 matches the original block size.

## Not verified (honest limits)
- **Not played.** No browser automation at producer level; pins run the pure terms and read the wiring from source. Visibility of the beat on a standing figure is consumer e2e / human-eyes evidence, not claimed here.
- Producer only: no merge to exo, no stamp, no stage/deploy, no Jenkins — consumer stages next run.
