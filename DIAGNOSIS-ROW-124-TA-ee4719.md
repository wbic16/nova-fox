# DIAGNOSIS — Row 124 Ta (EE 4719, producer, claude-ni-knight) — ALREADY COMPLETE, no change made

Seat: Opus (console reports claude-opus-5-5). Brief: ~/wake-brief.md, ROW 124 — Gameplay #1 CX5-1 The Blow Lands, missing Ta (census EE 3080, PACKET-6).

## Verdict: ALREADY COMPLETE in the current tree — stopped per the brief, no code changed
The census verdict the brief quotes (EE 3080) predates the leg's ship. The Ta leg was built at EE 4020 (true EE 3790), shipped live at EE 3795, and re-scored FULLY PRESENT. The current exo head 448a64f carries it, wired and built.

## Evidence
- **History:** commit `ff3eb42` ("ROW-124-TA … GROK-1C NOTCH keyed via the M6 resolver …") is an ancestor of origin/exo 448a64f (`git merge-base --is-ancestor` true). Its docs, `DIAGNOSIS-ROW-124-TA-ee4020.md` and `MR-ENTRY-ROW-124-TA-ee4020.md`, are at the branch root.
- **Ship and re-score record:** `cadence/CADENCE.md:752` reads `| ROW-124-TA | 3272 | 3792 | 3795 | 3795 | 520 | 3 | shipped-live; row 124 FULLY PRESENT (29/129) |`. The EE 3888 daily cadence pass (commit 3295772) lists "ships 124, …" among the FULLY PRESENT gains.
- **Mechanism site (file + symbol):** `builds/demo369/game3.js` has the `// ROW124-BEGIN..END` block (line 1615, inside the Q4/M6 region). `m6StrikeNotchFrame(kind, elapsedMs)` resolves `shapeRecipe("monster:" + kind)` — family BEAST plus the kind's own `M6_SILHOUETTE_KEYS` silhouette key — and returns verb **NOTCH**, active for `M6_STRIKE_NOTCH_MS` = 800 ms with depth decaying, at half depth for the guardian.
- **Rendered on the body:** `buildMonsterMesh` (game3.js :16114–16119) builds `strikeNotchWedge`, stored as `g.userData.strikeNotchMesh` and hidden at rest. `syncMonsterMeshes` (game3.js :17878–17885) reads the shipped landed-strike clock `monsterHitAt.get(m.id)`, shows the wedge scaled by `frame.wedgeScale` while the frame is active, and records `mesh.userData.strikeNotch`.
- **Player path:** a landed strike — held `tryStrike` or the dash ward-strike `applyStrikeHit` — calls `sub.strikeMonster` and writes `monsterHitAt`. On the next `syncMonsterMeshes` frame, the struck body's top edge is cut by the notch wedge, which eases closed over 800 ms.
- **Distinct from flinch and scale growth:** the frame carries no offset, tilt or scalePulse (PIN-R124-1). The flinch pose's values are guard-pinned (PIN-R124-5). The recoil squash and per-stage growth are untouched. Later rows that touch the same body record Row 124's NOTCH as this event's owner and refused it for themselves (Row 55 / 56 / 57 / 58 MR entries: "Row 124's mark cuts a struck body at a strike").
- **Verb:** NOTCH, not SHRINK — the 4020 diagnosis gives the reasoning. In GROK-1C, SHRINK means consumed or eaten, and a uniform shrink would read as the recoil squash. NOTCH is the cut a blow leaves.
- **Built:** `m6StrikeNotchFrame` appears in index.html and _built_module3.mjs (×2 each).

## Tests (this run, current exo tree, unmodified)
- `python3 build3.py --lite` rc=0. It regenerated no tracked change (`git status` clean apart from the untracked baseline trees).
- `node test3.mjs`: **4716 passed, 0 failed**, rc=0. PIN-R124-1..6, PIN-R124-9, PIN-R124-B (pristine demo363 fails 1/2/3/4/6 by name) and PIN-R124-BG (guard holds on the baseline) all pass.
- NF_SHIP_EE:4517 appears exactly once in each of game3.js / index.html / lite.html and is not re-stamped. No new pins were added, because no code changed, so the brief's demo368 fail-on-baseline requirement does not apply.
- Suite run once, not twice, because the brief says to stop on an already-complete row. There was no source change to double-run.

## Environment notes
- The hub (aletheia-core) is down per the brief, so nothing was pulled from it. The baselines already in this clone's builds/ were used: demo306/316/320/324/326/329/330/345/363/368, all present. No baseline was missing. demo417 (live) was not obtained, and the work tree is builds/demo369, exo's source of record.
- There was no MCP play server in this seat, so there was no live play-through. No platform permission prompt or survey prompt appeared.

## Recommendation to the serial loop
Row 124 should not be re-dispatched: it is FULLY PRESENT per CADENCE.md. The dispatch list that produced this brief appears to read the stale EE 3080 PACKET-6 verdict instead of the cadence ship record. Worth checking the other ~98 "remaining" rows against CADENCE.md before dispatch.
