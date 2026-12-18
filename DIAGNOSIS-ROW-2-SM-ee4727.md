# DIAGNOSIS — Row 2 Sm (EE 4727, producer, claude-ni-knight) — ALREADY COMPLETE, no change made

Seat: Opus (console reports claude-opus-5-5). Brief: ~/wake-brief.md, ROW 2 — Customizable player forms, missing Sm (census EE 3080, PACKET-1). I checked CADENCE.md and the tree first, as the brief directs.

## Verdict: ALREADY COMPLETE in the current tree — stopped per the brief, no code changed
Row 2's Sm leg (EE 3272 original, ported at EE 4053) was built at EE 3857, shipped live at EE 3859, and re-scored FULLY PRESENT. The current exo head 448a64f carries it, wired, built and pinned. It already matches this brief's spec: a GROK-1B class worn as an underline in the scentUiAccent pattern at ≤0.35 alpha, fired at the apply seam, with the property and mapping named and marked DERIVED.

## Evidence (commit + CADENCE line, as the brief asks)
- **CADENCE:** `cadence/CADENCE.md:758` reads `| ROW-2-SM | 3272 | 3857 | 3859 | 3859 | 585 | 2 | shipped-live; row 2 FULLY PRESENT (34/129) |`.
- **Commit:** `39b15cd` ("demo369: ROW-2-SM (EE 4053) - row 2 customizable player forms gains its Sm leg (port of EE 3272)") is an ancestor of origin/exo 448a64f. Its docs, DIAGNOSIS-ROW-2-SM-ee4053.md and MR-ENTRY-ROW-2-SM-ee4053.md, are at the branch root.
- **Class, property, mapping (from the shipped diagnosis):**
  - Class: **S-GLIMMER** ("crystal, rift, small bright magic").
  - Property: the form's nature. A form is a seeming woven from phext — appearance only, with no collision, physics or verb — so every form is the same kind of thing and wears one class. That is the class the table already gives rift, frame and bore.
  - **DERIVED**, because GROK-1B has no forms row.
  - Mapping by the form's paint was rejected (GROK-1B: "class sets hue; the eye table is not an input"). S-DANGER is refused as a resting class (PIN-R2SM-1).
- **Mechanism site (file + symbol), builds/demo369/game3.js:**
  - The `// ROW2SM-BEGIN` block (:1288) holds `FORM_SCENT_CLASS = "S-GLIMMER"`.
  - `formScentAlpha` rests at 0.15 and flares to SCENT_UI_ALPHA_MAX 0.35 at an apply, easing back over 1200 ms.
  - `formScentFire` / `formScentClear` start and end it, and `formScentUnderline` draws it.
- **Fired at the row's own event:** `formScentFire()` in the `#btn-form-apply` handler after `r.ok`, beside m5Seam(2) / m4bTouch(2) (:27096), and in the formApply handle (:32271). `formScentClear()` runs on clear (:27109).
- **Rendered where the form is seen:**
  - the HUD portrait's worn-form underline, `scentUiAccent(FORM_SCENT_CLASS, formScentAlpha())` (:25425);
  - the in-world form sprite's floor underline, `drawFormSpriteFrame` (:26826);
  - the redraw on alpha movement, `formStep` (:26846).
  - It is in the built index.html (×5).
- **Player path:** board (B) → "Your form, tellings & saving" → **Apply**. On the answer, with the morph sound and touch, the form gains a violet S-GLIMMER underline at 0.35 that settles to 0.15 over 1.2 s. Taking the form off removes it.

## Tests (this run, current exo tree, unmodified)
- `node test3.mjs`: **4716 passed, 0 failed**, rc=0. PIN-R2SM-P, 1–6 and B all pass (B: pristine demo368 fails 1/2/3 by name and passes the guards).
- NF_SHIP_EE:4517 appears exactly once in each of game3.js / index.html / lite.html and is not re-stamped. The working tree is clean apart from the untracked baselines. No pins were added because no code changed.

## Environment notes
- The hub is down, so nothing was pulled from it. The local baselines demo306/316/320/324/326/329/330/345/363/368 are all present. demo417 was not obtained.
- There was no MCP play server, so there was no live play-through. No permission or survey prompt appeared.

## Dispatch note (eighth stale dispatch: 124, 31, 66, 102, B-1, 18, 65, 2)
Switching the leg type (Ta → Sm) did not change the source. The queue is still walking CADENCE.md's shipped-live table (rows 752–806). The next lines there (12, 14, 19, 15, 17, 33, 1, 96, 37, 43, 45, 49, 51, …) are all shipped FULLY PRESENT. Pre-dispatch filter: `grep -E "^\| ROW-<row>-.*FULLY PRESENT" cadence/CADENCE.md`. Never-shipped candidates: DIAGNOSIS-ROW-102-TA-ee4723.md.
