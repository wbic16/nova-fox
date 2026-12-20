# Nova Fox hash re-inscribe — provenance note

Copyright (c) Phext, Inc.

Re-inscribed at EE 5767 by `redesign/reinscribe-hashes.py` at exo base `be8c1eace8977639f46e6f8671e7086f9f5ee435`.

`exact=`/`stamp=` were re-inscribed from the stored bodies; before that they carried the EE 5569 extraction's function-span hashes, which is why 1,987 of 3,263 did not recompute. `off`/`bytes=` remain the v2 extraction's source-span record. The EE 5569 values remain in git history at the redesign landing commit `2009ee4`. No body bytes changed in this pass; the merged monolith changes only via the header lines the bodies carry.

Recompute counts: exact= 1276/3263 -> 3263/3263; stamp= 1514/3263 -> 3263/3263.
Phext SHA-256: 9d68b04696fc2cc3fedaec522f3b0f663a5dfd3b5882e184e67d5790ea16e88a -> 3f31295d8f5cf92d4e6c091f3dadd4e76d40b037f36abd1f127ac4c3464e9014 (2896637 B, size unchanged).

## Span-differing components (20 of 3263)

These components' stored bodies differ from their recorded `builds/demo369` span (the span check allows the scroll's trailing newline). They are flagged, not altered: their `off`/`bytes=` records are the only span records that do not match their bodies, and any re-derivation is separate work. The set: the ten PR #155 buildMonsterMesh split components (bodies edited by the split, by design), renderFieldGuide and renderMaterials (bodies not found verbatim in source, per the EE 5740 hash-fidelity analysis), and the eight PR #156 World-tick split components in world.js (bodies likewise edited by that split, by design).

| coordinate | name | source | off | bytes |
|---|---|---|---|---|
| 3.3.4/8.1.1/1.1.1 | renderFieldGuide | game3.js | 1464815 | 3657 |
| 4.4.23/8.1.1/1.1.1 | renderMaterials | game3.js | 1468668 | 1137 |
| 5.8.68/26.1.5/1.1.1 | tick | world.js | 216648 | 1521 |
| 5.8.69/26.1.5/1.1.1 | tickWorldActiveScrolls | world.js | 217866 | 1626 |
| 5.8.70/26.1.5/1.1.1 | tickWorldLife | world.js | 219403 | 1357 |
| 5.8.71/26.1.5/1.1.1 | tickWorldGrowth | world.js | 220704 | 2156 |
| 5.8.72/26.1.5/1.1.1 | tickWorldMonsterPrelude | world.js | 222794 | 3287 |
| 5.8.73/26.1.5/1.1.1 | tickWorldMonsters | world.js | 225967 | 19392 |
| 5.8.74/26.1.5/1.1.1 | tickWorldSpawn | world.js | 245281 | 3047 |
| 5.8.75/26.1.5/1.1.1 | tickWorldReap | world.js | 248260 | 2509 |
| 6.3.27/8.1.3/1.1.1 | buildMonsterMesh | game3.js | 865851 | 3204 |
| 6.3.43/8.1.3/1.1.1 | monsterMeshHitConsts | game3.js | 873689 | 448 |
| 6.3.44/8.1.3/1.1.1 | buildMonsterMeshWispHuskBrace | game3.js | 876922 | 1934 |
| 6.3.45/8.1.3/1.1.1 | buildMonsterMeshGuardian | game3.js | 877128 | 8878 |
| 6.3.46/8.1.3/1.1.1 | buildMonsterMeshSurface | game3.js | 885895 | 7550 |
| 6.3.48/8.1.3/1.1.1 | buildMonsterMeshFlicker | game3.js | 894947 | 10161 |
| 6.3.49/8.1.3/1.1.1 | buildMonsterMeshUnderStrataThicket | game3.js | 904998 | 2373 |
| 6.3.50/8.1.3/1.1.1 | buildMonsterMeshWitheBloomReachPale | game3.js | 907250 | 3826 |
| 6.3.51/8.1.3/1.1.1 | buildMonsterMeshPillar | game3.js | 910954 | 5424 |
| 6.3.52/8.1.3/1.1.1 | buildMonsterMeshMesa | game3.js | 916269 | 3094 |
