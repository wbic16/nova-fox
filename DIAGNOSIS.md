# DIAGNOSIS — L2 "Glass Catches the Sun" (EE 2820, branch ee2820-l2-glassglint-b)

Tree read: builds/demo300/game3.js (identical in builds/demo304 before any edit).
Base: origin/exo 1510394f160923f809c47c3e17f9a30d41dc188c. Baseline: 3703 passed / 0 failed.
Evidence class: SEAT-READ source diagnosis. Nothing was rendered (no browser on this node).

## 1. What the lift does today

- Where: `tintChunkGroup(group)` (game3.js 2850), inside the ExoSand thermal tint pass
  (`stepThermal` -> `applyThermalTint`), at the **first sight of each geometry** (`xsBaseColors`
  WeakMap miss, ~2871-2905). It runs per mesh in `group.children`.
- Which faces: only **top faces** (`nor.getY(vi) === 1`) of a geometry whose cell passes
  `isSandBearingAt || glassStanding`, where
  `glassStanding = chiselYield(sub, realm, gx, groundHeightAt(gx,gz), gz).block === BLOCK.GLASS` (2886).
  Sand tops get only the grain mix; glass tops get grain mix x `lift`.
- What: line 2897 `const lift = glassStanding ? [1.35, 1.55, 1.9] : [1, 1, 1]` — a **constant**,
  same in every realm. It is multiplied into `rec.base` (the standing vertex colours), once.
- Stored: in the per-geometry record `xsBaseColors.get(geo).base` (Float32Array of vertex colours);
  per-frame warmth multiplies `base` into the live `color` attribute. It is baked, not per-frame.
- Reach: `applyThermalTint` calls `tintChunkGroup` only for chunks in the thermal field's warm
  set or previously tinted (2837-2842). So the lift lands on glass in chunks the thermal pass
  visits. This is existing behaviour and is NOT changed.
- Material: glass is `BLOCK.GLASS` (19) -> `TILE.GLASS` (5406, 5433). It is NOT in `GLOW_BLOCKS`
  (5437; ruling: glass is not a light source — pinned unchanged). The mesher (6141)
  routes `GLOW_BLOCKS.has(b) ? geo.glow : geo.opaque`, so glass shares the `opaque` bucket and
  its one MeshLambertMaterial per chunk with every other block: there is no way to give glass its
  own emissive today.

## 2. Mechanism chosen (smallest true one)

A **dedicated glass bucket**: in `buildChunkMesh`, `geo.glass` beside `geo.opaque`/`geo.glow`;
route `GLOW_BLOCKS.has(b) ? glow : (b === BLOCK.GLASS ? glass : opaque)`; the build loop
iterates `["opaque","glow","glass"]`. The glass bucket gets its own `MeshLambertMaterial`
(map, vertexColors, palette tint, emissive 0x000000, emissiveMap = the atlas, emissiveIntensity
0.45), registered in `chunkMats` (palette swaps keep working: `m.map`, `m.emissiveMap`,
`m.color`) and in a new `glassMats` set, deleted in `disposeGroup`. The material is tagged
`userData.glassGlint`.

Granularity achieved: **one material per chunk's glass** (chunk-material granularity). Finer
(per face) was not free: the mesher's buckets are per block KIND, and per-face glint would mean
rewriting vertex colours every frame (the thermal pass's per-geometry buffer upload).
Because the glint depends only on camera direction and the realm sun, every glass material takes
the same value in a frame; the step writes it to the set of live glass materials, and skips
the write when the level has not moved.

Portal-view chunks (`opts.register === false`) get the glass bucket and tint but are not
registered, so they do not glint (they are another realm's preview).

## 3. The tint (replaces the lift's visual effect)

`glassLiftFromLight(light)` (builds/demo304/glass.js, pure; takes a light record such as `lightFor(realm)`): take the realm light record's `hemiSky`
(`lightFor(realm).hemiSky`, the app's own sky/fog family), normalise so the largest channel is 1
(`unit`), then `lift_i = GLASS_LIFT_BASE + GLASS_LIFT_SPAN * unit_i` with BASE 0.9, SPAN 0.7.
The tint is computed from `lightFor(realm)` / `viewLight` at the call site. Mean lift stays near the old
constant (old mean 1.6); the old fixed cool bias is gone: the hue is the realm's.
Wiring: `tintChunkGroup` takes `glassLiftFromLight(viewLight(state.realm))` (the EE 2086
applied-light seam, so the Workshop is honoured) in place of the literal. Everything else in
that block (the grain fold, `glassStanding`, sand warmth, top faces only) is untouched.
Note (own observation): at nova, hemiSky is neutral grey (0x7c7c7c), so glass there is lifted
to a neutral 1.6 rather than the old cool 1.35/1.55/1.9. This follows from "derive from the
realm's light" and is a visible change at Nova Prime; stated, not decided.

## 4. The glint

Pure functions in glass.js (a new module; world.js is NOT edited, because two standing guards pin its sha256 - F-GAME-143 P10 and EE 2448 P9 - and L2 has no reason to move them; build3.py gains one part, `glass`, after `scheme`):
- `glassGlintFactor(view, sunPos)`: `cosA = dot(norm(view), norm(sunPos))` — the view direction
  aligned with the direction toward the sun (looking at it). Cone half-angle
  `GLINT_CONE_DEG = 35` (cos 0.8192). Outside the cone (cosA <= cosCone): exactly `1`.
  Inside: `1 + (GLINT_MAX - 1) * smoothstep((cosA - cosCone) / (1 - cosCone))`, `GLINT_MAX = 1.6`.
  Base is 1. Degenerate input (zero vector) returns 1.
- `glassGlintLevel(factor) = min(GLINT_CAP, (factor - 1) / (GLINT_MAX - 1))`, CAP = **0.85**
  (the scent halo's lerp cap, 8121, the house idiom).
Frame loop: `stepGlassGlint(now)` placed right after `stepWater(now)`. Cadence: every frame the
cheap dot product; material writes only when the level moved by >= 0.004 or the realm/light
changed. Per material: `emissive.copy(black).lerp(sunColor, level)` — the scent halo's
`copy(base).lerp(target, min(0.85, k))` path. The sun colour/direction come from
`viewLight(state.realm)`, cached per realm. New chunks pick the current level at build.
Cap: a lerp of at most 0.85 toward the sun colour at emissiveIntensity 0.45 (the glow bucket
uses 0.55). No new dynamic lights, no change to `GLOW_BLOCKS`.

## 5. Not touched

`chiselYield(...).block === BLOCK.GLASS` (2886), yields, the SAND warm-shade folding, the
grain fold, `GLOW_BLOCKS`, any non-glass block. CHANGES to existing glass: its faces move from the
`opaque` mesh to a `glass` mesh in the same chunk group (the raycast/collide paths read block data,
not meshes — verified by grep: `buckets`/`.opaque`/`.glow` have no other readers).

## 6. Falsifiers (pre-registered, PIN-L2-*)

(a) factor > 1 inside the cone, exactly 1 outside, synthetic camera/sun. (b) glass tint equals the
realm-derived colour for two named realms and differs between them. (c) GLOW_BLOCKS unchanged
(a guard). (d) the pristine demo300 baseline fails (a) and (b): its lift is a constant and it
exports neither function.

## 7. Unmeasured

Not rendered, not heard. Whether the glint reads as "glass catching the sun", whether 35 deg and
1.6 are the right size, and whether the Nova Prime hue change is welcome are all untested by eye.
