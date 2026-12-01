# F-GAME-119 — NON-PRODUCER VERIFICATION of the resolution-grid fix (EE 1731–1733, 2026-11-30)

Verifier: a non-producer agent (not the EE 1725–1731 producer). Method: the verifier's own runs, hub-side on aletheia-core, of the grid driver shipped in the tree (`builds/demo167/verify-grid-119.mjs`, CDP against Playwright Chromium, extras ON, entered through the game's own path) against **demo167** (branch `ee1725-fgame119-grid` @ `4f1c1b5`, worktree `~/nf-f119-grid`), plus a full control run of the same driver against **head demo166** (exo `341ed59`, extracted by `git archive` from the branch's own base commit), plus the verifier's own striker probe (`striker-probe.mjs`, written for this pass). No producer numbers are copied; every figure below is from the verifier's runs. Evidence: hub `~/f119-verify-ee1731/{branch,head}/` (per-point JSON + screenshots + run logs), `~/f119-verify-ee1731/{striker,striker-915}/striker-phase1.json`.

Cross-check of the producer's framing claims, by the verifier's own measurement: `game3.js` sha256 is identical in head demo166 and branch demo167 (`b1872827…` both, hashed this pass) — the delta is presentation-only, as the MR states.

## Verdict — the grid

**All 8 grid points PASS all 5 legs on the branch.** On head, 7 of 8 points FAIL (only 1920×1080 passes) — the bar discriminates, and the branch clears exactly what head fails.

| Point | Pointer | L1 zero intersections | L2 no desktop extras on touch | L3 text readable | L4 drive + menu exit | L5 board fits |
|---|---|---|---|---|---|---|
| 390×844 portrait phone | coarse | PASS — max pair overlap 0 px² (27 pairs) | PASS — #help none, pad key labels none, bottomright h 30px | PASS — status overX 0; objective x 6→384 within 390 | PASS — touch drive 10.2 units; menu in viewport, overX 0, exit on screen, closed by tap (afterClose none) | PASS — board overX 0 (365/365), in viewport |
| 844×390 landscape phone | coarse | PASS — max pair overlap 0 px² | PASS — #help none, pad key none, bottomright h 30px | PASS — status overX 0; objective x 6→838 within 844 | PASS — touch drive 11.7 units; menu exit on screen, closed by tap | PASS — board overX 0 (791/791), in viewport |
| 915×412 landscape phone lg | coarse | PASS — max pair overlap 0 px² | PASS — #help none, pad key none, bottomright h 30px | PASS — status overX 0; objective x 6→909 within 915 | PASS — touch drive 10.8 units; menu exit on screen, closed by tap | PASS — board overX 0 (858/858), in viewport |
| 768×1024 tablet portrait | coarse | PASS — max pair overlap 0 px² | PASS — #help none, pad key none, bottomright h 30px | PASS — status overX 0; objective x 6→762 within 768 | PASS — touch drive 8.3 units; menu exit on screen, closed by tap | PASS — board overX 0 (720/720), in viewport |
| 1024×768 tablet landscape | coarse | PASS — max pair overlap 0 px² | PASS — #help none, pad key none, bottomright h 30px | PASS — status overX 0; objective x 6→1018 within 1024 | PASS — touch drive 7.5 units; menu exit on screen, closed by tap | PASS — board overX 0 (961/961), in viewport |
| 1024×640 small window | fine | PASS — max pair overlap 0 px² | PASS — desktop presentation (leg's desktop equivalent) | PASS — status overX 0; objective x 405→619 within 1024 | PASS — key drive 5.9 units; menu in viewport, overX 0, exit on screen, closed by click | PASS — board overX 0 (720/720), in viewport |
| 1280×720 laptop | fine | PASS — max pair overlap 0 px² | PASS — desktop presentation (desktop equivalent) | PASS — status overX 0; objective x 533→747 within 1280 | PASS — key drive 6.4 units; menu exit on screen, closed by click | PASS — board overX 0 (905/905), in viewport |
| 1920×1080 desktop | fine | PASS — max pair overlap 0 px² | PASS — desktop presentation (desktop equivalent) | PASS — status overX 0; objective x 853→1067 within 1920 | PASS — key drive 4.2 units; menu exit on screen, closed by click | PASS — board overX 0 (1365/1365), in viewport |

Notes on the legs as measured:
- **L1** is measured over the driver's 27 named HUD pairs (title/hearts/HP/EE/objective clusters against each other and against #touchbtns, #stick, #guide, #instrument, #bottomright, #topright). On the branch the largest single pair intersection at every point is **0 px²** — not merely under a threshold.
- **L4**'s drive distances are fox displacement in world units under the point's own presented input alone (touch stick on coarse points, W key on fine points), all ≥ the 1.0 bar by 4× or more. The menu-exit measurement includes a hit test (`elementFromPoint` at the exit row's centre returns the exit row) — the exit is not merely on screen, it is the element a tap/click lands on.
- **L5**'s board figures are scrollWidth/clientWidth: equal at every point, so no internal horizontal overflow; the board's rect is inside the viewport at every point.

## Control — the same driver against head (demo166 @ 341ed59), verifier's run

| Point | Head verdict | Worst measured intersections (verifier's run) |
|---|---|---|
| 390×844 | FAIL L2 | pad key sublabels render on touch (the leg the fix adds) |
| 844×390 | FAIL L1+L2+L3+L4+L5 | #topright∩#touchbtns **38,880 px²**; #guide∩#touchbtns 18,368 px²; #topcenter∩#topright 2,352 px² |
| 915×412 | FAIL L1+L2+L3+L4+L5 | #topright∩#touchbtns 36,900 px²; #guide∩#touchbtns 12,464 px² |
| 768×1024 | FAIL L1+L2+L5 | #topcenter∩#topright 4,176 px²; #topleft∩#topcenter 1,488 px²; title∩hearts 176 px²; board overX 25 |
| 1024×768 | FAIL L1+L2+L3+L4 | #topright∩#touchbtns 3,600 px²; #touchbtns∩#guide 2,750 px² |
| 1024×640 | FAIL L4+L5 | menu exit row below the panel fold (the defect the base-rule sticky exit fixes) |
| 1280×720 | FAIL L4+L5 | menu exit row below the panel fold |
| 1920×1080 | PASS | — |

## Spot-check 1 — #striker over the short-height grid dock: transient-only CONFIRMED

The producer's named remainder (DEV-LOOP-LOG, EE 1725–1731 MR): `#striker` (the guardian-encounter strike hint, bottom-right) can overlay the short-height grid dock during an encounter — declared transient, outside the fixture's standing-presentation legs. Checked three ways:

- **At rest, live (verifier's probe, branch demo167):** at 844×390 AND 915×412, with extras ON and the game standing in Arrival, `#striker` measures **display:none, opacity 0, no `.on` class, `state.guardianEncounter` false** — there is no standing overlay at either landscape point. Its computed style is `position:fixed; right:16px; bottom:58px; z-index:7; pointer-events:none` (live-measured).
- **The overlay itself, computed from live-measured CSS against the live-measured dock:** on touch the hint's cap is lettered "STRIKE" (29px bold, padding 9px/13px, border 2px, min-width 62px; the word line under it is display:none for the STRIKE label) — a box of ≈145×52 px anchored right:16/bottom:58. At 844×390 that box is x ≈683–828, y ≈280–332, which falls inside the branch's measured #touchbtns dock rect (x 596–836, y 240–382): an intersection of ≈7,500 px² while it stands, growing ~17% at the peak of its bulge animation. So the declared overlap is real in geometry — and the element is **pointer-events:none**, so even while it stands it cannot intercept a tap meant for the dock.
- **Its lifecycle, read in the shipped source (game3.js, demo167):** the hint is shown only by `setGuardianEncounter(true)`, whose sole call site is `checkMonsterContact` on physical contact with the guardian (within ~1.2 blocks); it is cleared by `updateGuardianEncounter` when the guardian dies, the fox dies, or the fox moves beyond the 16-block leash — removal is `display:none` restored 480 ms after the encounter flag clears, over a 0.45 s fade. No other code path adds the `.on` class (grep over game3.js this pass: the only writers are `setGuardianEncounter`/`syncStrikeHint`).
- **Limitation, named:** a live mid-encounter frame was not captured. Reaching the guardian requires the full Arrival→Hall route through the presented touch input; the verifier's touch-look calibration drags produced no yaw change in this harness (yaw 2.35619… identical before/after), the same in-harness wall the EE 1700 evaluator seats reported for the guardian fixtures (F-61/F-62 UNREACHABLE). The transient-only conclusion therefore rests on the live at-rest measurements at both landscape points, the live-measured geometry, and the source lifecycle — not on a played encounter frame.

**Conclusion:** the producer's characterization holds in every checkable particular — the hint cannot appear outside a guardian encounter, cannot outlast it by more than its ~0.5 s fade, and cannot block the dock's input while shown.

## Spot-check 2 — 1920×1080 desktop untouched: CONFIRMED

From the verifier's own head and branch reports at 1920×1080: all **23** HUD element rects the driver measures (#topleft, #portrait, #hearts, #hpnum, #realmname, #topcenter, #titlerow, #realm-big, #ee-line, #objective, #topright, #questline, #scoreline, #invline, #help, #touchui, #touchbtns, #stick, #guide, #instrument, #bottomright, #menu, #board — display/x/y/w/h/right/bottom each) are **identical** between head demo166 and branch demo167, 23 of 23, zero differing fields. The desktop presentation is byte-for-byte in geometry, as claimed.

## Standing of the fixture

This verification discharges the non-producer verification owed on the EE 1725–1731 MR. **F-GAME-119 does NOT close on this verdict** — it closes on Will's played landscape verdict on an installed build carrying the fix. The consumer ship is the next step; Will's install and phone session in landscape remain the closing evidence.
