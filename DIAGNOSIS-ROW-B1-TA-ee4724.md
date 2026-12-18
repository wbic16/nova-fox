# DIAGNOSIS — Row B-1 Ta (EE 4724, producer, claude-ni-knight) — ALREADY COMPLETE, no change made

Seat: Opus (console reports claude-opus-5-5). Brief: ~/wake-brief.md, ROW B-1 — Gameplay #5, dopamine D2+D3, missing Ta (census EE 3080, PACKET-6).

## Verdict: ALREADY COMPLETE in the current tree — stopped per the brief, no code changed
The EE 3080 census verdict predates the leg's ship. The Ta leg was built at EE 4047, shipped live at EE 3853 (true EE), and re-scored FULLY PRESENT. The current exo head 448a64f carries it, wired and built. It already does exactly what this brief asks for:
- shapes come from the M6 family table, not freehand icons;
- the defeat floater takes the defeated kind's BEAST silhouette;
- the meet floater takes its own FIGURE archetype;
- both FILL as the count lands;
- no economy number was changed.

## Evidence
- **History:** commit `fb07f5b` ("ROW-B1-TA (EE 4047): Gameplay #5 D2+D3 taste->shape leg — floater shape glyphs from the M6 family table (defeat BEAST kind silhouette / meet FIGURE archetype, FILL as the count lands); shape only, no economy change") is an ancestor of origin/exo 448a64f. Its docs, `DIAGNOSIS-ROW-B1-TA-ee4047.md` and `MR-ENTRY-ROW-B1-TA-ee4047.md`, are at the branch root.
- **Ship and re-score record:** `cadence/CADENCE.md:757` reads `| ROW-B1-TA | 3272 | 3846 | 3853 | 3853 | 574 | 7 | shipped-live after b340 failure + b341 re-fire; row B-1 FULLY PRESENT (33/129) |`.
- **Mechanism site (file + symbol):** `builds/demo369/game3.js`, the `// ROWB1-BEGIN..END` block (:4290–4380):
  - `m6FloaterShapeFrame({source:"defeat", kind, wholeMinted})` → `shapeRecipe("monster:"+kind)`: BEAST, the kind's silhouette key and primitive. An unclassed kind falls back to the flux disc, ROUND.
  - `m6FloaterShapeFrame({source:"meet", …})` → `shapeRecipe("collect:"+id)`: FIGURE plus the met character's archetype.
  - Both use verb **FILL**: credit twelfths of the whole flux minted, or of the brought-home share.
  - `m6FloaterGlyph` gives the family clip form.
- **Rendered on the row's own floaters:** `coinFloater` (:25567) consumes the pending frame set through `setNextFloaterShapeB1`. It draws a `.coinfloat-glyph` span — the family's clip-path or border-radius silhouette, filled bottom-up in the floater's gold by the FILL percentage — ahead of the text, and stamps `dataset.shapeFamily / shapeVerb / silhouetteKey` on the floater. It is in the built index.html (×3).
- **Player paths:**
  - **D2:** defeat a monster → the defeat path sets `setNextFloaterShapeB1(m6FloaterShapeFrame({source:"defeat", kind: m.kind, wholeMinted: r.wholeMinted}))` (:20952) on the line before the shipped flux coinFloater, so the floater rises with the kind's silhouette glyph.
  - **D3:** meet a character for the first time → the meet path sets the meet frame (:10903) before its brought-home floater.
- **Economy untouched:** the shipped call lines are byte-identical and only the pending-seam line was added before each. PIN-RB1-6 guards this and passes on both trees.

## Tests (this run, current exo tree, unmodified)
- `node test3.mjs`: **4716 passed, 0 failed**, rc=0. PIN-RB1-1..6, PIN-RB1-9, PIN-RB1-B (pristine demo363 fails 1–5 by name) and PIN-RB1-BG all pass.
- NF_SHIP_EE:4517 appears exactly once in each of game3.js / index.html / lite.html and is not re-stamped. The working tree is clean apart from the untracked baselines. No pins were added because no code changed.

## Environment notes
- The hub is down, so nothing was pulled from it. The local baselines demo306/316/320/324/326/329/330/345/363/368 are all present. demo417 was not obtained.
- There was no MCP play server, so there was no live play-through. No permission or survey prompt appeared.

## Dispatch note (fifth stale dispatch in a row: 124, 31, 66, 102, B-1)
These five are exactly CADENCE.md lines 752–757 in order — the dispatcher appears to be walking the EE 3080 "missing Ta" list, which is the same list the EE 3272 wave already shipped. The next CADENCE ship rows after these (Rows 2, 12, 14, 18, 19, 15, 17, 33, 1, 96, 37, 43 …) are also closed. DIAGNOSIS-ROW-102-TA-ee4723.md lists 55 audit rows with no ship row in CADENCE.md, as candidates to dispatch instead.
