# DIAGNOSIS — M5b sound-assignment remainder (EE 2875), demo309 (copy of demo306)

Base: `git fetch origin` head **80305ac** (fdfb8fb is an ancestor — OK). Baseline demo309 as copied: first needed `assets/2523` restored (`cp -r ~/nf-ship-ee2523/builds/demo300/assets/2523 builds/demo309/assets/2523`; gitignored, never committed), then **3707 passed / 0 failed**. All sites below are in demo309/game3.js (pre-edit line numbers).

Method: for each row, search by fixture tag and by the feature's own event; an assignment is landed only where the act is discrete, the feature's own, and not already carrying the same sound. Rows without such a site are listed not-located and NOT forced.

## LANDED (9 sites, 10 rows: 11, 31, 37, 49, 51, 53, 59+125, 74, 79)
| row | site | why it is the feature's own act | assignment |
|---|---|---|---|
| 31 | `getElementById("id-choose")` click handler, 13735-13747 | F-GAME-54 identity: `chooseHome(identity, choice, …)` IS the coordinate-choice act (nine components, 1–999). The refused coordinate returns early (silent); success persists and writes | `uiSound("accept")` after the ok-check + persistIdentity — on the answer, not the click |
| 37 | `resolveGestureShape(shape)` 16152 | single function both the mouse (mouseup) and touch (touchend) classify paths call, only with a non-null `classifyStroke` result (16146/17312) | `uiSound("press")` first act |
| 49 | `syncHud` 13340-13342 | `scoreFloaterText(prev, now)` returns a string only on a gain; `coinFloater` is the rise | `uiSound("press")` inside the same `if (scoreFloatD1)` |
| 51 | `trySandSet()` success path 10127-10187 | XS-2 shaping verb (melt SETS to glass) — after all refusals; the melt hiss is Q2's and untouched | `uiSound("fold",{open:true})` |
| 11 | `showMonsterIntro` ~7484: `drawPortraitFor(introKindKey(kind), ic, {heartOpacity:0.16})` | G-12 portrait display, once per kind (introduced-set gate) | `uiSound("preview",{value:0.16})` — PARTIAL: the banter portrait (2736) is not assigned, Joy's recorded voice already sounds there |
| 53 | `mpHandle…` 15111 `mpRosterApply` → `evts.joined` (mp.js:153) | a fox arriving is the roster's `joined` event | `uiSound("preview",{value:0.5})` once per message (a connect's full roster = one arrival moment) |
| 59+125 | `syncMonsterMeshes`, the `monsterThreatStance(m)` read ~8223 | F-GAME-97's stance IS the threat presenting (an engaged thing stands to fight); CX5-2 "the threat presents" pins heading/front on the same engaged thing and code keeps no separate present beat — ONE site serves both rows | `sfx.signatureVoice(kind, bearing)` once per rising edge, re-armed when the stance ends (new `threatPresented` Map) |
| 74 | transitStep walk-complete branch ~11550 (`T.crossed = true` after the `p/a.along >= TUNNEL_LEN-3` test) | F-GAME-120's own-cell crossing completes here (bore frame OR captured approach frame) | V1-style named record `T.assignedSound = {row:74, verb:"rift", site:"endTransit"}`; the shipped release endTransit() sounds on the next statement IS the So leg — no second sound (an added call would double it and break the shipped P6 guard) |
| 79 | `stepPrince` ear-flick edge ~7896-7898 (`flick` from `princeEarFlickDue`) | the Prince's ear-flick fires 0.5 s after its causing sound; the flick begin is the trigger | `signatureVoice("mesa", bearing)` once per flick (keyed to `u.princeEarFlickAt`) |

## Rows 31 / 117 verdicts
- **31 — coordinate-choice EXISTS**: `id-choose` (13735) → `chooseHome` (identity.js:303). Landed `accept` (the entry thud is M5's, not in this tree).
- **117 — NO dismissal site, on evidence**: `#ee-line` is written exactly once at boot (17047-17053: text, " ◆" suffix, `dataset.shape`) and nowhere else in game3.js (`grep ee-line` = 17047/17052/17053/18016(print)); index.html:282 says it is "always on screen"; the only show/hide on that cluster, `#topcenter.ver-on` (mouseenter/leave/touch), reveals `#vertip`, not the pill. No timeout/clear/expiry act exists → drops to Group B.

## NOT LOCATED (genuine search; never forced)
- **5** wg7/8/9: wg7 = palette derivation (5405), wg8 geometry reaches the world through `reconcileGeometry` silently, wg9 = gummies/muffin world content (8257-8789); no discrete "new-region reveal/display" act.
- **13** X-factor surfaces: `xFactorLogin` (4631) is a network grant read; surfaces are strings (`xSurfaceStringsNow`); no open/close act.
- **24** F-GAME-51: no "accelerat" in game3.js; the tag is a continuous-position read (7568) and a ceiling setter (14983) — no discrete acceleration event.
- **27** F-GAME-60: the tag is the Hall climb-out/port-out geometry (11232); the boss does not exit.
- **28** F-GAME-61: no tag in game3.js; the challenge opening already carries the shipped `captainRoar` (9471) / BEAT-guardian-contact (9618) — not forced.
- **29** F-GAME-62: `stepJoy` (8655) is a per-frame follow; no discrete "stay" event (a per-frame sound would be a chorus).
- **30** F-GAME-44 bubble: no "bubble" in game3.js; tag sites are fight-layer cell gates.
- **54** F-GAME-92: the tag in game3.js is the hum's bounds (2675), not a post-boss sequence; the post-boss pull (9946) already sounds `travelSound("sliders")`; no distinct resolution beat located.
- **68** telemetry emitter: the emit/send lives in telemetry.js (`send(batch)`, :112), outside the allowed files; game3.js `srSend` (18318) is the speedrun witness stream — a different feature.
- **75** F-GAME-119: no "viewport grid"/"landscape" in game3.js.
- **77** F-GAME-114 wall-stop: monster movement is in world.js `_monsterMove`; no game3.js event.
- **95** death-band fix: the fix is damage gates D1/D2 (9472-) that suppress a landing; there is no band-crossing act to sound.
- **97** F-GAME-127: sites are render interpolation (8149-8200); no spawn-in-hearing event.
- **98 / 103** galaxy drift: a continuous rotation (17594-17599); no milestone event.
- **101** palettes: `applyRealmPalette` (5579) co-fires with the shipped rift/portal sounds on crossings; the design's "where no rift sound already fires" cannot be evaluated at the site.
- **104** ExoSand presence: no display act beyond the skills line.
- **121** portal frames: `portalView` creation (11045) is the same ring-display act that already sounds `travelSound("rift",{preview:true})` (11259, rows 87/94); adding one would double it.
- **122** visual bar: `q6RenderVisualBar` renders a static null-record "not yet walked" line on menu open (same act as the shipped open sound) and on the row click (a click, not an answer); no update act.
- **161** worldgen caves/mountains: no "cave"/"mountain"/"ridge" reveal event in game3.js (chunks generate silently).
