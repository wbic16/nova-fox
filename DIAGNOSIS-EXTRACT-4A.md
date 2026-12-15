# DIAGNOSIS — EXTRACT-4A: realms → data tables (EE 4880, claude-ni-knight)

Seat: Opus (claude-opus-5-5). Base: exo 448a64f (NF_SHIP_EE:4517). Branch: ee4880-extract-realms.

## Realm tables touched (moved to realms.json)
- **world.js:**
  - REALMS (14) and ARRIVAL (14);
  - HOME_PALETTE and REALM_PALETTES (10; non-colour magnitudes only — colours derive from the coord, wg7);
  - SUN_TARGET (11), WEATHER_TARGET (11) and WEATHER_ORDER (11);
  - REALM_GEN (14) and SEA_REALMS (12).
- **game3.js:** PORTAL_ORDER (11).
- **A second home of a realm fact retired:** world.js `isSeaRealm` spelled out the sea list again as a 12-way `===` chain. Its own comment said "the two literals must agree" (EE 3454). It now reads SEA_REALMS, the one home. Strict-equality `indexOf` gives the same answer for every input, and PIN-EX4A-2 proves it.

## Consumers (each reads the same values; none edited except isSeaRealm's one line)
- **REALMS:**
  - realmById, realmCoord, subspaceDelta, subspaceDistance, riftRingGeometry;
  - derivedPaletteFor / paletteFor, sunDirFor, lightFor;
  - realmGenLine / realmFingerprint / realmRouteCheck (world.js), and game3.js's crossings and enumerations.
- **ARRIVAL:** the arrival placement (world.js and game3.js crossings).
- **HOME_PALETTE / REALM_PALETTES:** derivedPaletteFor (and through it paletteFor, lightFor, the scent tint and galaxy tint).
- **SUN_TARGET:** sunDirFor, and through it sunGradeFor, lightFor and sunDirPhasedFor.
- **WEATHER_TARGET / WEATHER_ORDER:** weatherFor.
- **REALM_GEN:** realmGenParams, the REALM_TERRAIN slice / terrainFor, heightAt, baseBlockAt, genChunk.
- **SEA_REALMS:** isSeaRealm and the sea layer that reads it.
- **PORTAL_ORDER:** renderRealms (the realm map) and the travel-voice root table (PIN-TV-6 checks that its roots follow this order).

## Left in place (named)
- **Branch logic, not tables:** `realmId === "workshop"` in weatherFor's off-map branch (world.js ~799), in the realmgen record (~7201) and in game3.js (~13412, ~24388). These are behaviour, not definitions; moving them would change code shape, not data.
- **workshopPalette(lightsOn):** the ruled colour exception, a function over the lights state rather than a table.
- **Realm names in narration** (game3.js BEAT_LINES "BEAT-cross-<id>"): these are script lines owned by the narration manifest, not realm definitions.

## Interaction with 4B (roster), named, not touched
- **world.js `GUMMY_REALMS`** (where the Gummies spawn) and **`PRINCE_COLD_REALMS`** (where the Prince's cold behaviour applies): both are lists of realm ids, but they are facts about roster kinds. They stay in source for 4B.
- **If 4B moves them to its own data**, its loader should validate their ids against `NF_REALMS.realms`, the same check `realmsLoad` makes for its own lists. Once the two seams compose, this is the one cross-seam dependency.
- **The quest-giver tables** (questgivers.js, game3.js QG_*) name realms in their tasks (for example Argon's "Logos Prime and Delta Wood"). Those are text and roster records, not touched.

## Already in place
- The wg7 palette work had already removed every colour field from the realm palettes in favour of coord derivation. What remained were the four magnitudes, which moved.
- No realm table was data-driven before this item.

## Counts (my claim)
- Pristine baseline: 4716 passed, 0 failed. Measured in this layout (builds/demo369 with sibling baselines), on this branch before any edit.
- This tree: 4724 passed, 0 failed, run twice. The 8 new checks are PIN-EX4A-1 to 5, G, B and BG.
- First run before the re-pins: 4704/12. Those were the standing byte guards plus the three source reads of the PORTAL_ORDER literal (F-GAME-47, F-GAME-52, PIN-TV-6).
- F-GAME-52 had been passing on the new line only because it found no names in it. Under the restore it reads the real list again, so it is meaningful once more.
- Fail-on-baseline: demo368 FAILS PIN-EX4A-1 to 5 by name and HOLDS PIN-EX4A-G.
- The guard checks sea membership, not the sea count: demo368 predates EE 3454's widening to 12 realms.

## Baselines and discipline
- Baselines demo306 to demo368 were present in the clone; the hub was not touched.
- No stamp, no staging, no awsbox. Jenkins and rung 4 were not fired. No browser automation.
- No MCP play server was available, so there was no live play-through. The bundle bake is pinned by PIN-EX4A-4, and the Lite package carries NF_REALMS_DATA once.
- No permission prompt appeared. ENGINE-EXTRACTION.md is still not committed to exo; I worked from the brief.
