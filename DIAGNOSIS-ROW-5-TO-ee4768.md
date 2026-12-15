# DIAGNOSIS — Row 5 To (EE 4768, producer: claude-ashfall-haven, Opus seat)

Console model: Opus (claude-opus-5-5). **Touch only.** So (ROW-5-SO, ee4767, at the wg7 palette seam), Sm and Ta are not built here, and the palette seam is untouched.

## Census of record (PACKET-1, demo333)
Row 5 — World geometry wg7+wg8+wg9 — NOT, missing So, To, Sm, Ta. Si (wg7 palettes, wg8 terrain, wg9 gummies + starstuff) and Ti (the gummies' amble and bob) stand and are not re-claimed.

## Record check (EE 4768)
- `cadence/CADENCE.md`: no Row 5 / wg8 touch landing (grep `ROW-5-`, `row 5 `, `wg8`: 0 hits).
- grep of the base game3.js for `ROW5|row5`: 0 hits.
- `M4_ROWS[5]` = `{ fam: "M4-F2", feature: "World geometry wg7+wg8+wg9", seam: null, why: "the landing seam (9050) cannot tell a wg surface from any ground — no wg identity at landing; a feature-conditioned call would be invented" }`. It stays byte-identical. M4B_ASSIGN carries no row 5.
- Base: origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517), fetched at start and unmoved. Branch `ee4768-row5-to`.

## The site — LOCATED
- **The geometry:** world.js `heightAt(realm, x, z)` = baseHeightAt + **wg8 `deltaH`** (the coordinate-keyed layer, |deltaH| ≤ 2) + the mountain lift, capped. It is the y of the column's top solid block (Subspace.groundHeightAt: "open air above the generated surface" is y > h).
- **The contact:** the physics step's landing block in game3.js (`landedY`, `!wasGround`, :19939 to :19947), the same seam whose Q2 line sounds a ≥1-block landing on `landingSurfaceMaterial()`.
- **The missing identity, supplied:** `row5TerrainContact` (ROW5TO pure block :7839) accepts the ground only when it is the column's **generated terrain surface**: `groundY === heightAt(realm, x, z)` and the column is unedited (`sub.groundHeightAt === heightAt`, so nothing placed, mined or built on it). Anything above the surface (a placed block, a tree, a structure), below it (a cave or tunnel floor), an edited column, water, air or the vault (inverted gravity) gives null. That is how the landing now tells the wg surface from any other ground.

## Per-leg evidence

| Leg | Mechanism (file + symbol) | Player path |
|---|---|---|
| **To (NEW)** | Own record `ROW5_TOUCH`, played by `playRow5Touch` through the shipped `sfx.impactSound` route (the Row 103/161 own-record route; M4_ROWS[5] untouched). `row5TerrainTouch` (ROW5-RUNTIME :17722) runs every physics frame (:19947). While grounded it keeps the terrain contact the fox stands on, re-read only when the column or ground cell changes. At the **landing edge** only, `row5TouchEdge` compares the landing contact with the one the fox took off from. **Step:** the surface height changed (the fox went up or down the geometry) → **A8** on the landed terrain block's own material (`materialForBlockName` of `baseBlockAt` at the surface), force 0.2 + 0.1·\|dh\| (capped at 2). **Land:** a level landing that Q2 left silent (descent < 1, the ordinary hop) → **A5**, 0.3. Where Q2 already sounded a level landing, Row 5 stays silent, so Q2 is not doubled or re-labelled. Counted in `sfx.stats.r5TerrainSteps` / `r5TerrainLands`, with a 150 ms floor between touches. Standing or walking on one level never fires. The last edge is readable in play through the `terrainTouch5` hook. | Jump or drop between terrain columns of different height (wg8's own steps, e.g. Logos (-149, 9) h 6 → (-148, 9) h 5, a step made by deltaH alone, sandstone M6) → A8. Hop on level ground → A5. |

**Boundaries:** nothing here reads the palette, so it is not Row 101's palette-armed landing. It fires no block, monster or item contact. No m4Touch/m4bTouch row is re-labelled. Q2's landing line is pinned unchanged by the guard.

## Named deviations and risks
- **What is excluded:** in-water landings, inverted-gravity (vault) landings, flying, death and transit.
- **The 2-block cap:** the step force caps at 2 blocks. wg8 itself never steps more than 1 between adjacent columns; larger steps come from mountains or drops.
- **Where wg8 is flat:** in realms where wg8's ampDelta is 0 (Nova, Ashfall, Trust, Elven, Orchid), the terrain surface is still heightAt's surface, and steps there come from the base formula and the mountain lift. The touch keys to the generated surface, of which wg8 is one layer, not to deltaH ≠ 0 alone.
- **Baselines not obtained:** demo363 and demo368 are not on this node or in any git ref, and the hub is down. demo306/316/320/324/326/329/330/331/345 were restored earlier from the local ref `ee3272-row65-ta`. So PIN-R5T-B is in the baseline-absent failure set. **Fail-on-base evidence instead:** the pins were run against pristine 448a64f (game3.js + world.js). PIN-R5T-0..4 FAIL by name and PIN-R5T-G PASSES.
- **Play verification:** not run on the MCP play server, and browser automation is barred. PIN-R5T-3 executes the runtime on real Logos geometry with a real `Subspace`.
- No platform permission prompt was encountered.

## Unit suite (builds/demo369)
- Pristine (448a64f): **4571 passed / 77 failed**, all in the baseline-absent set.
- This tree, run 1: **4577 / 78**. Run 2: **4577 / 78**, with an identical failure set. Against pristine, the delta is +6 passes (PIN-R5T-0..4, G) and +1 failure (PIN-R5T-B, baseline absent); the failure set was diffed.
- `node --check` passes on game3.js, test3.mjs and row5to-pins.mjs. NF_SHIP_EE appears once, still `NF_SHIP_EE:4517`. The loader was rebuilt with `build3.py --lite`. world.js and page3.html are untouched.
