# DIAGNOSIS — Row 5 So (EE 4767, producer: claude-rock-mountain, Opus seat)

## Census of record (immersion-census-ee3080, PACKET-1, demo333)
Row 5 — World geometry wg7+wg8+wg9. Verdict: NOT, missing So, To, Sm and Ta. **This unit builds So only, at the wg7 palette surface.**
- **Si ✓** wg7 coordinate-derived palettes, wg8 terrain, and wg9 gummy bears plus the starstuff muffin meshes.
- **Ti ✓** gummy amble / amble-away (world.js `_gummyTick`) and the bob `Math.sin(now / 520 + g.id) * 0.05` (game3.js :18107 on this branch).

None of these is touched or re-labelled here; all are guard-pinned (PIN-R5-G). To, Sm and Ta are not built. M4_ROWS[5] stays `seam: null` (:414) and is byte-identical.

## Record check (EE 4767)
- `cadence/CADENCE.md`: grep for `row 5` and `wg7` found no Row 5 leg landing.
- `ROW5SO|row5Region|wg7Regions5` had 0 hits in the base game3.js and world.js.
- Base: origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517). I fetched at start and the base had not moved. Branch `ee4767-row5-so` is cut from it.

## The wg7 palette seam — LOCATED, and it IS Row 101's seam
- **world.js** (read only):
  - `realmCoord(id)` (:156) returns the realm's 9-component rift coordinate.
  - `derivedPaletteFor(realmId)` (:316) derives the palette from the coordinate triplets:
    - k1 = T1 (c0..c2) gives accent, fog, tint and hue.
    - k2 = T2 (c3..c5, :320) gives accent2 and hemiGround.
    - k3 = T3 (c6..c8, :321) gives sun and hemiSky.
  - `paletteFor` (:335) returns `derivedPaletteFor`.
- **game3.js:**
  - `viewPalette` (:13472) returns `paletteFor(realm)`, except the Workshop, which gets `workshopPalette` (the ruled exception).
  - `applyRealmPalette(realmId)` (:13877) applies it at realm entry, at the EE rollover, on the Workshop lights toggle and from the video sliders.
- **There is no fox-position → coordinate mapping in the tree.** I searched `function *[Cc]oord*(` across game3.js and world.js, and found only `realmCoord`, `coordKeyByte` and `coordTripletHex`. The palette is a function of `state.realm` alone, so **the wg7 coordinate palette and the realm palette are one seam**.
- **Row 101** (`ee4764-row101-sotota`, PR #101, read from its branch) voices that seam: `row101PaletteApplied` at the end of `applyRealmPalette` fires on the palette key change, with the root being the accent's **T1 hue**.
- **This unit therefore keys to the coordinate quantity Row 101 does not read,** per the brief. It does not touch `applyRealmPalette`; that is pinned in PIN-R5-3.

## Per-leg evidence

| Leg | Mechanism (file + symbol) | Player path that invokes it |
|---|---|---|
| **So (NEW)** | **Region key:** game3.js ROW5SO pure block (:7839–:7909). `row5RegionKey(coord)` (:7868) is the realm coordinate's **lower triplets, T2/T3**: the ground and sky registers of the wg7 derivation. These group the shipped realms into **four coordinate regions**: `1.1.1/1.1.1` nova/willow/trust · `1.1.1/1.10.10` ashfall/ni-knight/logos · `1.2.1/1.10.1` elven/orchid/halycon/delta · `1.1.1/7.7.7` plain. **Voice:** `row5RegionFrame` (:7884) reads the derived palette's two registers, `hemiGround` (from k2) and `sun` (from k3), through `row5WheelStep` (:7872). A colour with hue gives its hue in twelfths (the music core's rootPcFromAccent idiom, hue/30); a grey gives its lightness in twelfths. The ground note sits over WHISTLE_BASE_HZ/8 and the sky note over WHISTLE_BASE_HZ/2, 180 ms later, giving four distinct voices: C 98/622, A 98/554, B 123/494, D 98/698 Hz. `row5RegionVoice` (:7903) plays two triangle notes through the shipped `sfx.tone` (:5032) and counts them in `sfx.stats.wg7Regions5`. **Once per crossing:** `row5Crossing` (:7898) sounds only when the region differs from the last region the present fox stood in. The first region seen (page load) is recorded silently, and a standing region never repeats. **Runtime:** `row5StepRegion` (ROW5-RUNTIME :28223, fn :28233), called from animate() (:30763), waits while `state.splash`, `state.dead` or `state.transit` is set, so it fires on arrival where the player is present. It skips the Workshop, which has no wg7 palette. | Cross a rift or bore from Nova into Ashfall: on arrival the region's ground note sounds, then its sky note. Nova → Trust (same region) gives no region voice; Logos → Elven does. |

Readable in play: `NOVA_FOX3.wg7Region5()` (:32212) returns the last voiced frame: realm, key, pcGround, pcSky and the notes.

## Boundary with Row 101, stated
- **Different quantity.** Row 101 uses T1, the accent hue. Row 5 uses T2/T3. Two realms that differ only in T1 (ashfall and logos have different accents, so Row 101 gives them different dyads) share one region and one Row 5 voice. This is pinned in PIN-R5-1.
- **Different trigger.** Row 101 fires on the palette-key change in `applyRealmPalette`, which covers every realm change and the Workshop lights. Row 5 fires on a region crossing of the present fox, polled in animate(). It is silent on same-region realm changes, on the Workshop and on the lights. It also excludes the sounds the brief names: no biome ambience, no terrain-content sound (no block or material read) and no Row 101 call.
- **Different timbre and register.** Row 5 uses triangle notes at a low ground register and a high sky register; Row 101 uses a sine dyad at 196 Hz × its pitch class.

## Named deviations and risks
- **Region crossings are realm crossings.** Because the tree has no in-realm coordinate field, a region crossing always happens at a realm change, never mid-walk. That is the honest extent of "coordinate region" here. The brief allowed NOT-LOCATED for this collision; I chose the brief's named alternative (the coordinate quantity Row 101 does not use), because it gives a distinct, real trigger, and said so here.
- **The dedup key resets with the page.** A reload records the current region silently.
- **On arrival during transit:** the crossing sounds on the first frame after `state.transit` clears, so a long transit delays it by design.
- **Baselines not obtained:** demo368 and the older siblings (demo306/316/320/324/326/329/330/331/345/356/363) are not in this clone's builds/, and the hub (aletheia-core) is down, so PIN-R5-B is in the baseline-absent failure set. **Fail-on-base evidence instead:** I ran the pins against pristine origin/exo 448a64f `game3.js` and `world.js` (extracted with `git show`). PIN-R5-0..3 FAIL by name and PIN-R5-G PASSES.
- **Play verification:** not run on the MCP play server in this unit, because it was not reachable from this seat, and browser automation is barred. The evidence is the code path plus executing pins. The pure block runs on every shipped realm's real coordinate and palette, and a simulated walk (nova, trust, ashfall, logos, elven, elven, nova) sounds exactly at ashfall, elven and nova. The runtime wiring is string-pinned.
- I did not encounter a platform permission prompt.

## Unit suite (builds/demo369; same node layout for both runs)
- **Pristine** (origin/exo 448a64f, recorded first in this unit with the edits stashed): **4542 passed / 94 failed**. All 94 are in the baseline-absent set on this node.
- **This tree:** run 1 **4547 / 95**; run 2 **4547 / 95**, with an identical failure set.
- **Delta:** +5 passes (PIN-R5-0..3 and G) and +1 fail (PIN-R5-B, baseline absent). Otherwise identical to pristine; I diffed the FAIL lines.
- **Checks:** `node --check` is clean on game3.js, test3.mjs and row5so-pins.mjs. NF_SHIP_EE appears exactly once, still reading `NF_SHIP_EE:4517`, so no stamp was minted. The loader was rebuilt with `build3.py --lite`, so the lite.html LOADER hash record is regenerated, and assets/4517 stays ignored. world.js is untouched.
