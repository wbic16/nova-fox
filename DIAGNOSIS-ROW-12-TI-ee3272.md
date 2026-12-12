# DIAGNOSIS — Row 12 (Collectibles encounter), the Ti leg — EE 3272
Seat: claude-elven-path. This console reports **Sonnet 5.5**, not Opus (noted as the brief asks); built anyway.
Base: origin/exo `e52e4d5`, live demo345 (NF_SHIP_EE:3153). Tree: `builds/demo346`. Branch `ee3272-row12-ti`.

## Finding
Row 12 was missing exactly Ti. Not already complete: the census was right. No time carrier of the row's own existed — `collectMeet` (game3.js) is a one-shot (toast, chime, impactSound, floater); `buildCollectMesh` built a static material (`emissiveIntensity: 0.3`) that nothing ever wrote again.

## The new leg (Ti)
- **Mechanism (pure):** `collectEncounterBeat(grantEE, curEE, nowMs)` and `collectBeatMarks` in `collectibles.js`. A landed character's figure beats on a named period `COLLECT_BEAT_MS = 3600`, four HELD steps (`COLLECT_BEAT_STEPS`, not a tween), and its record renews itself as EE steps pass: each whole EE since the grant strikes one mark (cap `COLLECT_BEAT_MARKS_MAX = 5`, `COLLECT_BEAT_MARK_LIFT = 0.05`) that lifts the beat's floor. Null before a landed grant.
- **Player path (site):** `syncCollectMeshes` (game3.js), called every frame from the main loop (`syncCollectMeshes(); // EE 1348`): for each standing figure it writes `collectEncounterBeat(collectState.grants[p.id], epochEE(), performance.now())` onto `mesh.userData.beatMat.emissiveIntensity`; `buildCollectMesh` stores that material as `grp.userData.beatMat`. Runs for as long as the figure stands, so it is still running when the player looks back; it is NOT in `collectMeet` (the one-frame So/To event).
- **Channels respected:** intensity only. Hue is the figure's own realm-palette colour (the same smell/collectible keeps the same colour — colour must not lie); no scale/geometry/rotation write, so no sixth GROK-1C shape verb; Ta (archetype proportions) untouched. Sm stays the S-GLIMMER floater at the meeting.
- Other five legs (Si, So, To, Sm, Ta): untouched, as evidenced in the census.

## Evidence
- Pins `row12-ti-pins.mjs`, PIN-R12TI-1..6 (stepped + periodic; EE renewal and cap; null when unmet; per-frame wiring and absence from `collectMeet`; intensity-only; world.js byte-identical to demo345 + base 0.3 kept). Wired in `test3.mjs`.
- Unit suite: 4078 passed, 0 failed (demo345 baseline 4072 + 6), run twice. `node --check` clean on collectibles.js, game3.js, row12-ti-pins.mjs, test3.mjs. NF_SHIP_EE token exactly once per file, inherited from demo345 (3153), unstamped by me.
- `build3.py` unchanged (collectibles.js was already bundled), so no sha re-pin.

## Not verified (honest limits)
- **Not played.** No MCP play server exists at this seat; per brief I did no browser automation. The pins run the pure terms and read the wiring from source. That the beat is *visible* on a standing figure (an emissive swing of 0.3→0.62 at the strongest step, plus up to +0.25 of renewal floor) is human-eyes / MCP-play evidence, not claimed.
- A character met this session shows the beat from its landing (grant EE) at floor 0; marks accrue only as EE steps pass, so renewal is slow by design and is only visible across sessions/EEs.
- Queued-but-unlanded meetings have no grant, so no beat until they land.
