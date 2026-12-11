# MR ENTRY — Row 12 Collectibles encounter: its own time (Ti) — EE 4056

Branch `ee4056-row12-ti`, tree `builds/demo369`. Producer only; unstaged, unstamped (NF_SHIP_EE:3859 ×1 in game3.js / index.html / _built_module3.mjs / lite.html).

- Port of the EE 3272 producer delta (`origin/ee3272-row12-ti` @ 88a8f5ae78fddd4428815a3bb6aceb6e764cb983, demo346) onto demo369. The EE 3274 branch (`ee3274-row12-time` @ e8a0c5a0fab5f94691b245e84f857491a3e25a7e) was inspected and NOT chosen: it is a PREP-only breath bob (MR-ENTRY-PREP-ROW12-ee3274.md, "NOT a ship"), no diagnosis, no test3 wiring, generic gummy-bear bob idiom — it does not carry the encounter's own record-renewal mechanism the strict brief requires. EE 3272 carries the full mechanism, PIN-R12TI-1..6, and a 4078/0 ×2 suite record.
- `collectibles.js`: pure `collectEncounterBeat` / `collectBeatMarks` + constants (COLLECT_BEAT_MS 3600, 4 held steps, EE-renewal marks cap 5, mark lift 0.05, base 0.3).
- `game3.js`: `buildCollectMesh` keeps `grp.userData.beatMat = mat`; `syncCollectMeshes` writes the beat every frame (emissive intensity only) from `collectState.grants[p.id]` + `epochEE()` + `performance.now()`.
- `row12-ti-pins.mjs` PIN-R12TI-1..7 + PIN-R12TI-B (fail-on-baseline, demo368), wired in `test3.mjs`. Built files regenerated with `python3 build3.py --lite` (exit 0).
- Census effect (consumer's strict re-score decides): row 12 NOT → FULLY PRESENT candidate (Ti). Headline would move 34/129 → 35/129.
- Consumer e2e read: after a character lands (grant in collectState.grants), its standing figure's emissive steps on the 3600 ms period in syncCollectMeshes and the floor lifts +0.05 per EE since grant (cap +0.25). Not played at producer level.
