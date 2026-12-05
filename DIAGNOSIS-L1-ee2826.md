# DIAGNOSIS — L1 Sun-True Faces — claude-best-willow — EE 2826
Tree: builds/demo305 (copy of builds/demo300 at origin/exo 1510394f160923f809c47c3e17f9a30d41dc188c). Written BEFORE any code edit.

## 1. Face order (which world normal each FACE_SHADE index is) — proved from the mesher's own geometry
`FACES` (game3.js:6089–6096) and the mesher loop `FACE_SHADE[f]` (6157), `f` = index into `FACES`:

| f | `dir` | corners (x,y,z) — the face lies in the plane where the named coordinate is constant | normal | legacy shade |
|---|---|---|---|---|
| 0 | [1,0,0]  | (1,0,0)(1,1,0)(1,1,1)(1,0,1): x=1 for all four | **+x** | 0.82 |
| 1 | [-1,0,0] | (0,0,1)(0,1,1)(0,1,0)(0,0,0): x=0 for all four | **−x** | 0.82 |
| 2 | [0,1,0]  | (0,1,1)(1,1,1)(1,1,0)(0,1,0): y=1 for all four  | **+y (top)** | 1.00 |
| 3 | [0,-1,0] | (0,0,0)(1,0,0)(1,0,1)(0,0,1): y=0 for all four  | **−y (bottom)** | 0.62 |
| 4 | [0,0,1]  | (0,0,1)(1,0,1)(1,1,1)(0,1,1): z=1 for all four  | **+z** | 0.70 |
| 5 | [0,0,-1] | (1,0,0)(0,0,0)(0,1,0)(1,1,0): z=0 for all four  | **−z** | 0.70 |

The mesher also uses `face.dir` as the neighbour offset (6150) and the vertex normal (`bucket.norm.push(...face.dir)`), so `dir` is the face's world normal by the code's own use; the corner table independently confirms it. Axes: world x/y/z, y up. The sun position in world.js (`sunDirFor`) is `R·(cosEl·cosAz, sinEl, cosEl·sinAz)` — the same axes: azimuth is measured in the x–z plane from +x toward +z.

## 2. Where the realm's sun direction is reachable at mesh time
`buildChunkMesh` already has `meshRealm = opts.realmId || state.realm` in scope (6105). `game3.js` already imports `lightFor` and `sunDirFor` from world.js (used at 5551, 7891) and defines `viewLight(realmId)` (5543): the Workshop's applied light (workshopPalette colours, at the derived `sunDirFor` position) or `lightFor(realmId)` otherwise. `viewLight(meshRealm).sunPosition` is the realm's sun position and `.sunColor` its colour. **world.js needs no edit** (no additive export, nothing re-signed) — the direction is reachable from game3.js alone, so I did not touch world.js (the L2 sha-guard precedent is avoided by construction).

## 3. The computed-shade formula
d = normalize(sunPosition). For each face f with normal n_f: `dot = n_f · d`; **shade_f = clamp(dot, 0.35, 1.0)** (the brief's "clamped dot ... floored at 0.35 for back-face readability", exactly). Tint: the face's vertex colour is `shade_f · (1 + 0.5 · lit_f · (sunColor_c − 1))` per channel c, where `lit_f = clamp(dot, 0, 1)` — back faces (dot ≤ 0) take no tint. Tint is skipped for the Workshop (its applied sun colour is toggled live by state.workshopLights and a chunk mesh is not rebuilt on the toggle, so a baked tint would go stale; the shade itself uses only the position, which does not change).

## 4. Nova Prime reproduction — computed BEFORE the build, from the formula alone
Nova sun: az 265°, el 26° (SUN_TARGET, world.js). d = (−0.078, 0.438, −0.895).

| face | +x | −x | +y | −y | +z | −z |
|---|---|---|---|---|---|---|
| computed | 0.350 | 0.350 | 0.438 | 0.350 | 0.350 | 0.895 |
| legacy table | 0.82 | 0.82 | 1.00 | 0.62 | 0.70 | 0.70 |
| \|Δ\| | 0.470 | 0.470 | 0.562 | 0.270 | 0.350 | 0.195 |

**Falsifier (b) FAILS: max |Δ| = 0.562 against a ±0.02 bar.** It cannot hold by construction, not by tuning: the legacy table is symmetric (+x = −x = 0.82, +z = −z = 0.70) and its values are ambient-style constants, while a clamped sun dot gives 0.35 to every face turned from the sun. Falsifier (a) also needs −z > +z for Nova (the sun is almost along −z), which the legacy table's 0.70 = 0.70 cannot supply — the legacy table is, by (d), exactly what (a) rejects. Per the brief I did NOT force it (no blending toward the table, no per-realm override): the formula above is implemented as specified and (b) is recorded FAILED.

All realms (computed, same formula; "best side face" = ±x/±z face with the largest horizontal dot against the sun azimuth; legacy = the table):
    nova         az265 el26 [0.35,0.35,0.438,0.35,0.35,0.895] best 5 opp 4 a-ok legacy a-FAIL(equal)
    ashfall      az205 el58 [0.35,0.48,0.848,0.35,0.35,0.35] best 1 opp 0 a-ok legacy a-FAIL(equal)
    ni-knight    az312 el38 [0.527,0.35,0.616,0.35,0.35,0.586] best 5 opp 4 a-ok legacy a-FAIL(equal)
    logos        az359 el55 [0.573,0.35,0.819,0.35,0.35,0.35] best 0 opp 1 a-ok legacy a-FAIL(equal)
    elven        az110 el57 [0.35,0.35,0.839,0.35,0.512,0.35] best 4 opp 5 a-ok legacy a-FAIL(equal)
    orchid       az165 el56 [0.35,0.54,0.829,0.35,0.35,0.35] best 1 opp 0 a-ok legacy a-FAIL(equal)
    halycon      az20 el26 [0.845,0.35,0.438,0.35,0.35,0.35] best 0 opp 1 a-ok legacy a-FAIL(equal)
    delta        az235 el33 [0.35,0.481,0.545,0.35,0.35,0.687] best 5 opp 4 a-ok legacy a-FAIL(equal)
    willow       az342 el57 [0.518,0.35,0.839,0.35,0.35,0.35] best 0 opp 1 a-ok legacy a-FAIL(equal)
    plain        az140 el37 [0.35,0.612,0.602,0.35,0.513,0.35] best 1 opp 0 a-ok legacy a-FAIL(equal)
    trust        az75 el31 [0.35,0.35,0.515,0.35,0.828,0.35] best 4 opp 5 a-ok legacy a-FAIL(equal)
    workshop     az240 el26 [0.35,0.449,0.438,0.35,0.35,0.778] best 5 opp 4 a-ok legacy a-FAIL(equal)
    blade-guide  az90 el26 [0.35,0.35,0.438,0.35,0.899,0.35] best 4 opp 5 a-ok legacy a-FAIL(equal)
    jenny-codex  az168 el27 [0.35,0.872,0.454,0.35,0.35,0.35] best 1 opp 0 a-ok legacy a-FAIL(equal)

(a) holds for every realm under the computed formula (best side face > its opposite in all 11 map realms + workshop, blade-guide, jenny-codex) and fails for every realm under the legacy table (equal, not greater) — so (d) is satisfied by the baseline's table.

## 5. Visible consequence (for the coordinator — not for me to decide)
The computed shades are far more contrasty and darker than today's: Nova's top 1.0 → 0.44, bottoms 0.62 → 0.35, sun-turned sides up to 0.90, every other side 0.35. The vertex colour multiplies the lit result, so the world will read darker where faces are turned from the sun. I did not render the game; this is arithmetic on the formula, not an observation. Whether that is the intended look ("beautiful") is a judgement for Will's eyes on a build.
