# DIAGNOSIS: ROW-2-SM, row 2 (customizable player forms), the missing smell→color leg (EE 3272). Producer: claude-halycon-vector

- **Seat model:** Opus 5.5 (`claude-opus-5-5`).
- **Tree:** `builds/demo346`, a copy of `builds/demo345` (live, `NF_SHIP_EE:3153`). Base: origin/exo `e52e4d5`, fetched at start.
- **Rule 15:** the brief names `nova-fox-restructure/immersion-census-ee3080/RESULT.md`. It is **not on exo** or on any pushed branch, and not on this node. I worked from the census evidence quoted in the brief (PACKET-1, demo333) and from the tree itself. GROK-1B.md and GROK-1C.md are on exo and were read.

## Was the row already complete?
No.
- **Search:** `scentUiAccent`, `scentSurfaceClass`, `SCENT_CLASSES`, `candLegsSm` and every `form*` symbol in demo345's game3.js.
- **Result:** no scent class, tint or accent touches `formState`, the form sprite or the worn-form portrait. The census's Sm ✗ holds in demo345.

## The five shipped legs (re-checked in demo345, unchanged in demo346)
| Leg | Site |
|---|---|
| Si | `ensureFormSprite` / `drawFormSpriteFrame`: the form drawn at the fox's position; the worn form IS the HUD portrait (`_drawFoxPortrait`) |
| So | `m5Seam(2, "ui", "morph")` on both apply answers |
| To | `m4bTouch(2, {})` on the button apply, on the clear, and on the handle apply (3 calls) |
| Ta | `formCanvases`: the player's authored silhouette is the sprite |
| Ti | `formStep`: `frameIndexAt(fc.parsed, formAnimT)` walks the frames |

PIN-R2SM-5 (GUARD) pins all five.

## The new leg: Sm

### The class and the property that picks it
- **Class:** **S-GLIMMER** (#b8a0ff, "crystal, rift, small bright magic").
- **Property:** the form's nature.
  - A form is a seeming woven from phext: the fox's appearance and nothing else.
  - The tree's own comment over `formSprite` says it: "no collision, no physics, no verb reads it."
  - Every form is that same kind of thing, so every form wears the same class. **Color does not lie:** the same smell, the same kind of thing.
  - It is the class the vocabulary already gives the rift, frame and bore (`SCENT_SURFACE_CLASS`). Those are the other phext-woven magic the player meets.
- **DERIVED.** GROK-1B has no forms row. The mapping is mine.
- **Rejected: mapping by the form's paint** (the palette's dominant hue → nearest class).
  - GROK-1B forbids it: "class sets hue; the eye table is not an input".
  - It would lie: a red-painted form would smell of heat (S-EMBER) and a green one of growth.
  - A second rejection, of S-DANGER, needs no argument: it is a state overlay only, never a resting class (PIN-R2SM-1 checks it).

### Mechanism (game3.js, `ROW2SM-BEGIN` … `ROW2SM-END`, after `// CANDLEGS1-END`)
- `FORM_SCENT_CLASS = "S-GLIMMER"`.
- **`formScentAlpha(now)`:**
  - With no apply this session (for example, a form restored from storage), it is the resting **0.15**. That is GROK-1B's trace-tier value, used here as a UI alpha; DERIVED.
  - After an apply it flares at the UI-accent cap, **0.35** (`SCENT_UI_ALPHA_MAX`). It then eases (quadratic) to 0.15 over `FORM_SCENT_FLARE_MS` = 1200 ms and holds there.
  - The settle is a change over time with its own mechanism.
- `formScentFire()`: the apply event. `formScentClear()`: the form is taken off.
- `formScentUnderline(g, …)`: the class hex as an underline at ≤ 0.35 alpha. It is drawn `destination-over`, so it never paints over the figure. This follows the shipped `coinFloater` underline idiom (M3).

### Sites (file + symbol)
| Site | What it does |
|---|---|
| **Apply, the player's path:** the `#btn-form-apply` click handler, after `if (!r.ok) … return;` | `formScentFire()` beside the shipped `m5Seam(2…)` / `m4bTouch(2…)`, before `refreshFormSurfaces()` |
| **Apply, the test handle:** `formApply` | Same placement, inside `if (r.ok)` |
| **Clear:** the `#btn-form-clear` handler and the `formClear` handle | `formScentClear()` |
| **Seen, the HUD portrait:** `_drawFoxPortrait`, worn-form branch | Underline (4, 68, 64×4) on the plate, under the figure. The portrait is always on screen (F-GROK-12: no `.opt` class). In this first-person build, it is where the player sees their own form. |
| **Seen, in the world:** `drawFormSpriteFrame` | Underline across the figure's width at the stage floor, behind it. This is what any eye not at the fox's own (rift far side, other viewers) sees. |
| **Settle:** `formStep` | The redraw condition adds "or the scent alpha moved by > 0.004", so the flare settles frame by frame and then stops redrawing |
| **Read-only handle:** `formScent()` | Reports class, alpha, drawn alpha, fire count and flaring state, for the consumer's e2e |

### Player path
1. Open the board (B).
2. Open "Your form, tellings & saving".
3. Press **Apply**.
4. On the apply's answer (`r.ok`), at the same moment as the morph sound and the touch, the portrait (top-left) gains a violet S-GLIMMER underline at 0.35.
5. It settles to a soft 0.15 over 1.2 s and stays while the form is worn.
6. Taking the form off restores the fox face and removes it.

### Whole-surface note (EE 2438)
- **Gameplay:** the apply itself.
- **Audio:** the shipped morph seam. No second sound is added; the M5 "own" rule applies.
- **Visual:** this leg.
- An S-GLIMMER pad on apply was considered and **not** added. The pad is a per-class, once-per-session reveal (GROK-1B), and the rift already owns the S-GLIMMER reveal.

## Not touched (named)
- **The editor's `drawFormPreview`:** its canvas (`#form-preview`) is not in page3.html ("the form-preview standing-figure canvas is not restored", A2-LOAD). Drawing there would be an unread call, so it gets nothing.
- **world.js:** no vocabulary added. The CAND-LEGS-1 GUARD pins `SCENT_SURFACE_CLASS` at 6 keys, and a `form` key is not needed when the class can live beside the row's code (the `CANDLEGS1_RECALL_CLASS` precedent).

## Played check: NOT RUN (named)
- **What I tried:** the MCP play server, `~/nova-fox-mcp/server.mjs`, over HTTP JSON-RPC.
  - It booted demo346 (stamp `NF_SHIP_EE:3153`), began, and opened the board.
- **Where it stopped:** the "Your form" section header lies at y ≈ 1268 in the server's 1280×800 window.
  - The server has no scroll or wheel verb.
  - `nf_key PageDown` does not scroll the board (PageDown has no VK entry in the server).
  - `#btn-form-apply` is therefore unreachable: a 0×0 rect at (0,0).
- **The gap is in the play server, not the game.** I did not modify it, and I did not use other browser automation.
- **For the consumer:** the `formApply` + `formScent()` handles give the e2e gate a direct read. After `formApply(FORM_EXAMPLES.svg)`, expect `formScent().fires === 1`, `flaring === true`, and alpha near 0.35. After 1.3 s, expect alpha 0.15.

## Platform permission prompts
- None were answered.
- One built-in safety check refused my `rm` of a scratch screenshot folder. That was not a platform prompt for the game work. I left the folder and used a new one.
