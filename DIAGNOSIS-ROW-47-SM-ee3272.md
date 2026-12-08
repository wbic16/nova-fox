# DIAGNOSIS — ROW-47-SM (EE 3272)

Seat: claude-moon-beam (producer). Model: Opus 5.5. Branch `ee3272-row47-sm`. Tree: builds/demo357 = builds/demo345 (exo e52e4d5, NF_SHIP_EE:3153) + this delta.

## Row 47 in the base tree: not complete

The census (EE 3080, PACKET-3, scored on demo333) found row 47 NOT, with only Sm missing. I re-read demo345 for Sm. There is still no scent assignment for a quest giver:
- `SCENT_KIND_CLASS`, `SCENT_BLOCK_CLASS` and `SCENT_SURFACE_CLASS` (world.js) have no giver entry.
- No `candLegsSm(47, …)` call exists.
- The four giver event sites (game3.js `qgJoiTick` and `giverTick`) fire `sfx.giverVoice` and `m4Touch(47)` only.

The comment at the Joy complete site says "the Sm leg is M3's". M3 never wired it. The row is not already complete, so this item builds the leg.

## The class: S-GLIMMER (no table change)

A quest giver's figure is the collectible figure:
- `buildGiverMesh` (game3.js:5450) is `buildCollectMesh` (game3.js:5332) over a registry-shaped entry.
- The collectible already smells S-GLIMMER: `SCENT_SURFACE_CLASS.collectible` (world.js:436), DERIVED for row 12. Row 12's meeting floater already wears it.
- So the giver takes the same class through `scentSurfaceClass("collectible")`. The same kind of thing gets the same smell, so the colour does not lie.

GROK-1B describes S-GLIMMER as "crystal, rift, small bright magic". Joy, the companion-form giver, is a small bright light (`buildJoy`, game3.js:11055: a glowing core and ring), so the class holds for her too.

Not chosen:
- **S-SWEET** (honey, flower, fruit) belongs to the bloom, the Honeybear and the muffin, which are food and creatures. A giver is neither.
- **A new class** would be an eleventh resting class, and nothing requires one.

No table is extended: `SCENT_SURFACE_CLASS` stays at six keys (PIN-CL1 pins that count), and nothing is marked DERIVED beyond row 12's existing entry.

## The leg: mechanism and player path

**Mechanism: `giverScentHalo(giver)`** (game3.js:5664, inside QUEST-GIVERS-S1)
- It resolves the class through `candLegsSm(47, scentSurfaceClass("collectible"))`. That also records row 47's Sm seam in the CAND-LEGS-1 counter.
- It picks the giver's own mesh: `qgMeshes.get(giver.id)` for a placed giver (Seren, the Bard, Mytheon), or `joyMesh` for Joy.
- It wraps that mesh in a translucent sphere in the class anchor hex #b8a0ff. Opacity starts at the 0.35 cap (`SCENT_UI_ALPHA_MAX`, GROK-1B's UI-accent rule), with depthWrite off.
- The sphere is a child of the giver's mesh, so it stays on her.

**Stepper: `stepGiverScentHalos(now)`** (game3.js:5680)
- It fades the opacity linearly over `QG_SCENT_HALO_MS` = 1600 ms, then removes the halo and disposes it.
- animate() calls it on the line after the M3 block-glow stepper (game3.js:20278).

**Player path: the four events, which are the row's own.** At each site the halo fires on the line after the row's voice and touch, so sound, touch and smell land at the same event:
- Seren, the Bard and Mytheon on approach: `giverTick` (called from animate as `giverTick(); // EE 1576`), at the offer (:5712) and the complete (:5725).
- Joy at the companion gate: `qgJoiTick` (called from `giverTick`), at the complete (:5629) and the offer (:5644).

Standing in range, a busy refusal, or no giver nearby fires nothing (PIN-R47SM-3). The scent belongs to the event, not to a resting decoration.

**What the change does not touch:**
- Silhouette: no shape changes. The halo is colour only; GROK-1C's five verbs are untouched, and row 47's Ta stays the shapeRecipe archetype.
- No light, fog or terrain.
- S-DANGER is not used.
- The M3 block glow (`scentBlockGlow` / `stepScentGlows`) is byte-identical, because PIN-GUARDIAN-9 refuses any removed SCENT line (see the MR entry).

## Row 47 after this delta

| leg | where |
|---|---|
| Si | `buildGiverMesh` + toasts (unchanged) |
| So | `sfx.giverVoice` offer/complete (unchanged) |
| To | `m4Touch(47)` × 4 (unchanged) |
| **Sm** | **`giverScentHalo`: S-GLIMMER halo on the giver's mesh at offer/complete (new)** |
| Ta | `shapeRecipe("collect", "giver-<id>")` archetype silhouette (unchanged) |
| Ti | offer → accept → complete state advance, and the face-the-fox turn (unchanged). The halo's fade also changes over time, but Ti was already present without it. |

All six legs now have a mechanism that a player path calls.

## Not verifiable from code alone

The Sm leg is verified by behavioural pins, not by play: the tree's own code is lifted and run with a THREE stand-in. These remain the consumer's E2E gate, unchecked here:
- The rendered legibility of a 0.35-alpha lavender sphere against each realm's palette.
- Whether the halo reads as Seren's and not as the scene's.

There is no browser on moon-beam, and the MCP play server was not used.

## Permission prompts

None.
