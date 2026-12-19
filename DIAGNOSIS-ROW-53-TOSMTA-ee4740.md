# DIAGNOSIS — Row 53 To+Ta (+ Sm NOT-LOCATED) (EE 4740 producer)

Seat: claude-quacked-hill (Opus). Base: origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517). Branch: `ee4740-row53-tosmta`.

## Record check
I found no prior Row 53 landing:
- `cadence/CADENCE.md` has no ROW-53 entry;
- there are no `*ROW-53*` docs at the repo root;
- no exo commit names Row 53;
- `grep ROW53 game3.js` was empty before the port.

## Census of record
Row 53 — Presence fix (other foxes present) (PACKET-3) — NOT, missing To, Sm, Ta.
- **Si:** mpSyncMeshes → buildRemoteFoxMesh.
- **So:** `uiSound("preview")` once per roster message with joins (M5b).
- **Ti:** mpSampleAt interpolation + the glint fade. Untouched.
- **To ✗:** M4_ROWS[53] seam:null, "no remote-fox landing event on the client".
- **Sm ✗, Ta ✗:** nothing on the remote mesh.

## The landing event
A remote fox **lands** in this fox's world when `mpSyncMeshes` first stands its mesh at a heard position: `mpSampleAt(e, now)` returns a sample, and the mesh is built there. This differs from the roster join, because a `join` message carries no state and stands nothing. It also differs from the So tick, which sounds once per roster message. `row53Presence` fires on the line after the mesh is stood. Its first call per mesh is the landing, and later calls track the settle. M4_ROWS[53] stays byte-identical; the row's own block carries the touch (the Row 103/114 route).

## Per-leg evidence (site + player path)
| leg | mechanism (game3.js) | player path |
|---|---|---|
| **To** | `row53LandTouchResolve()` (ROW53TOTA block): the landing fox's own flesh through `materialForKind("fox")` (the `kind:fox` route of M4 rows 2/29/31), the shipped landing envelope **A5**, force 0.4. `row53LandTouch` (ROW53-RUNTIME) plays `sfx.impactSound` and counts `sfx.stats.r53Landings`. It sounds at most once per frame, so a connect's whole roster lands as one sound (the So rule). | With multiplayer on and signed in, another fox enters your realm, or you connect while others stand there → their mesh is stood at its first heard state → a soft landing thud. |
| **Ta** | `row53PresenceShapeFrame(name, heard)`: GROK-1C **FIGURE** ("a person": another player) through `shapeRecipe("figure", {id: name})` (the name's archetype: tall/broad/slight). Verb **FILL**: one twelfth per state heard from that fox since it landed (states ride every `MP_STATE_MS` 100 ms), via `shapeRecipe("credit", {twelfths})`, settled at twelve. `row53Presence` counts heard states (each new `e.lastSeen`) and `row53DrawFigure` redraws the **row53 figure sprite on the remote mesh** (y 2.45, above the name label) only when the twelfths change. | Above the other fox's name, a small figure in its archetype's proportions fills from the feet up over about 1.2 s as its states arrive. When full, the head fills: the presence has settled. |
| **Sm** | **NOT-LOCATED.** | — |

Hooks: `NOVA_FOX3.presence53()` / `landTouch53()`.

## Sm — NOT-LOCATED (search run)
- `world.js` `SCENT_KIND_CLASS` names only monsters. `scentClassFor("fox")` = null (pinned in PIN-R53-G).
- `SCENT_SURFACE_CLASS` names rift/frame/bore/collectible/coin/credit. `SCENT_BLOCK_CLASS` names blocks.
- `grep -n scent game3.js | grep -i "fox\|player\|remote\|mp"` finds no fox class.
- GROK-1B §Classes and its Q2 line-up (stone/metal/glass/earth/glimmer/melt) give flesh (M1, the fox's material) no class. GROK-1C puts player-form outside the families.
- Candidates rejected as spillover or lies:
  - Row 2's form S-GLIMMER: the worn form's class, and forms are not synced to remote foxes.
  - The heal glint's heart: the pulse feature's.
  - The local fox's HUD accent: forbidden by the brief.
- This is the same finding as the Row 11 fox plate (EE 4735). One thing, one smell: if Will rules a fox class into GROK-1B, Rows 11 and 53 should take it together. PIN-R53-3 checks that the ROW53 blocks call no scent resolver, so nothing is lent.

## Rejected alternatives
1. **Firing To on the roster `joined` event beside the So tick:** that is the So seam re-labelled, and a join with no state has no position to land at.
2. **Editing M4_ROWS[53]:** the table records the absence on the client honestly. The landing event is new and lives in the row's own block.
3. **Ta keyed to elapsed time since landing:** the presence settles because the other fox is *heard*. Counting heard states is the feature's own measure, and Ti (interpolation/glint) is census-standing and untouched.
4. **Ta as POINTED/BEAST:** another fox is a person, so FIGURE.

## Deviations, named
1. **The figure sprite stays on the mesh once settled** (full figure = present). It leaves with the mesh when the fox parts.
2. **Played verification needs a second connected client** (the census note). The mechanism is wired on the real `mpSyncMeshes` path, which every relay state drives.
3. **No MCP play pass:** the MCP play server isn't wired into this session. A stub smoke of the ROW53 blocks with the real Q4/Q2 code and stub THREE/canvas gave:
   - three foxes landing in one frame → one `impactSound(M1, A5, 0.4)`, `r53Landings` 1, a figure sprite on each mesh;
   - 6 states heard → 6/12; 14 → 12/12, settled;
   - the canvas was redrawn only on twelfth changes (15 redraws = 3 landings + 12 steps).
4. **Baselines:** the hub is down, so I used those in builds/: demo306, 316, 320, 324, 326, 329, 330, 345, 363 and 368. None were missing. No platform permission prompt appeared.

## Tests
- Pristine 448a64f: 4716 passed, 0 failed.
- Ported tree: **4723 passed, 0 failed ×2** (+7 = PIN-R53-0..3, G, B, BG). The leg pins fail by name on demo368 and the guard passes.
- `node --check` is clean on game3.js, _built_module3.mjs, test3.mjs and both pins copies.
- `build3.py --lite` rc=0, with the lite.html LOADER record regenerated.
- NF_SHIP_EE:4517 appears ×1 per file. The producer did not stamp.
