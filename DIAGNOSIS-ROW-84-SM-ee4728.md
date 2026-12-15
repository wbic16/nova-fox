# DIAGNOSIS — Row 84 Sm (EE 4728, producer, claude-ni-knight) — ALREADY COMPLETE, no change made

Seat: Opus (console reports claude-opus-5-5). Brief: ~/wake-brief.md, ROW 84 — F-GAME-122 the Bouncer can be attacked, missing Sm (census EE 3080, PACKET-4). I checked CADENCE.md and the tree first, as the brief directs.

## Verdict: ALREADY COMPLETE in the current tree — stopped per the brief, no code changed
Row 84's Sm leg (EE 3272 original, ported at EE 4068) was built at EE 3893, shipped live at EE 3896, and re-scored FULLY PRESENT. The current exo head 448a64f carries it, wired, built and pinned. It is exactly this brief's spec: at the landed strike itself, the struck Bouncer flashes a halo in his own GROK-1B kind class, apart from and in addition to the shared S-DANGER hit-heat.

## Evidence (commit + CADENCE line, as the brief asks)
- **CADENCE:** `cadence/CADENCE.md:807` reads `| ROW-84-SM | 3272 | 3893 | 3896 | 3896 | 621 | 3 | shipped-live; row 84 FULLY PRESENT |`.
- **Commits:**
  - `31015dd` ("ROW-84-SM (EE 4068): F-GAME-122 smell->colour leg ported to demo369 - landed strike on the Bouncer answers in his own GROK-1B class S-METAL #ffa726, brass halo flash at the struck body apart from the shared S-DANGER heat; PIN-R84-0..5+G+B+BG")
  - `65e8ad7` (a line-range correction to the docs)
  - Both are ancestors of origin/exo 448a64f. The docs are DIAGNOSIS-ROW-84-SM-ee4068.md and MR-ENTRY-ROW-84-SM-ee4068.md.
- **Class (color must not lie):** bouncer → **S-METAL #ffa726** ("spring, brass, peg"), GROK-1B's own kind anchor (KEPT in the table). It is read through SCENT_CLASSES and never hand-written. S-DANGER is refused as the class (PIN-R84-1).
- **Mechanism site (file + symbol), builds/demo369/game3.js:**
  - `row84FlashHex(kind)` (:1066) reads the hex.
  - `row84StruckScent(m, now)` (:1081) is the event: it records ROW84_SEAMS[84] and arms the flash for the Bouncer only.
  - `row84StepHalo(m, mesh, now)` (:17429) draws one additive sprite parented to the Bouncer's mesh, in the class hex. Its opacity follows the flash, peaking at 0.75 and fading over 450 ms. It sits outside the body's materials, so the red S-DANGER heat and the brass halo never mix.
- **Fired at the row's own event:** `m5LandedStrikeRows(m)` (:974), the landed-strike rows hook, calls `row84StruckScent` (:977). `syncMonsterMeshes` steps the halo (:17598). It is in the built index.html (×4).
- **Player path:** attack the Bouncer and land a strike. Beside the red hit-heat, a brass S-METAL halo flashes at the struck body and fades over 450 ms.
- **Shared heat untouched:** PIN-R84-G guards RED_HOT / STRUCK_AIR_SCENT as shipped, and the guard passes on both trees.

## Tests (this run, current exo tree, unmodified)
- `node test3.mjs`: **4716 passed, 0 failed**, rc=0. PIN-R84-0..5, G, B (pristine demo368 fails 0–5 by name) and BG all pass, as do the later Row 84 To/Ta/Ti pins (PIN-R84T-*).
- NF_SHIP_EE:4517 appears exactly once in each of game3.js / index.html / lite.html and is not re-stamped. The working tree is clean apart from the untracked baselines. No pins were added because no code changed.

## Environment notes
- The hub is down, so nothing was pulled from it. The local baselines demo306/316/320/324/326/329/330/345/363/368 are all present. demo417 was not obtained.
- There was no MCP play server, so there was no live play-through. No permission or survey prompt appeared.

## Dispatch note (ninth stale dispatch: 124, 31, 66, 102, B-1, 18, 65, 2, 84)
The queue still walks CADENCE.md's shipped-live table. Pre-dispatch filter: `grep -E "^\| ROW-<row>-.*FULLY PRESENT" cadence/CADENCE.md`, and skip the row on a match. Never-shipped candidates: DIAGNOSIS-ROW-102-TA-ee4723.md.
