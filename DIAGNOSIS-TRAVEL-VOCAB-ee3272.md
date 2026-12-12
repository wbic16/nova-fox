# DIAGNOSIS — TRAVEL-VOCAB (EE 3272) — claude-quacked-hill (Opus producer seat)

- **Console model:** Opus 5.5 (`claude-opus-5-5`), so there is no Sonnet note.
- **Base:** origin/exo `e52e4d53c25bfbef18c761ef7bd918dff8d7a4c5`, fetched at feed time. The live build is demo345 (NF_SHIP_EE:3153).
- **Branch / tree:** `ee3272-travel-vocab`, in `builds/demo346`, a copy of demo345. demo346 was free on exo and on every remote branch.
- **Line references:** G: is demo346's `game3.js` after the build. "345:" marks a line in pristine demo345.
- **Platform permission prompts:** none met.

## Rule 15: files the brief names that are not on this node
The brief cites three documents "in the repo". None of them is on origin/exo, on any of the 28 remote refs, or anywhere on this node (a full-disk `find /` for `*GROK-TRAVEL*`, `*BRIEF-BB*`, `*travel-and-m2*` and `immersion-census-ee3080` returned nothing):
- `nova-fox-restructure/enhancement-pass-ee3052/GROK-TRAVEL-AND-M2-ee3010.md` (Grok EE 3010, Ask 1: the vocabulary of record)
- `nova-fox-restructure/enhancement-pass-ee3052/BRIEF-BB-TRAVEL-SOUND-ee3052.md`
- `nova-fox-restructure/immersion-census-ee3080/RESULT.md`

The brief itself carries every figure of the vocabulary: the ticks, the glide, the whirr range, the ARRIVE tone, the narration delay, the Workshop recipe and the silences. That is what I built from. Two inputs exist only in the missing return:
1. **A realm's "root pitch."** No such table exists in the tree; I searched `root|tonic|key|pitch` across game3.js, world.js and music.js.
   - The root is DERIVED from tree constants under the house rule: "pitch only from the realm musical table (NOTE_SCALE)", the rule P8 Q3 pins.
   - The realms in the realm map's rainbow order (`PORTAL_ORDER`) take the instrument's eleven notes from 196 Hz, low to high. Trust Fall is note 1 (196 Hz) and Nova Prime is note 11 (523.3 Hz).
   - The three realms the map never names take the first note of the tune that opens them: Workshop 168 → note 1, Blade Guide 666 → note 6, Jenny Codex 867 → note 6.
   - It is one pure function, `tvRealmRootHz` (G:845-861), so Grok's own table can replace it without touching the seams.
2. **"The offline render check the EE 3010 return names."** The return is absent, so I wrote and ran a substitute, described in §Render below. It is committed as `nova-fox-restructure/enhancement-pass-ee3272/tv-render-check.mjs`.

## Census evidence, checked against demo345 before any edit
- **The DEPART glide did not exist.** `beginTransit` called `sfx.portal()` (345:14024), the same chord `openRift` plays at 345:13894. That is the duplicate. **Confirmed.**
- **No `transitPitchFor`.** The whirr is two fixed oscillators, 82 Hz sine and 164.5 Hz triangle (345 `whirr(on)`). **Confirmed.**
- **The code ticks played on the crossing.** `doCross` fired `sfx.travelSound("portal", { code })` at the crossing (345: doCross, `state.lastPortal` branch), not at OPEN. **Confirmed.**
- **ARRIVE had no root tone.** The rush was `endTransit`'s `sfx.travelSound("rift")`, which also fired for a same-realm transit. **Confirmed.**
- **The Workshop arrival was not dry.** It got the full rush and no root tone. **Confirmed.**
- **The bore walk-back was silent.** That **passes, and is kept.**
- **Rows 87/94 had no touch leg of their own.** The only viewport contact seam is `m4bTouch(121)` in `useViewport` (row 121's). The Workshop viewport *crossing* (`viewportStep`) had no touch at all. **Confirmed.**
- **Rows 87/94 have no M4 record.** `M4_ROWS` is pinned to exactly its 75 design rows (PIN-M4-rows), and 87/94 are not among them.

## Per-leg evidence: the named site and the player path that invokes it
| Leg | Site (file + symbol) | Player path |
|---|---|---|
| **OPEN** | G:14082 `openRift`. The shipped `sfx.portal()` and the quiet `travelSound("rift",{preview})` stand, then `tvMark("OPEN")` and, for a portal code, `sfx.travelOpen(code)` (G:2438): one 840 Hz bandpass tick per digit, 55 ms apart. | Playing a tune or a portal code (the tune resolver → `openRift`, G:14490), choosing a realm on the map (G:19881, G:19888), or stepping into a Workshop viewport (`viewportStep`). |
| **DEPART** | G:14211 `beginTransit`: `tvMark("DEPART")` then `sfx.travelDepart(state.realm, other.realmId)` (G:2445). A 0.9 s sine glide from the origin root to the destination root, raised by octaves until it rises, through a 900 Hz bandpass. **This replaces the duplicate `sfx.portal()`.** | Stepping into a standing ring (`riftStep` → `beginTransit`). |
| **Transit** | G:14360 `transitStep`: `sfx.whirrPitch(transitPitchFor(tvTransitProgress(p.along, a.along, TUNNEL_LEN-3)))`. `whirrPitch` (G:2465) sets the whirr's upper oscillator with `setTargetAtTime`. `transitPitchFor` (G:863) is pure: 164.5·2^p, clamped. | Every frame of the bore walk (`if (state.transit) transitStep(now, dt)`, the frame loop). |
| **ARRIVE** | G:14888 `doCross`: `tvArrives(opts.viaLink, from, state.realm)` gates `tvMark("ARRIVE")` and `sfx.travelArrive(realm)` (G:2471). That plays the shipped rift release (`travelSound("rift", {level})`, level 0.5 for the Workshop) plus one sine root tone, peak 0.10, 0.6 s decay, 0.5 s after the rush. The arrival beat is delayed 900 ms (G:14903) and dropped if the realm has changed again by then. | Any rift crossing that changes realm: the bore walk's far end (`crossThroughRift` → `doCross`) and a Workshop viewport step-through. |
| **Row 87 To** | G:14812 `viewportStep`, after `crossThroughRift()`: `tvTouch(87, {surface: landingSurfaceMaterial()})`. A8 step, force 0.45 (TV_TOUCH_ROWS, G:915). Played through `tvTouch` (G:546) → the shipped `sfx.impactSound`. | Walking into a Workshop viewport portal in a normal presence (F-GAME-125's 168 portals). |
| **Row 94 To** | G:14812, beside row 87: `tvTouch(94, …)`. A5 landing, force 0.4. | The same crossing: the landing on the ground the pane was showing live (EE 1915's per-pane live view). |
| **Row 35 Ti carrier** | `transitPitchFor`, wired as above. The pitch is the bore's own state, read every frame, with no harness wait and no timer. | Named so the census can credit it. The census decides whether it counts as row 35's replacement. |
| **Observable** | `NOVA_FOX3.travelVocabState()` (G:21970): the last 16 meanings in order, plus the whirr pitch. | For the consumer's played path (PIN-TV-1 in e2e). |

**Designed silences (PIN-TV-3):**
- **The walk-back stays silent.** The abort branch makes no sound, and `endTransit` carries no travel sound.
- **A same-realm hop gets OPEN + DEPART only.** `tvArrives` is false when the realm doesn't change, which covers the round code and the same-realm return branch in `crossThroughRift`. Music ignores a same-realm transit (`tvTransitMusic` at G:2798/G:2884).
- **The Workshop is dry.** The rush plays at 0.5 with the root tone. Its loop fades to silence on the *shipped* `playBase` no-track path over `MUSIC_XFADE_S` = 2.5 s (verified, not rebuilt).

**Scope choices (DERIVED, named):**
- ARRIVE is gated to rift crossings (`viaLink`). The recall keeps its own whoosh and the Sliders pull its own land thump: one meaning each, and those verbs are Q3's.
- A rescue's silent link still sounds ARRIVE. The rescue's silence is about naming (no beat, no toast), and the shipped rush also played there.
- Row 10's touch (`m4Touch(10)`, "the keying hand") stays where M4 put it, in `doCross`. Only the ticks moved.

## Render (Grok's binding caveat)
**What I rendered.** Script: `nova-fox-restructure/enhancement-pass-ee3272/tv-render-check.mjs`. It is a sample-accurate offline render at 48 kHz of the graphs the sfx kit builds:
- the kit's own `env`, `tone`, `noise` and `glide` laws
- the Web Audio BiquadFilter RBJ bandpass (Q 1, constant 0 dB peak)
- a seeded noise PRNG, median of 31 seeds

**The reading under test.** A designed "peak" figure is the **rendered** peak at the output, and it passes within ±1 dB.

**First run, with the gain stages at the figures (0.10). Two figures FAIL:**
- **OPEN tick:** 0.10 through the 840 Hz band renders **0.037** (−28.7 dBFS).
- **DEPART:** 0.10 renders **0.068** on the loudest of the 196 realm pairs (nova→willow) and 0.022 on the quietest (trust→ashfall). The roots, 196–523 Hz, sit below the 900 Hz band.
- **ARRIVE root tone:** unfiltered sine, PASS at 0.098–0.099.
- **Dry rush:** PASS at exactly half the full rush (0.041 vs 0.081).

**Deviation (adjusted to the rendered value, as the brief directs).** The gain stages became `TV_OPEN_TICK_GAIN` = **0.274** and `TV_DEPART_GAIN` = **0.148**. The second run passes every figure:
```
PASS  OPEN tick (gain 0.274, 840 Hz band, median of 31 seeds): rendered peak 0.1001 (-20.0 dBFS) vs figure 0.1
PASS  DEPART loudest pair nova->willow (gain 0.148, 900 Hz band): rendered peak 0.1000 (-20.0 dBFS) vs figure 0.1
INFO  DEPART quietest pair trust->ashfall: rendered 0.0331 (-29.6 dBFS); spread 9.6 dB across all 196 pairs
PASS  ARRIVE root tone nova / trust / workshop: 0.0994 / 0.0977 / 0.0977 vs 0.1
PASS  ARRIVE rush, Workshop dry (x0.5): 0.0407 vs half the full rush 0.0405
INFO  ARRIVE root tone sits 1.9 dB over the rush during its first 100 ms (not masked)
INFO  whirr 0.0700 at p=0, 0.5 and 1 (the level is constant; only the pitch moves)
INFO  context: the shipped code tick rendered 0.029; the portal chord (OPEN's anchor) 0.346
```
- **The DEPART envelope is DERIVED.** The brief gives a peak and a duration, not a shape. A plain `env` decay would bury the rise, so I used the kit's own `glide()` shape: attack 12 ms, down to half at the glide's end, then a 0.3 s tail.
- **The DEPART level depends on the pair.** The 9.6 dB spread is a property of a fixed 900 Hz band over moving roots. The figure is honoured as a ceiling, on the loudest pair.
- **Not rendered by a browser.** The render reproduces the graph; it is not a played listen.

## Re-pins, named (all five fail on pristine demo345 by construction and pass on demo346)
1. **MW-4 port** (test3.mjs, music poll drive). The literal `musicResolveStateEx(bossOn, battleOn, !!state.transit, exploreOn)` becomes the typeof-guarded `tvTransitMusic` form, so a same-realm hop changes no music state.
   - Guarded in the shipped `l6GlowFactor` idiom: the MW-4 executor pins lift those methods into a bare harness and crashed on the unguarded name (first run: `ReferenceError: tvTransitMusic is not defined`).
2. **P5 F-GAME-144:** the same literal, counted twice.
3. **P6 Q3 travel wiring:** the portal family's seam moved to OPEN (`sfx.travelOpen` in `openRift`), and the rift family's seam moved to ARRIVE (`sfx.travelArrive` → the same rift release). Both families stand.
4. **P9 Q3 (GUARD):** `sfx.portal()` call sites `>= 3` → `>= 2`, with beginTransit carrying none (the named baseline duplicate) and openRift carrying it.
   - The comments I first wrote contained the literal `sfx.portal()` and kept P9 green by accident. I reworded them so the guard is honest.
5. **PIN-M5B-74:** row 74's record site `endTransit` → `doCross:ARRIVE`. The release is still single: one `travelSound("rift", {level})`, none in endTransit, no bare `travelSound("rift")`.

## Test evidence
- **Baseline (pristine demo345 copy, assets regenerated with `build3.py --lite`, outputs sha256-identical before and after):** **4072 passed, 0 failed.**
- **demo346, two runs:** **4079 passed, 0 failed** each time (4072 + 7 PIN-TV).
- **Falsifier.** demo346's test3.mjs run on a pristine demo345 copy (temporary, removed): **4068 passed, 11 failed**.
  - The new pins that fail are exactly **PIN-TV-1, 2, 3, 4, 6, 7**.
  - **PIN-TV-5** (the GUARD that the baseline fails PIN-TV-1, through the duplicate `sfx.portal()` at both seams) **passes**.
  - The five re-pinned shipped pins fail there by construction.
- `node --check` is clean on game3.js, test3.mjs, the regenerated `_built_module3.mjs` and tv-render-check.mjs.

## Risks for the consumer and Will
- **Unheard.** There is no browser at producer level and no MCP play server is attached to this seat. Every level was rendered offline, not played.
  - PIN-TV-1's played path (`travelVocabState().events` reading `[OPEN, DEPART, ARRIVE]` across a bridge-tune walk) is the consumer's e2e leg.
- **The arrival beat now waits 900 ms.** Any e2e check that expects arrival narration within ~1 s of a crossing should allow for it.
- **The tick is louder than shipped.** The rendered tick is 10.7 dB over the shipped one: 0.10, the brief's figure, against 0.029 shipped. Under the portal chord it is still 10.8 dB down.
