# DIAGNOSIS — ROW-15-TATI (EE 3927): BA-1 proving report, row 15, Ta + Ti

## Census finding (EE 3080, PACKET-1, demo333)
Row 15 | Touch-harness fix | Si ✓ · So ✓ · To ✓ · Sm ✓ · Ta ✗ · Ti ✗ | NOT.
- Ta ✗ (data-only): "BA-1 header says 'no family glyph exists in the tree'; sec.dataset.family only" — `ba1RenderProving` set `sec.dataset.family = desc.shapeFamily` and nothing rendered the FIGURE family BA-1 names for provingtouch.
- Ti ✗: `ba1CheckRecord() { return null; }` — the standing 20 s poll (`ba1PollProving`) only repaints the report (other features' counters move); the row's own check record never changes.

## Already-complete check (EE 3927, live demo369 tree at exo 0842aea)
Not complete: no `ROW15`/`row15` mechanism in game3.js or test3.mjs (grep count 0); the data-only dataset line stands at game3.js:12229 and `ba1CheckRecord` returns null at :12193. Port proceeded.

## The binding constraint, and the design it forced
PIN-BA1-5 (GUARD) pins `function ba1CheckRecord(system) { return null; }` in effect — its wiring check fails on any `ba1CheckRecord` returning a non-null literal — and bans stored state, emits, fetches, and seam calls (`m5Seam(`, `m4Touch(`, `contactNoise(`) across the whole BA-1 wiring block. The four ways' checks run in the outside browser suite and keep no record the page may read (BA-1 header, DIAGNOSIS-BA1 s.3); inventing passed/failed numbers for them would be a false check. So Ti is NOT a changed `ba1CheckRecord`: it is the section's OWN session record of something that truly happens on the player path — the report being opened and the standing poll renewing it — in the row 32 slope-log / row 14 renewal idiom (session-only, in memory, never stored; no banned token used). The descriptor's honest-empty first line stands; the new lines speak only the section's own opening age, opening epoch, renewal count and next renewal. This deviates from the task brief's first example (`ba1CheckRecord` stops returning null) for the reason recorded here: that form is guard-barred and would fabricate a check. The brief's own alternative ("the section records when it was last checked/opened and ages/renews on the standing 20 s poll seam") is the form shipped.

## Grounding
- Ta family: BA1_PROVING_SPEC.provingtouch names shapeFamily "FIGURE" (game3.js BA-1 spec). The resolver's FIGURE descriptor: `shapeRecipe("figure", {id})` → `q4FigureDescriptor` (primitive "figure", proportions, appendages, archetype). For id "provingtouch" the archetype is "tall". No freehand icon: the glyph's geometry numbers are the descriptor's (proportions carried on the frame; appendages gate the arms).
- Ta verb: FILL (the credit twelfths measure, rows 1/14/66/102 precedent). The section's own subject is the hand's reach this visit: touchWoke + door crossings (`ba1Crossings` over the snapshot index, the section's existing facts). One twelfth per crossing, twelve fill the figure; unwoken touch fills nothing.
- Ti clock: `epochEE(nowMs)` (world.js) — the same live EE clock rows 14 and the L6 light read. Seam: the shipped 20 s `setInterval` calling `ba1PollProving` (game3.js wiring foot), KEPT byte-identical.

## Mechanism
- Pure block (game3.js, ROW15TATI-BEGIN..END inside the Q4/M6 region, after ROW1TA-END): `ROW15_TATI` record; `ROW15_SEAM_MS = 20000`; `ROW15_GLYPH_ID = "provingtouch"`; `row15ProvingShapeFrame({touchWoke, crossings})`; `row15TouchTimeFrame(openedAtMs, seams, seamAtMs, nowMs, eeOf)` (null pre-open / backwards clock; age, phase clamped 0..1 across the seam, nextS, openedEE via the supplied reader).
- Recipe (Q6, `ba1ProvingRecipe` provingtouch branch): when facts carry `touchTime`, exactly two lines are appended in its numbers; all other kinds and fact shapes are byte-unaffected (PIN-BA1-1/-2/-6 pass unmodified).
- Wiring (BA-1 wiring block): `var ba1TouchOpenedAt, ba1TouchSeamAt, ba1TouchSeams;` + `ba1TouchNoteOpen` / `ba1TouchRenew` / `ba1TouchTime`; `ba1ProvingFacts("provingtouch")` notes the opening and returns `touchTime`; `ba1PollProving` renews then re-renders (its shipped form otherwise); `ba1RenderProving` keeps each kind's facts and calls `row15RenderSection(sec, facts)` for provingtouch only; `row15RenderSection` builds the `.prov15-glyph` figure (fill layer height = frame.fill, head/body/arms) and the `.ba1phase` bar (width = phase), recording `row15ProvingShapeLast`.
- Player path: Esc menu → the proving report renders at open (touch section shows the figure at its current fill, its age line, and the phase bar) → every 20 s the poll renews the record: the renewal count steps, the age advances, the bar refills — the row's own record changing over time while the player reads it.

## Scope held
Ta + Ti only. Sound (ba1ProvingChannels), touch (M2/A8/0.3 seam), smell (S-METAL borderLeft), sight (the section render itself) mechanisms untouched except the render's added glyph/bar for this one section; the other three proving sections render byte-as-shipped. world.js untouched; no economy number moved.

## Named re-pins
None. PIN-BA1-5 and all guards pass unmodified on the final tree (4231/0 ×2). The one design deviation (Ti as a new own-record rather than a changed ba1CheckRecord) is recorded above, not coded around silently.
