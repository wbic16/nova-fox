# DIAGNOSIS — Row 5 Sm+Ta (EE 4769, producer: claude-rock-mountain, Opus seat)

## Census of record (immersion-census-ee3080, PACKET-1, demo333)
Row 5 — World geometry wg7+wg8+wg9. Verdict: NOT, missing So, To, Sm, Ta. **This unit builds Sm and Ta only, at the wg9 surface.**
- **Si ✓** wg7 palettes, wg8 terrain, and the wg9 gummy bears + starstuff muffin meshes.
- **Ti ✓** the gummy amble / amble-away and the bob.
- **So:** my own ROW-5-SO return (PR #104, wg7 region voice).
- **To:** in flight on another seat at wg8.

None of these is touched or re-labelled; the wg9 standing legs are guard-pinned (PIN-R5SMTA-G). M4_ROWS[5] stays `seam: null`.

## Record check (EE 4769)
- `cadence/CADENCE.md`: grep for `gummy|starstuff|wg9` gave 0 hits, so there is no Row 5 Sm/Ta landing.
- In the base game3.js and world.js, `ROW5SMTA|row5Gummy|GUMMY_CANDY_HEX` gave 0 hits.
- Base: origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517). I fetched at start and it had not moved. Branch `ee4769-row5-smta` is cut from it.

## The wg9 sites — LOCATED
**world.js** (read only):
- `GUMMY_REALMS` (:1928): nova, elven, orchid, delta, willow and plain, with GUMMIES_PER_REALM = 2.
- `spawnGummyBear(realmId, gx, gy, spot)` (:3720) writes `{ kind: "gummy", gx, gy, hx: gx, hy: gy, gentle: true, … }` into `this.gummies`, a roll separate from the monsters'.
- `_gummyTick(player)` (:3766):
  - Wander: a slow wander refuses any step that would take the bear more than **6 cells** from its home (`Math.abs(nx - g.hx) > 6 || Math.abs(ny - g.hy) > 6`, :3783).
  - Amble-away: when the fox comes within 2 blocks, the bear takes up to 2 steps away. Those steps do not check the leash.

**game3.js:**
- `buildGummyMesh(g)` (:18057): the candy body is `GUMMY_CANDY_HEX` leaning 0.35 toward the realm's accent2. It has round ears and stub legs.
- `syncGummyMeshes(dt)` (:18093): renders `sub.gummies` in the current realm at the interpolated cell with the bob `Math.sin(now / 520 + g.id) * 0.05` (:18108), turned toward the fox.

**Shipped routes:**
- `SCENT_CLASSES` (world.js :399–410) with its GROK-1B **hue column**, and `scentUiAccent`.
- `scentClassFor(kind)`: its kind table has **no** gummy entry.
- `shapeRecipe` (Q4, game3.js :1339–) has a codified **`"gummy"` case** (:1402: bear-cub-block, family ROUND). The `"credit"` case is the twelfths fill grammar.

**Starstuff muffin:**
- It drops as an item. Its pickup plays the S-SWEET pad (`scentSrEncounterForPickup`, :16786), and its eaten stages are `Q4_MUFFIN_STAGES` (:1339), the SHRINK verb.

## Position on the census ambiguity (the muffin)
On the census's own terms the starstuff muffin is wg9 geometry: Row 5's Si counts its meshes. But its existing smell and taste are **other rows' mechanisms**:
- the S-SWEET pickup pad is the scent-spacing / Q1 pickup route;
- the SHRINK stages are Q4's muffin consumption.

They key to **eating** a muffin, not to the geometry's objects standing in the world. Neither is claimed or re-labelled here, and both are guard-pinned as untouched. Both new legs below rest only on the **gummy bears**, which had no scent class and no drawn shape before this unit. The ambiguity is therefore not load-bearing for this return.

## Per-leg evidence

| Leg | Mechanism (file + symbol) | Player path that invokes it |
|---|---|---|
| **Sm (NEW)** | game3.js ROW5SMTA pure block (:7839–:7909). **Input:** the bear's own candy colour, `GUMMY_CANDY_HEX` = 0xff8fb3 (:18056). The literal in `buildGummyMesh` is named and now drawn from the constant, so the body is unchanged. **Route:** `row5HueOf` (:7866) gives a hue of 340.7°. `row5HueClass` (:7878) picks the resting class whose GROK-1B hue band lies nearest: inside a band = that class; state-marked classes (S-DANGER) are never chosen; a tie or a grey gives no class. The result is **S-SWEET** (326–336°, "honey, flower, fruit": candy). This is a derivation from the shipped table's own hue column, not a hand map; the kind table has no gummy, and no block or kind class is re-used. The hex comes only from SCENT_CLASSES, at SCENT_UI_ALPHA_MAX. **Drawn:** `row5GummyMark` (:18127) adds a flat ring at the bear's feet, a child of the bear's own group, in that hex: a faint full ring (½ cap) plus the filled arc (at the cap). | Walk into a meadow realm (Nova, the start realm, has two bears at its home spots). Each bear stands on a pale candy-pink S-SWEET ring that bobs and turns with it. |
| **Ta (NEW)** | `row5GummyFrame` (:7896) resolves `shapeRecipe("gummy")` → **ROUND**, primitive `bear-cub-block`. The verb is **FILL** through the credit resolver's twelfths. **Quantity:** the bear's own wander from home, `row5GummyTwelfths` (:7891) = max(\|gx−hx\|, \|gy−hy\|) in twelfths of the 6-cell leash `_gummyTick` holds (ROW5_GUMMY_LEASH), capped at 12. That is 0 at home, 2/12 per cell and 12/12 at the leash. An amble-away push past the leash stays at 12. **Drawn:** the ring's filled arc is twelfths/12 of a turn, rebuilt only when the twelfths change. `syncGummyMeshes` calls it for every live bear in view (:18114) after the position and turn. | Watch a bear wander: the arc grows as it strays from home and shrinks as it drifts back. Run at it: it ambles away and the arc jumps toward full. |

Readable in play: `NOVA_FOX3.gummyMark5()` (:32223) returns the frames of the bears in view: id, wander, twelfths, arc, class and accent.

## Rejected alternatives
1. **Tinting the bear's body or emissive toward the class.** This would alter the standing Si look (the candy's wg7 accent2 lean), so I rejected it. The class is drawn on the bear's own new mark instead.
2. **S-SWEET by hand ("gummies are candy").** That would be a hand mapping. The class comes from the candy hex through the table's hue column, and only coincides with the plain reading.
3. **Keying to the rendered candy after the accent2 lean.** That is wg7's realm palette (Row 101 / Row 5 So territory) leaking into Sm, so I rejected it. For the record, the leaned candy across all six gummy realms is still 341–345°, which also gives S-SWEET.
4. **Ta from the bob or the amble-away flag.** The bob is the standing Ti. The flag is binary, not a measure. The wander from home is the quantity `_gummyTick` actually bounds.
5. **The muffin as the subject.** See the position above.

## Named deviations and risks
- **Arc start turns with the bear.** The ring is a child of the bear's group, so the arc's start turns as the bear faces the fox. That is by design: the arc starts at the bear's side.
- **Interpolation lag.** The wander is read from the integer cells (gx/gy), so the arc moves a tick ahead of the interpolated body.
- **Baselines not obtained:** demo368 and the older siblings (demo306/316/320/324/326/329/330/331/345/356/363) are not in this clone's builds/, and the hub (aletheia-core) is down. So PIN-R5SMTA-B is in the baseline-absent failure set. **Fail-on-base evidence instead:** I ran the pins against pristine origin/exo 448a64f `game3.js` + `world.js`. PIN-R5SMTA-0..3 FAIL by name and PIN-R5SMTA-G PASSES.
- **Play verification:** not run on the MCP play server in this unit, because it was not reachable from this seat, and browser automation is barred. The evidence is the code path plus the executing pins: the pure block runs against the real Q4 shapeRecipe and world.js SCENT_CLASSES, and the mesh wiring is string-pinned.
- No platform permission prompt was encountered.

## Unit suite (builds/demo369; same node layout for both runs)
- **Pristine** (origin/exo 448a64f, recorded first in this unit with the edits stashed): **4542 passed / 94 failed**. All 94 are in the baseline-absent set on this node.
- **This tree, run 1:** **4547 / 95**. **Run 2:** **4547 / 95**, with an identical failure set.
- **Delta:** +5 passes (PIN-R5SMTA-0..3, G) and +1 fail (PIN-R5SMTA-B, baseline absent). Otherwise identical to pristine; I diffed the FAIL lines. The F-GAME-127 gummy interpolation pins stay green.
- **Checks:**
  - `node --check` is clean on game3.js, test3.mjs and row5smta-pins.mjs.
  - NF_SHIP_EE appears exactly once, still reading `NF_SHIP_EE:4517`, so no stamp was minted.
  - The loader was rebuilt with `build3.py --lite`, regenerating the lite.html LOADER hash record; assets/4517 stays ignored.
  - world.js is untouched.
