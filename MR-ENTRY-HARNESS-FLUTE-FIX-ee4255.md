# MR ENTRY — HARNESS FLUTE FIX — EE 4255, 2026-12-12

Producer branch: `ee4255-harness-flute-fix`, base `origin/exo` 0870f112f919c68e9430546202acecb872367e9d (pinfix2 FF).
Scope: ONE file — `builds/demo369/cdp_test3.mjs` (the Jenkins harness of record; the other tracked `cdp_test3.mjs` copies under `design/` and `engine/` are older, non-identical versions, not mirrors, and are NOT touched). No `game3.js` edits. No other file edits.

## Diagnosis cite

EE 4230 DIAG-FLUTE-PROBE (`~/workspace/nova-fox-restructure/diag-flute-probe-ee4230/DIAGNOSIS.md` §1): the shift-drag flute check failed in Jenkins b413, b414, and b415, every time `before == after` with `fluteY=0` (b415: `before=22 after=22 fluteY=0` — third consecutive). Cause, evidenced live at EE 4230: the renderer canvas was still at its 300×150 WebGL default (no resize event had landed), the harness probe scanned a fixed column x=400 — outside a 300-wide canvas — found no canvas, fell back to fluteY=0, and dispatched the drag at y=0/−18/−36/−54 onto DIV#stage. The game's flute gate (`press target === renderer canvas`) never opened; `state.flute` never existed; `notesPlayed` never moved. Game code and the check's state read are both correct — the EE 4230 positive control (identical shift-drag pressed on the canvas at (150,135): flute arms at press, travel −108, notes 0→4) proves it. This is a harness precondition defect, not a game defect and not a Row 75 defect.

## The exact fix

In the flute section of `builds/demo369/cdp_test3.mjs` (~line 1639 pre-edit):

- (a) Anchor the drag to the renderer canvas's actual `getBoundingClientRect()`: scan the rect (fx in [0.5, 0.36, 0.64, 0.25, 0.75], fy in [0.85, 0.7, 0.55, 0.9, 0.4, 0.3], preferring lower rows so the upward drag has room) for a point where `document.elementFromPoint(x, y) === canvas` — exactly the pattern the touch leg's `worldPoint` already uses (`#stage canvas`, rect-relative fractions, `el === cv`). The drag presses at that point and moves upward in 18 px steps relative to it, clamped to y ≥ 4 (no negative viewport coordinates), steps capped at 8.
- (b) If no canvas point exists (canvas missing, zero-size, or covered at every scanned point), the check is recorded as NOT RUN via the harness's existing `notRun` machinery with the reason "canvas probe found no canvas point — precondition not established", after releasing the Shift key — instead of dispatching a drag at y≤0 and booking a game failure.
- (c) NOT taken, deliberately: the diagnosis's optional pre-probe canvas-sizing step (dispatch a window resize / wait for rect > 300×150) is omitted. Reason: the EE 4230 positive control proves (a) alone passes on the unsized 300×150 canvas (press at (150,135) on that exact geometry sounded notes 0→4), and a synthetic resize would change renderer geometry for every later leg of the suite — risk without need. (a)+(b) is the complete fix the diagnosis supports.

## What was NOT changed

- No `game3.js` edits; no game behavior changes at all.
- All other harness checks, helpers, and behavior preserved; the check keeps its exact name ("a shift-drag plays the flute (notes sound)") in both the `check(...)` and `notRun(...)` forms, so truncation accounting and executed-check registration are unchanged.
- No stamp, no deploy, no Gumroad, no wiki, no Jenkins fire in this producer item.

## Noted, NOT fixed in this branch

Jenkins b415 also produced a NEW failure not seen in b413/b414: `menu: confirming starts over — the old record and name are gone`. It is undiagnosed. Per the serial brief it is a separate item and is deliberately NOT addressed here; it needs its own diagnosis before a Row 75 ship can be green.

## Verification

- `node --check builds/demo369/cdp_test3.mjs` — clean.
- Standalone probe-logic check (mocked geometries, same scan code): unsized 300×150 canvas → point (150,128), 6 steps, drag ends at y=20 (no negative y); sized 1280×800 canvas → point (640,680), steps capped at 8; covered canvas → null (NOT RUN path); no canvas → null (NOT RUN path). ALL PASS.
- Unit suite (`node test3.mjs` from the `builds/demo369` layout, all 10 baselines present as siblings): see the producer RESULT for the verbatim count. Note: `cdp_test3.mjs` is the E2E harness and is not itself counted by the unit suite; the unit run guards against collateral damage to the tree.
- No Jenkins fire: not authorized for this item (the EE 4230 single refire was consumed by b415; a new refire needs a new authorization).
