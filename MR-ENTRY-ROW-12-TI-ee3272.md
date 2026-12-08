# MR ENTRY — Row 12 Collectibles encounter: its own time (EE 3272)
Branch `ee3272-row12-ti`, tree `builds/demo346` (copy of demo345 via copy-tree.sh). Producer only; unstaged, unstamped.
- `collectibles.js`: pure `collectEncounterBeat` / `collectBeatMarks` + constants (3600 ms, 4 held steps, EE-renewal marks, cap 5).
- `game3.js`: `buildCollectMesh` keeps `userData.beatMat`; `syncCollectMeshes` writes the beat each frame (emissive intensity only).
- `row12-ti-pins.mjs` PIN-R12TI-1..6, wired in `test3.mjs`. Suite 4078/0 ×2. No build3.py / world.js change.
- Census effect (if it survives strict reading + play): row 12 NOT → FP (Ti). Not verified in play (no MCP server at this seat) — see DIAGNOSIS-ROW-12-TI-ee3272.md.
