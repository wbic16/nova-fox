# DIAGNOSIS: ROW-2-SM, row 2 (customizable player forms), the missing smell→color leg (EE 4053 port onto demo369)

- **Source:** port of the EE 3272 producer diagnosis/build (`origin/ee3272-row2-sm`, build `2f7c2b6`) onto the live tree. The class reasoning below is carried from EE 3272 unchanged; the sites are re-verified at demo369.
- **Tree:** `builds/demo369` (live, `NF_SHIP_EE:3853`). Base: origin/exo `6e587ea76c63d52a015f4b9304632c3255150e6f`.

## Was the row already complete?
No. In pristine demo369, `grep formScent game3.js` returns nothing and no scent class, tint or accent touches `formState`, the form sprite or the worn-form portrait. The census's Sm ✗ holds in demo369. (Verified this run, before edits.)

## The five shipped legs (re-verified at their demo369 sites, unchanged by this port)
Line numbers are post-port, measured directly in the ported tree:

| Leg | Site in demo369 (ported tree) |
|---|---|
| Si | `ensureFormSprite` (game3.js:17726) / `drawFormSpriteFrame` (17738): the form drawn at the fox's position; the worn form IS the HUD portrait (`_drawFoxPortrait`, 16410) |
| So | `m5Seam(2, "ui", "morph")` on both apply answers (18011 — board Apply handler; 22514 — `formApply` handle) — exactly 2 calls |
| To | `m4bTouch(2, {})` on the button apply (18012), on the clear (18025), and on the handle apply (22512) — exactly 3 calls |
| Ta | `formCanvases` (17685): the player's authored silhouette is the sprite |
| Ti | `formStep`: `frameIndexAt(fc.parsed, formAnimT)` (17755) walks the frames |

PIN-R2SM-5 (GUARD) pins all five and passes in-tree and on pristine demo368.

## The new leg: Sm

### The class and the property that picks it
- **Class:** **S-GLIMMER** (#b8a0ff, "crystal, rift, small bright magic").
- **Property:** the form's nature. A form is a seeming woven from phext: the fox's appearance and nothing else ("no collision, no physics, no verb reads it"). Every form is that same kind of thing, so every form wears the same class. It is the class the vocabulary already gives the rift, frame and bore (`SCENT_SURFACE_CLASS`).
- **DERIVED.** GROK-1B has no forms row.
- **Rejected: mapping by the form's paint** — GROK-1B forbids it ("class sets hue; the eye table is not an input"); it would lie about what the thing is. S-DANGER is a state overlay only, never a resting class (PIN-R2SM-1 checks it).

### Mechanism (game3.js, `ROW2SM-BEGIN` … `ROW2SM-END`, lines 1023–1059, after `// CANDLEGS1-END`)
- `FORM_SCENT_CLASS = "S-GLIMMER"` (1037); `FORM_SCENT_FLARE_MS = 1200`, rest alpha 0.15, peak = `SCENT_UI_ALPHA_MAX` (0.35) (1038).
- `formScentAlpha(now)` (1041): resting 0.15 with no apply this session (e.g. a form restored from storage); after an apply it flares at 0.35 and eases (quadratic) to 0.15 over 1200 ms and holds.
- `formScentFire()` (1046) / `formScentClear()` (1047); `formScentUnderline(g, …)` (1050): the class hex as an underline at ≤ 0.35 alpha, drawn `destination-over` behind the figure.

### Sites (demo369 ported tree, game3.js)
| Site | Line |
|---|---|
| ROW2SM block | 1023–1059 |
| Apply, player's path: `#btn-form-apply` handler, after `if (!r.ok) … return;`, beside `m5Seam(2…)` / `m4bTouch(2…)`, before `refreshFormSurfaces()` | `formScentFire()` at 18013 |
| Apply, test handle: `formApply`, inside `if (r.ok)` | `formScentFire()` at 22515 |
| Clear: `#btn-form-clear` handler | `formScentClear()` at 18026 |
| Clear: `formClear` handle | `formScentClear()` at 22524 |
| Seen, HUD portrait: `_drawFoxPortrait` worn-form branch — underline (4, 68, 64×4) on the plate, under the figure | 16421 |
| Seen, in world: `drawFormSpriteFrame` — underline across the figure's width at the stage floor, behind it | 17742–17743 |
| Settle: `formStep` redraw condition adds "or the scent alpha moved by > 0.004" | 17763 |
| Read-only handle: `formScent()` — class, alpha, drawn alpha, fire count, flaring state | 22533 |

### Player path
1. Open the board (B). 2. Open "Your form, tellings & saving". 3. Press **Apply**. 4. On the apply's answer (`r.ok`), at the same moment as the morph sound and the touch, the portrait (top-left) gains a violet S-GLIMMER underline at 0.35. 5. It settles to 0.15 over 1.2 s and stays while the form is worn. 6. Taking the form off restores the fox face and removes it.

## Not touched (named)
- **The editor's `drawFormPreview`** — its canvas is not in page3.html; drawing there would be an unread call (carried from EE 3272).
- **world.js** — no vocabulary added; the class lives beside the row's code (the `CANDLEGS1_RECALL_CLASS` precedent). PIN-R2SM-4 proves world.js / forms.js / page3.html carry no scent-form reference.

## Played check: NOT RUN (named, carried from EE 3272)
The producer instruction for this port bars browser automation. The `formApply` + `formScent()` handles give the consumer's Jenkins e2e a direct read (expectations in the MR entry).

## Evidence this run
- Baseline (pristine demo369, this branch pre-edit): **4151 passed, 0 failed**.
- Ported tree, two full runs: **4159 passed, 0 failed** ×2 (+8: PIN-R2SM-P, 1–6, B).
- `node --check` clean: game3.js, test3.mjs, row2sm-pins.mjs.
- `python3 build3.py --lite` regenerated index.html / _built_module3.mjs (+46/−1) and lite.html (LOADER line only); `NF_SHIP_EE:3853` appears exactly once in each of game3.js, index.html, _built_module3.mjs, lite.html — unstamped, unchanged.
