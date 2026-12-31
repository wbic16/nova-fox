# Shelly — Total Immersion audit, 2026-12-12

Follow-up pass, re-pinned. The first-pass headline (18/129 at EE 4200) is superseded by the two counts below. The per-row sections further down are the first pass; where this follow-up names a row, the follow-up wins.

## Follow-up pin

**Commit `9060e3e1c35df3d622e9b3a620d39405fbe2b71a`**, 2026-12-12 10:44 -0600, "consumer merge ee4193-row13-sotosmtati". **Build `builds/demo369`.** **Stamp `NF_SHIP_EE:4204`** (in `index.html`, `game3.js`, and `lite.html`).

There is no `builds/demo413` directory on exo. `demo413` is the archive name in the EE 3080 census addendum for the row-35 ship at `NF_SHIP_EE:4200` (stamp commit `6d723ef`). That commit is an ancestor of this HEAD. The working tree stayed `builds/demo369` and was restamped 4200 → 4204. The only game delta after the first pin (`829c173`, stamp 4200) is that restamp plus row 13's five new legs.

The attached census (`sha256` prefix `a1614e1f`) was used for row identity and for the symbols later ships claim. Its verdicts were not copied.

## The two bars

A row is fully present on a bar only when all six channels pass that bar. Rows 6 and 8 stay resolved and are on neither count. PARTIAL fails both.

| Channel | Repo bar (census convention, EE 3080 RESULT plus its addenda) | Stricter bar (this audit) |
|---|---|---|
| Si | A mesh, canvas, or DOM node for the row is created or updated from the game loop or an input handler. | Same. |
| So | A sound plays on that path: `uiSound`, `impactSound`, `tone`, `travelDepart` / `travelSound`, `signatureVoice`, `chime`, the music engine, or a grain/melt voice. `m5Seam(n, "own")` counts only beside a real sound on the same path. | Same. |
| To | `m4Touch`, `m4bTouch`, `tvTouch`, `impactSound`, or `monsterHurt` on a player path. A `seam: null` record with no other call fails. | Same. A call tagged to a different row does not transfer. |
| Sm | A color the player sees comes from `scentClassFor`, `scentClassForBlock`, `scentSurfaceClass`, or `SCENT_CLASSES`. The census's own "thin" credits count: a pane-frame `S-GLIMMER` tint, the kind's class at the row's own event, `S-DANGER` only when the addendum credits it at that event. A hand hex that never consults the class table fails. | The class has to be resolved for this row's own event and applied to this row's own draw. A thin tint that belongs to a neighboring surface fails. A fixed hex fails. The kind's resting halo is the creature's smell, not a second feature's, unless the feature's own flash uses the class. |
| Ta | A `shapeRecipe` verb (`FILL`, `TURN`, `NOTCH`, `SHRINK`, `SPLIT`) changes a drawn measure, or the row's own geometry is built (a creature's parts, the form sprite's frames, the rift ring — the census's operative reading). An unread `shapeFamily` field fails. | A verb or the row's own geometry must change the draw. Ring geometry counts only when this row is the ring. An unread field fails. |
| Ti | Something that changes while the row is active is drawn or heard: a phase bar, a fade window, a floater's timed rise and removal (the 2.1 s life the addenda credit), `swingT`, recoil ticks, the collectible beat, grain cadence, a per-frame distance ramp the census named (row 56), the music bar, the shared breath on a monster mesh, the L6 phase step inside the palette (row 101, the census's named judgment). A timestamp that is stored and never drawn fails. | The row's own age, phase, or decay changes its own draw or sound. A one-shot `performance.now()` fails. A floater that is removed on a fixed timer without the glyph changing during that life fails. A distance ramp fails. The shared breath counts only for the monster rows that wear it. The L6 phase inside `applyRealmPalette` does not count as the palette's clock. |

## Both counts, at `9060e3e` / demo369 / `NF_SHIP_EE:4204`

- **Repo bar: 31 of 129.**
- **Stricter bar: 26 of 129.**

The five rows that pass the repo bar and fail the stricter bar:

| Row | What the repo bar accepts | Why the stricter bar fails |
|---|---|---|
| 18 | Workshop pane frame wears `scentSurfaceTint(..., scentSurfaceClass("frame"))` = S-GLIMMER (`game3.js:22151`). The EE 4065 addendum called this smell "thin, as census-scored." | The crafting plates themselves are still the fixed hexes `0xcfc8b8` and `0x8a7f6c` (`game3.js:12825`). That is not this row's own class. **Sm fails.** |
| 23 | `sfx.travelDepart` at the transit (`game3.js:21810`), the rift ring's S-GLIMMER tint (`game3.js:21606`), the ring mesh, and the bore's pitch over the walk. | **Ta fails.** The ring is geometry. It is not a `shapeRecipe` verb. The census named this exact caveat and still counted the ring. |
| 56 | `row56AggroScentClass` exists (`game3.js:2128`) and `row56StepHalo` runs from `syncMonsterMeshes` (`game3.js:16457`). Halo opacity is `row56AggroK(distance)` every frame. The addendum's time leg is "per-frame live distances." | **Ti fails.** Distance is not a clock. The halo does not age, pulse, or decay on its own. |
| 59 | `row59ThreatScentClass` exists (`game3.js:2352`) and `row59StepThreatHalo` runs from the same mesh sync (`game3.js:16460`). Sound is `signatureVoice` on the stance's rising edge. The addendum's time leg is the stalker's pause. | **Ti fails.** The halo holds at a constant strength for the whole stance. Nothing of the presentation itself changes with time. |
| 82 | The snapshot glyph is drawn and removed after 2100 ms (`game3.js:9087`). The addenda count that same 2.1 s floater life as time for rows 49 and B-1. | **Ti fails.** The glyph does not change during those 2100 ms. It appears, then it is deleted. |

Rows moved to fully present on **both** bars in this pass, because the first pass missed a player-path mechanism that meets the stricter bar too. Each is called from `animate` or from an input handler in the 4204 file:

- **2** — `formStep` (`game3.js:25222`, called from `animate`) advances `formAnimT` and redraws the authored sprite. That is shape and time.
- **12** — `collectMeet` chimes, impacts M8, and floats S-GLIMMER; `syncCollectMeshes` writes `beatMat.emissiveIntensity` from `collectEncounterBeat` every frame (`game3.js:10484`).
- **13** — new since the first pin. `row13StepXFactor` is in `animate` (`game3.js:28703`). The grant plays `sfx.tone` from `scentPadHz` (`game3.js:11048`), `row13Touch` runs on a multiplier application, and the glyph and time line are drawn.
- **35** — `row35RenderRetry` (`game3.js:22651`) draws the arc and the HUD line; `playRow35Voice` runs at the retry (`game3.js:22731`); `row35StepRetry` is in `animate`.
- **57** — `row57HpScentClass` tints the HP bar; the fill is the HP fraction; `drawHpBarSprite` runs from the mesh sync.
- **58** — `row58StepRecoilHalo` draws the class halo only while `recoilTicks > 0` (`game3.js:13796`), from the mesh sync.
- **60** — `row60ModulesScentClass` paints the modules glyph; opening the world page plays sound and touch (`game3.js:26621`); `setInterval(ba2PollWorld, 250)` moves the marker (`game3.js:26622`).
- **65** — `stepGrains` and `stepGrainPlates` are in `animate`. Gust and packing play `playGrainVoice`; plates FILL and SHRINK; the carrier uses `grainScentWeights()` (S-EARTH); the cadence is 120 ms.

## Row identity for 3, 4, 52, 71, 73, 76, 78, 80, 81

The EE 3080 RESULT marks all nine FULLY PRESENT and does not print a feature title for any of them. Packets: 3 and 4 are PACKET-1, 52 is PACKET-3, and 71, 73, 76, 78, 80, 81 are PACKET-4. They are the rows the EE 2816 gap table also leaves unnamed, because that table only listed rows that were not fully present.

The 4204 tree has no `row3`, `row4`, `row52`, `row71`, `row73`, `row76`, `row78`, or `row81` symbol. They stay **not fully present on both bars**. The failing legs are all six: there is no player-path mechanism to score. Guessing that they are the husk, the moss, or the wisp would be inventing the mapping the census file does not contain.

**Row 80** is the one the shipped code names. `game3.js:2858` says the Bouncer's bounce-arc halo is row 80, and refuses to let that halo count as row 83's smell. `syncBouncer` (`game3.js:16128`, from the mesh sync inside `animate`) draws the arc (`bouncerMeshYOffsetAt`), drifts the stripes, and wags the tail on `bouncerArcAt(now)`. That is sight, shape, and time. The spring sound and `m4Touch(83)` on the next lines are tagged to row 83. **Both bars: not fully present. Failing legs: So and To.**

## Where this audit disagrees with the 85, under the repo bar

The attached RESULT's last addendum says the headline became **85/129** at the row-35 ship (`NF_SHIP_EE:4200`, archive name demo413). The same file prints the starting 26 and 33 later completions, which is 59 rows, and does not include the addenda for the other 26. The disagreement list below is those 59, minus the rows that pass the repo bar on the 4204 tree. It is not a silent adoption of 85.

Passing the repo bar, inside that named 59: 1, 2, 12, 16, 18, 20, 23, 25, 34, 35, 36, 38, 39, 40, 41, 42, 48, 50, 55, 56, 57, 58, 59, 60, 65.

Still not fully present under the repo bar, with the leg that fails:

| Row | Failing leg under the repo bar | Why |
|---|---|---|
| 3 | all six | No feature title in the census, no symbol in the tree. |
| 4 | all six | Same. |
| 14 | Sm, Ta, Ti | The parts list is drawn. A class glyph and a phase that moves the mark were not found on a player path in the first pass, and row 14's code did not change in the 4204 delta. |
| 15 | So, To, Sm | The proving-touch section's sound, impact, and class border were not found as this row's own. |
| 17 | So, To, Sm | Same, for the ladder section. |
| 19 | So, To, Sm | Same, for the contact section. |
| 28 | Sm, Ta | Hall-boss challenge. No class and no shape frame of its own. Time is only partial. |
| 33 | So, To, Sm, Ta | Contact ring. Smell and shape are partial (a class or a verb is named and not shown driving the ring). No sound or touch tagged to row 33 was found. |
| 37 | Sm, Ta | Stroke trail. The class tint is partial. No shape verb is drawn. |
| 43 | So, To, Sm | Water cue. Smell is partial. The wash sound and the row's own touch were not found separate from rows 66 and 102. |
| 45 | So, Sm, Ta | Attack arc. All three are partial: the swing sound is `m5Seam(45, "own")` without a confirmed beside-sound in the 4204 re-read, and the class and TURN frame were not confirmed drawn. |
| 47 | Sm, Ta | Giver voice and `m4Touch(47)` are real (touch fired in the play session). The halo class is computed and not confirmed on the giver mesh. No shape frame. |
| 49 | Si, Sm, Ta, Ti | Score floater. Smell and shape are partial. No draw of the class glyph was confirmed, so time has nothing to change. |
| 51 | Si, Sm, Ta, Ti | Sand set. Same pattern as 49. |
| 52 | all six | No feature title, no symbol. |
| 66 | So, Sm, Ta | Atmosphere. Shape is partial (mote count). No row-66 sound or class apply was confirmed beyond the shared wind bed. |
| 71 | all six | No feature title, no symbol. |
| 73 | all six | Same. |
| 76 | all six | Same. |
| 78 | all six | Same. |
| 80 | So, To | The arc is drawn and timed. The spring and the impact are `m4Touch(83)`. |
| 81 | all six | No feature title, no symbol. |
| 84 | To, Ta, Ti | Bouncer strike smell is the class halo. Touch is not a row-84 call. Shape is partial. No decay of that halo was confirmed as this row's clock. |
| 87 | Si, So, Sm, Ta, Ti | `tvTouch(87)` may be the touch. The other five were not confirmed as this row's own rather than the shared portal. |
| 89 | Si, Sm, Ta, Ti | Token economy. Sound and touch were found in the first pass. No class, shape, time, or own drawing. |
| 93 | So, To, Ti | `row93StrikeScentClass` exists at `game3.js:3237` and `row93StepStrike` is in `animate` (`game3.js:28877`), so smell and shape are the claimed ones. Sound, touch, and a clock of the proximity strike were not confirmed. |
| 94 | Si, So, Sm, Ta, Ti | Same split as row 87. Touch may be `tvTouch(94)`. The rest is the shared portal. |
| 96 | Ta, Ti | Dodge sound, touch, and S-GLIMMER popup are real. The startle pose is not a shape verb, and the 120 ms window is not drawn as this row's clock. |
| 102 | So, Sm, Ta | Haze. Shape is partial. No row-102 sound or class apply confirmed beyond the shared fog. |
| 105 | Si, To, Sm, Ta, Ti | `playMeltVoice` is the sound. The melt has no confirmed class color, shape, touch, or drawn clock of its own. |
| 108 | all six | Coin and credit. No row-tagged draw, sound, touch, class, shape, or clock was found. The collection surface is row 12. |
| 111 | So, Sm, Ta, Ti | Place-block. Smell is partial. No sound, shape verb, or clock confirmed for the placement itself. |
| 124 | all six | Blow. `m6StrikeNotch` exists. It was not confirmed as this row's drawn notch on a player path in this pass, so none of the six is booked. |
| B-1 | Si, So, To, Sm, Ti | `setNextFloaterShapeB1` runs before the meeting floater. The glyph draw, the chime, the impact, the class, and the 2.1 s life were not confirmed as B-1's own rather than row 12's. Shape stays partial. |

Claimed symbols, all present in the 4204 file and reached from `animate` or an input handler: `row55StruckScentClass`, `row56AggroScentClass`, `row57HpScentClass`, `row58RecoilScentClass`, `row59ThreatScentClass`, `row60ModulesScentClass`, `row93StrikeScentClass`, `row35RenderRetry`, and `shapeRecipe("monster:"+kind)` (66 call sites). Existing and reached is not the same as all six legs. The failing leg, where there is one, is in the table above.

The first-pass sections below were scored at commit `829c173` / `NF_SHIP_EE:4200`. Use them for the per-channel cites. Where they disagree with this follow-up, this follow-up wins.

Rows 6 and 8 stay RESOLVED and are not in the fully-present count. Lettered rows B-1 and D-2 are inside the 129. B-1 is not fully present. D-2 is not fully present.

## What was scored

A row is FULLY PRESENT only when all six channels are PRESENT. PARTIAL does not complete a row.

- **Si** sight: something is drawn (mesh, canvas, DOM) on a player path.
- **So** sound: a voice, UI sound, travel sound, or the music engine plays for this row.
- **To** touch: a contact plays an impact, or a kind's own hurt noise, from input or the game loop.
- **Sm** smell: a scent class is applied to a color the player sees. A fixed hex that never consults `SCENT_CLASSES` is not smell.
- **Ta** taste/shape: a shape frame or the creature's own geometry changes what is drawn.
- **Ti** time: a clock changes a drawn or heard output. A fixed-duration toast is PARTIAL.

A channel is ABSENT when the only trace is a debug console, a unit test, an unread field, or a recipe key that no renderer reads. `window.NOVA_FOX3` is a reader used to observe play. It is not itself a channel.

The player file is `builds/demo369/index.html`. `game3.js` is inlined in it at a constant offset of **+71450** lines (checked: the stamp and `row62DoorCheckFire` match; one substituted line, `NF_PART_TABLE`, is still one line). `world.js` is inlined at **+55312**. Cites below give both.

## Play session

Headless Chrome loaded `builds/demo369/index.html`, clicked the splash the way a player does, held W for 1.5 s and tapped Space. The fox moved from (8.5, 18.0, 8.5) to (5.73, 20.26, 11.27). The audio context went from absent to `running`. `impactSounds` reached 8.

Observed firing in that session:

- Row 101 sight: `paletteNow` was already nova, with a live fog color, before any debug call.
- Row 7: `musicShape7` was live (state BASE, scent S-GLIMMER, verb FILL) after the walk.
- Row 47 touch: `m4Rows['47']` became 1. A giver-voice stat appeared in the same walk.
- Row 83 touch and spring: `m4Rows['83']` became 5 and `bouncerSprings` appeared.
- Rows 85 and 126 touch: both became 1 on the click that left the splash.

Every other row in this audit is **code-path-only**. The loop running is not the same as each row firing.

## Disagreements with the ledger

The ledger's fully-present set and this audit disagree on **56** rows. The ledger is the 2026-12-11 list (66 rows). This tree has had many row ships since that list was written, and several of the 66 do not survive a fresh read.

### Ledger says fully present; this audit does not

- **Row 2** (Customizable player forms). Short: Ta ABSENT, Ti PARTIAL.
- **Row 3** (name not carried in the EE 2816 gap table (pre-programme FULLY PRESENT)). Short: Si ABSENT, So ABSENT, To ABSENT, Sm ABSENT, Ta ABSENT, Ti ABSENT.
- **Row 4** (name not carried in the EE 2816 gap table (pre-programme FULLY PRESENT)). Short: Si ABSENT, So ABSENT, To ABSENT, Sm ABSENT, Ta ABSENT, Ti ABSENT.
- **Row 12** (Collectibles encounter). Short: So ABSENT, To ABSENT, Sm ABSENT, Ta ABSENT, Ti PARTIAL.
- **Row 14** (Lite PART_NAMES producer fix). Short: Sm ABSENT, Ta PARTIAL, Ti PARTIAL.
- **Row 15** (Touch-harness fix). Short: So ABSENT, To ABSENT, Sm ABSENT.
- **Row 17** (Ladder harness delta fix). Short: So ABSENT, To ABSENT, Sm ABSENT.
- **Row 18** (The Workshop (portal 168 world)). Short: Sm ABSENT.
- **Row 19** (#24 harness hardening). Short: So ABSENT, To ABSENT, Sm ABSENT.
- **Row 23** (F-GAME-52 portals connect realms). Short: Si ABSENT, So ABSENT, Sm ABSENT, Ta ABSENT, Ti ABSENT.
- **Row 28** (F-GAME-61 Hall boss challenge). Short: Sm ABSENT, Ta ABSENT, Ti PARTIAL.
- **Row 31** (Hardcore suite (F-GAME-54..58)). Short: Si ABSENT, Sm ABSENT, Ti PARTIAL.
- **Row 33** (Contact-noise fix). Short: So ABSENT, To ABSENT, Sm PARTIAL, Ta PARTIAL, Ti PARTIAL.
- **Row 37** (classifyStroke seam fix). Short: Sm PARTIAL, Ta ABSENT, Ti PARTIAL.
- **Row 43** (F-GAME-85 water cue). Short: So ABSENT, To ABSENT, Sm PARTIAL, Ti PARTIAL.
- **Row 45** (F-GAME-83 attack animation half size). Short: So PARTIAL, Sm PARTIAL, Ta PARTIAL.
- **Row 47** (Quest Givers S1 (Seren)). Short: Sm PARTIAL, Ta ABSENT, Ti PARTIAL.
- **Row 49** (Dopamine D1 — score floater). Short: Si ABSENT, Sm PARTIAL, Ta PARTIAL, Ti ABSENT.
- **Row 51** (ExoSand XS-2 (grains / sand skill)). Short: Si ABSENT, Sm PARTIAL, Ta PARTIAL, Ti ABSENT.
- **Row 52** (name not carried in the EE 2816 gap table (pre-programme FULLY PRESENT)). Short: Si ABSENT, So ABSENT, To ABSENT, Sm ABSENT, Ta ABSENT, Ti ABSENT.
- **Row 56** (F-GAME-93 F1 aggro truth). Short: Ti PARTIAL.
- **Row 57** (F-GAME-94 monsters wear their hits). Short: Sm PARTIAL, Ta PARTIAL, Ti PARTIAL.
- **Row 58** (F-GAME-96 struck monster recoils). Short: Ti ABSENT.
- **Row 59** (F-GAME-97 threat presentation (first form)). Short: So ABSENT, Ti ABSENT.
- **Row 60** (Modularization step 1). Short: So ABSENT, To ABSENT, Ti ABSENT.
- **Row 61** (F-GAME-98 license-key dialog). Short: So ABSENT, Ti ABSENT.
- **Row 64** (ExoSand micro-optimizations). Short: So ABSENT, To ABSENT.
- **Row 65** (Procedural voxel grains). Short: Si ABSENT, So ABSENT, To ABSENT, Sm ABSENT, Ta ABSENT.
- **Row 66** (Atmosphere stack (lighting/water/wind)). Short: So ABSENT, Sm ABSENT, Ta PARTIAL.
- **Row 71** (name not carried in the EE 2816 gap table (pre-programme FULLY PRESENT)). Short: Si ABSENT, So ABSENT, To ABSENT, Sm ABSENT, Ta ABSENT, Ti ABSENT.
- **Row 73** (name not carried in the EE 2816 gap table (pre-programme FULLY PRESENT)). Short: Si ABSENT, So ABSENT, To ABSENT, Sm ABSENT, Ta ABSENT, Ti ABSENT.
- **Row 74** (F-GAME-120 rift crosses from its own cell). Short: So ABSENT, Sm PARTIAL, Ti ABSENT.
- **Row 76** (name not carried in the EE 2816 gap table (pre-programme FULLY PRESENT)). Short: Si ABSENT, So ABSENT, To ABSENT, Sm ABSENT, Ta ABSENT, Ti ABSENT.
- **Row 78** (name not carried in the EE 2816 gap table (pre-programme FULLY PRESENT)). Short: Si ABSENT, So ABSENT, To ABSENT, Sm ABSENT, Ta ABSENT, Ti ABSENT.
- **Row 79** (Prince ear-flick trigger wiring). Short: So ABSENT, Sm PARTIAL, Ta PARTIAL, Ti ABSENT.
- **Row 80** (name not carried in the EE 2816 gap table (pre-programme FULLY PRESENT)). Short: Si ABSENT, So ABSENT, To ABSENT, Sm ABSENT, Ta ABSENT, Ti ABSENT.
- **Row 81** (name not carried in the EE 2816 gap table (pre-programme FULLY PRESENT)). Short: Si ABSENT, So ABSENT, To ABSENT, Sm ABSENT, Ta ABSENT, Ti ABSENT.
- **Row 82** (Snapshot / persistence engine). Short: Ti PARTIAL.
- **Row 83** (F-GAME-121 Bouncer chirp retune). Short: So ABSENT, Ti ABSENT.
- **Row 84** (F-GAME-122 the Bouncer can be attacked). Short: To ABSENT, Ta PARTIAL, Ti PARTIAL.
- **Row 85** (F-GAME-123 mouse auto-capture (first form)). Short: So ABSENT, Ti PARTIAL.
- **Row 87** (F-GAME-125 portals in 168 are not empty). Short: Si ABSENT, So ABSENT, Sm ABSENT, Ta ABSENT, Ti ABSENT.
- **Row 88** (Character audio set (F-GAME-34..39)). Short: So ABSENT, To ABSENT.
- **Row 89** (Token economy core). Short: Si ABSENT, Sm ABSENT, Ta ABSENT, Ti ABSENT.
- **Row 94** (Portal live-view). Short: Si ABSENT, So ABSENT, Sm ABSENT, Ta ABSENT, Ti ABSENT.
- **Row 96** (The Scatter — Small One dodge). Short: Ta ABSENT, Ti PARTIAL.
- **Row 102** (Graphics #2 — atmosphere stack +1). Short: So ABSENT, Sm ABSENT, Ta PARTIAL.
- **Row 105** (Graphics #5 — ExoSand melt). Short: Si ABSENT, To ABSENT, Sm ABSENT, Ta ABSENT, Ti ABSENT.
- **Row 108** (Coin/credit audio + collection identity). Short: Si ABSENT, So ABSENT, To ABSENT, Sm ABSENT, Ta ABSENT, Ti ABSENT.
- **Row 111** (F-GAME-134 click to place blocks). Short: So ABSENT, Sm PARTIAL, Ta ABSENT, Ti PARTIAL.
- **Row 124** (Gameplay #1 — CX5-1 The Blow Lands). Short: Si ABSENT, So ABSENT, To ABSENT, Sm ABSENT, Ta ABSENT, Ti ABSENT.
- **Row B-1** (Gameplay #5 — dopamine D2+D3). Short: Si ABSENT, So ABSENT, To ABSENT, Sm ABSENT, Ta PARTIAL, Ti ABSENT.

### This audit says fully present; the ledger does not

- **Row 7** (Music wiring MW-1..MW-4). All six PRESENT. play-verified frame (musicShape7 live after boot and a walk; audio context running). Sound and time are the same tick, not a metered waveform.
- **Row 9** (Flight gate (grant = license)). All six PRESENT. code-path-only.
- **Row 62** (Door-harness fix). All six PRESENT. code-path-only.
- **Row 109** (F-key map + action buttons + quick recall). All six PRESENT. code-path-only.

Rows 7, 9, 62 and 109 are fully present in this tree and not in the EE 4093 ledger. The flight gate shipped at EE 4179, the action bar at EE 4167, the door check at EE 4193. Row 7's music frame was live in the play session. The ledger never re-scored them.

Nine ledger rows — **3, 4, 52, 71, 73, 76, 78, 80, 81** — have no name in the EE 2816 gap table and no `rowN` tag in the shipped game. They were the pre-programme fully-present set. This audit scores them ABSENT rather than guessing which untagged system they are. Row 80 is mentioned once, as the Bouncer's bounce arc, and that mention is a refusal to let the arc's halo count as row 83's smell (`game3.js:2858`). See Limits.

## The five contested rows

### Row 62 — Door-harness fix — FULLY PRESENT

Code-path-only. The play session did not walk up to the telling door, so `doorShape62` stayed null.

All six run from `doorStep` / `animate`, not from the console. `row62DoorCheckStep` fires when the fox approaches within 4.5 (`game3.js:16786`). `playRow62Voice` plays a wood impact (touch) and a glimmer impact (sound) at `game3.js:16780`. `row62DrawPlaqueGlyph` (`game3.js:16794`) fills an arch by `frame.fill`, notches or splits it, paints `scentUiAccent(frame.scentClass)`, and draws a freshness bar from `1 - time.phase`. `row62StepDoorCheck` is called from `animate` at `game3.js:28331`.

### Row 95 — Death-band mechanism fix — NOT

Code-path-only. The recovery window is real and is not `deathBandTicks`.

- **Si PRESENT.** `drawHpBarSprite` paints one segment per recovery tick under the HP row (`game3.js:13493`). `syncHpBarSprite` runs from `syncMonsterMeshes` inside `animate`.
- **So PRESENT.** `sfx.recoveryReady()` fires when the window hits 0 (`game3.js:15859`).
- **To ABSENT.** `M4_ROWS[95].seam` is null (`game3.js:437`). Nothing rumbles or impacts on the window.
- **Sm ABSENT.** The segments use the fixed hex `#ffe9a8` (`game3.js:13282`), not a scent class.
- **Ta PARTIAL.** The segment count changes, but it is a countdown bar, not a shape-family frame.
- **Ti PRESENT.** `recoveryTicksFor` (`game3.js:13285`) counts the window down on `sub.tickCount`, and the bar empties. The comment at `game3.js:13279` says `deathBandTicks` is a different countdown and is not read here. The old defect (a countdown nobody reads) is fixed for the recovery window and still true of `deathBandTicks`, which is exposed on the debug handle only (`game3.js:29874`).

### Row 101 — Graphics #1, realm palettes — NOT

Sight was play-verified. The other channels are not the palette's.

- **Si PRESENT.** `applyRealmPalette` (`game3.js:12287`) sets background, fog, lights, chunk tint and sky on realm entry. The play boot already had nova applied and a live fog color.
- **So ABSENT.** The function plays no sound. No `row101` sound call exists.
- **To ABSENT.** `M4_ROWS[101].seam` is null (`game3.js:413`). No later touch call names row 101.
- **Sm ABSENT.** The palette colors are the sight. Nothing looks up `SCENT_CLASSES` at the palette change.
- **Ta ABSENT.** No shape frame is resolved for the palette.
- **Ti PARTIAL.** `l6SyncPhase()` runs inside `applyRealmPalette` (`game3.js:12289`). That clock belongs to the lighting phase, not to a palette-owned timer.

### Row 32 — Slope-probe hardening — NOT

Code-path-only. The panel is a player surface. The facts behind it are not.

- **Si PARTIAL.** `useViewport` (`game3.js:22044`) calls `ba2SlopeLook`, which shows the slope panel. The log is written only by wrapping `nfLegSlope` (`game3.js:16485`), and that function is a console command (`game3.js:29365`). A player who never opens the console sees "No rift slope has been walked this visit."
- **So PRESENT.** The same look plays `sfx.travelSound` (`game3.js:16616`).
- **To PRESENT.** The same look plays `sfx.impactSound` (`game3.js:16616`).
- **Sm ABSENT.** `ba2SlopeRecipe` sets accent `S-GLIMMER` (`game3.js:4638`). `q6RenderLines` (`game3.js:16359`) prints text and never reads the accent.
- **Ta ABSENT.** `shapeFamily: "ANGULAR"` on that recipe is never read.
- **Ti ABSENT.** The slope recipe has no phase, age, or marker.

### Row 91 — Giveaway channel — NOT

All six ABSENT. The word `giveaway` does not occur in `game3.js`, `world.js`, `economy.js`, or `index.html`. `test3.mjs` asserts the game source does not contain it. Gift keys (`NFG-`) are the economy, not this row. The EE 2817 amendment had already struck the row from the shipped set for the same reason. Nothing since has put it back.

## Five cheapest open rows

"Open" means not FULLY PRESENT and not RESOLVED. Cost is the number of channels that are not PRESENT. A PARTIAL leg is closer than an ABSENT one.

1. **Row 106** — F-GAME-131 phone screen busyness fix. Short: Ti PARTIAL. The other five channels are on the phone recall stone. Ti is a single performance.now() passed to row106TouchFire when the script wires the button (game3.js:27764), not on the click and not drawn as it ages. The press needs a phase — a mark on the stone that fills or fades across the press — updated from the click, not from script load.
2. **Row 125** — Gameplay #2 — CX5-2 The Threat Presents. Short: Ti PARTIAL. The threat pose, its voice, its scent and its shape all fire on the stance edge (game3.js:16120 and row125ThreatFire). The timestamp passed in is not drawn back. Ti needs the presentation to decay: halo opacity or fill driven by that now, the way row 55's strike halo does.
3. **Row 56** — F-GAME-93 F1 aggro truth. Short: Ti PARTIAL. Sight, sound, touch, smell and shape already run on the aggro flip. Ti is only the moment of the flip. The halo or the stance needs its own clock — a grudge pulse or a countdown drawn on the halo — separate from the shared monster breath.
4. **Row 82** — Snapshot / persistence engine. Short: Ti PARTIAL. The snapshot glyph is removed on a fixed 2100 ms timer (game3.js:9087). Ti needs that life, or the snapshot count, to change the glyph as time passes — a phase bar or a draining fill — rather than a one-shot toast.
5. **Row 92** — Auto-attack preference. Short: Ti PARTIAL. The auto-attack preference already swings, sounds, smells and shapes the blow. Ti is not the swing's own clock. The preference needs the swing arc's progress drawn as this row's time, not only as row 45's sword clock.

## Fully present rows

1, 7, 9, 16, 20, 25, 34, 36, 38, 39, 40, 41, 42, 48, 50, 55, 62, 109.

Monster rows 16, 20, 25, 34, 36, 38, 39, 40, 41, 42, 48 and 50 share one presentation loop in `syncMonsterMeshes`. Each has its own mesh branch, its own `signatureVoice` call, its own `monsterHurt` noise, and its own `SCENT_KIND_CLASS` entry. Their time channel is the shared awake breath `Math.sin(now/260)` applied to that kind's scale, plus, for the Flicker, the strobe, and for the Whistler, `whistlerKeepingTick`. Row 16 and row 50 are one creature (kind `flicker`, card name THE WHISTLER). Both are scored because both mechanisms run on it: the strobe and the hurt chirp for 16, the whistle and the keeping-clock for 50. Limits says what a stricter split would do.

## Per-row record

Evidence lines are the mechanism, not a comment that merely names the row. `basis` is play-verified only when this session saw the channel fire.

### Row 1 — In-game idea door — FULLY PRESENT

ledger FULLY PRESENT. code-path-only.

- **Si PRESENT.** game3.js:12647 (index.html:84097) the telling door mesh is added to the scene; doorStep shows it in nova every frame
- **So PRESENT.** game3.js:24624 (index.html:96074) if (show && !m5DoorWas) m5Seam(1, "ui", "door"); // M5 (EE 2869) row 1: the telling door sounds as it opens for an idea (the act), not on the click that asked
- **To PRESENT.** game3.js:26685 (index.html:98135) if (tellingDoorAimed()) { m4Touch(1, { block: "WOOD" }); toggleIdeas(true); return true; } // M4 (EE 2869): row 1 — the push on the door (wood)
- **Sm PRESENT.** game3.js:12671 (index.html:84121) the door glow pane is set to row1GlowHex(), the door's scent class, while the opening flash lasts
- **Ta PRESENT.** game3.js:3955 (index.html:75405) apexScale: ROW1_APEX_REST + (1 - ROW1_APEX_REST) * rec.fill, told, inWorld };
- **Ti PRESENT.** game3.js:12672 (index.html:84122) door glow opacity is 0.5+0.35*k; k is row1FlashK(age) at game3.js:1209, stepped from doorStep every animate frame

### Row 2 — Customizable player forms — NOT

ledger FULLY PRESENT. code-path-only.

- **Si PRESENT.** game3.js:23449 (index.html:94899) g.fillStyle = scentUiAccent(FORM_SCENT_CLASS, formScentAlpha()); g.fillRect(4, 68, 64, 4); // ROW-2-SM (EE 4053): the portrait's underline, the worn form's clas
- **So PRESENT.** game3.js:25117 (index.html:96567) m5Seam(2, "ui", "morph"); // M5 (EE 2869) row 2: the form change sounds on the apply's answer (r.ok), never on the click
- **To PRESENT.** game3.js:25118 (index.html:96568) m4bTouch(2, {}); // M4b (EE 2876): row 2 — the form taken on
- **Sm PRESENT.** game3.js:23449 (index.html:94899) g.fillStyle = scentUiAccent(FORM_SCENT_CLASS, formScentAlpha()); g.fillRect(4, 68, 64, 4); // ROW-2-SM (EE 4053): the portrait's underline, the worn form's clas
- **Ta ABSENT.** no shape frame drawn by a gameplay-reachable function of this row
- **Ti PARTIAL.** game3.js:1246 a clock or timestamp is read but does not by itself change a drawn or heard output

### Row 3 — name not carried in the EE 2816 gap table (pre-programme FULLY PRESENT) — NOT

ledger FULLY PRESENT. code-path-only.

- **Si ABSENT.** no draw, DOM, or mesh write in a gameplay-reachable function of this row
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To ABSENT.** no gameplay-reachable impact, rumble, or row touch call
- **Sm ABSENT.** no scent class applied by a gameplay-reachable function of this row
- **Ta ABSENT.** no shape frame drawn by a gameplay-reachable function of this row
- **Ti ABSENT.** no gameplay-reachable time carrier for this row

### Row 4 — name not carried in the EE 2816 gap table (pre-programme FULLY PRESENT) — NOT

ledger FULLY PRESENT. code-path-only.

- **Si ABSENT.** no draw, DOM, or mesh write in a gameplay-reachable function of this row
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To ABSENT.** no gameplay-reachable impact, rumble, or row touch call
- **Sm ABSENT.** no scent class applied by a gameplay-reachable function of this row
- **Ta ABSENT.** no shape frame drawn by a gameplay-reachable function of this row
- **Ti ABSENT.** no gameplay-reachable time carrier for this row

### Row 5 — World geometry wg7+wg8+wg9 — NOT

ledger NOT. code-path-only.

- **Si ABSENT.** no draw, DOM, or mesh write in a gameplay-reachable function of this row
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To ABSENT.** no gameplay-reachable impact, rumble, or row touch call
- **Sm ABSENT.** no scent class applied by a gameplay-reachable function of this row
- **Ta ABSENT.** no shape frame drawn by a gameplay-reachable function of this row
- **Ti ABSENT.** no gameplay-reachable time carrier for this row

### Row 6 — Collectibles registry (RESOLVED; surface scored at row 12) — RESOLVED

ledger RESOLVED. code-path-only.

- **Si ABSENT.** no draw, DOM, or mesh write in a gameplay-reachable function of this row
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To ABSENT.** no gameplay-reachable impact, rumble, or row touch call
- **Sm ABSENT.** no scent class applied by a gameplay-reachable function of this row
- **Ta ABSENT.** no shape frame drawn by a gameplay-reachable function of this row
- **Ti ABSENT.** no gameplay-reachable time carrier for this row

### Row 7 — Music wiring MW-1..MW-4 — FULLY PRESENT

ledger NOT. play-verified frame (musicShape7 live after boot and a walk; audio context running). Sound and time are the same tick, not a metered waveform.

- **Si PRESENT.** game3.js:6155 (index.html:77605) if (!el || !el.appendChild) return frame;
- **So PRESENT.** game3.js:6043 (index.html:77493) music tick calls this.playBase(state.realm) and transition(); the same tick calls row7MusicTransition at game3.js:6066. Audio context was running in the play session
- **To PRESENT.** game3.js:7936 (index.html:79386) const r = sfx.impactSound(a.material, a.action, a.force, {});
- **Sm PRESENT.** game3.js:6179 (index.html:77629) const acc = typeof scentUiAccent === "function" ? scentUiAccent(frame.scentClass) : null;
- **Ta PRESENT.** game3.js:6181 (index.html:77631) fillEl.style.height = `${Math.round(frame.fill * 100)}%`;
- **Ti PRESENT.** game3.js:6052 (index.html:77502) the music tick advances on performance.now() (dtS) into musicExploreStep and musicResolveStateEx; crossfades are music.js:25 MUSIC_XFADE_S 2.5 and music.js:77 musicBarPhase

### Row 8 — X Factor Part A (RESOLVED; surface scored at row 13) — RESOLVED

ledger RESOLVED. code-path-only.

- **Si ABSENT.** no draw, DOM, or mesh write in a gameplay-reachable function of this row
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To ABSENT.** no gameplay-reachable impact, rumble, or row touch call
- **Sm ABSENT.** no scent class applied by a gameplay-reachable function of this row
- **Ta ABSENT.** no shape frame drawn by a gameplay-reachable function of this row
- **Ti ABSENT.** no gameplay-reachable time carrier for this row

### Row 9 — Flight gate (grant = license) — FULLY PRESENT

ledger NOT. code-path-only.

- **Si PRESENT.** game3.js:18874 (index.html:90324) row9RenderFlight builds the flight glyph into #topleft; row9StepFlight runs from animate
- **So PRESENT.** game3.js:18958 (index.html:90408) m5Seam(9, "ui", "accept"); // M5 (EE 2869) row 9: the gate answers ok - the key's ring (shipped accept semantics), on the grant, never on the press
- **To PRESENT.** game3.js:9833 (index.html:81283) else if (g9 && !m4bFlightHeld) { m4bFlightHeld = true; m4bTouch(9, {}); }
- **Sm PRESENT.** game3.js:18897 (index.html:90347) const acc = typeof scentUiAccent === "function" ? scentUiAccent(frame.scentClass) : null;
- **Ta PRESENT.** game3.js:18899 (index.html:90349) fillEl.style.height = `${Math.round(frame.fill * 100)}%`;
- **Ti PRESENT.** game3.js:8026 (index.html:79476) const ageS = Math.floor((now - opened) / 1000);

### Row 10 — Portal codes from CYOA — NOT

ledger NOT. code-path-only.

- **Si PRESENT.** game3.js:22151 (index.html:93601) if (!el || !el.appendChild) return frame;
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To PRESENT.** game3.js:8101 (index.html:79551) site: "the portal-code crossing itself: doCross converts a portal target to a realm crossing carrying code+kind, writes state.lastPortal and sounds m4Touch(10);
- **Sm PARTIAL.** game3.js:8105 scent class is computed or stored but this line does not apply it to a color
- **Ta PRESENT.** game3.js:22180 (index.html:93630) fillEl.style.height = `${Math.round(frame.fill * 100)}%`;
- **Ti PRESENT.** game3.js:8135 (index.html:79585) const ageS = Math.floor((now - opened) / 1000);

### Row 11 — G-12 portraits — NOT

ledger NOT. code-path-only.

- **Si PRESENT.** game3.js:14683 (index.html:86133) if (!card || !card.appendChild) return scent;
- **So PRESENT.** game3.js:8227 (index.html:79677) site: "the G-12 portrait showing itself: startIntro shows a monster's intro portrait through drawPortraitFor(introKindKey(kind)) and sounds sfx.uiSound('preview
- **To PRESENT.** game3.js:14671 (index.html:86121) const r = sfx.impactSound(a.material, a.action, a.force, {});
- **Sm PRESENT.** game3.js:14692 (index.html:86142) const acc = typeof scentUiAccent === "function" ? scentUiAccent(scent.scentClass) : null;
- **Ta ABSENT.** no shape frame drawn by a gameplay-reachable function of this row
- **Ti PRESENT.** game3.js:8252 (index.html:79702) const ageS = Math.floor((now - opened) / 1000);

### Row 12 — Collectibles encounter — NOT

ledger FULLY PRESENT. code-path-only.

- **Si PRESENT.** game3.js:10282 (index.html:81732) mesh = buildCollectMesh(entry);
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To ABSENT.** no gameplay-reachable impact, rumble, or row touch call
- **Sm ABSENT.** no scent class applied by a gameplay-reachable function of this row
- **Ta ABSENT.** no shape frame drawn by a gameplay-reachable function of this row
- **Ti PARTIAL.** game3.js:10291 a clock or timestamp is read but does not by itself change a drawn or heard output

### Row 13 — X-factor game surfaces — NOT

ledger NOT. code-path-only.

- **Si ABSENT.** no draw, DOM, or mesh write in a gameplay-reachable function of this row
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To ABSENT.** no gameplay-reachable impact, rumble, or row touch call
- **Sm ABSENT.** no scent class applied by a gameplay-reachable function of this row
- **Ta ABSENT.** no shape frame drawn by a gameplay-reachable function of this row
- **Ti ABSENT.** no gameplay-reachable time carrier for this row

### Row 14 — Lite PART_NAMES producer fix — NOT

ledger FULLY PRESENT. code-path-only.

- **Si PRESENT.** game3.js:16428 (index.html:87878) if (!(m && m.style.display === "block" && w && w.style.display === "block")) return false;
- **So PRESENT.** game3.js:9626 (index.html:81076) sfx.uiSound("accept"); // Q3 (EE 2482): the key turns — on the gateway's answer, never on the click
- **To PRESENT.** game3.js:16430 (index.html:87880) if (typeof sfx !== "undefined" && sfx) { const d = surfaceRecipe("parts", null); sfx.impactSound(d.touch.material, d.touch.action, d.touch.force); } // To: the 
- **Sm ABSENT.** no scent class applied by a gameplay-reachable function of this row
- **Ta PARTIAL.** game3.js:16505 a shape word or frame is named but not shown changing a drawn measure
- **Ti PARTIAL.** game3.js:9632 a clock or timestamp is read but does not by itself change a drawn or heard output

### Row 15 — Touch-harness fix — NOT

ledger FULLY PRESENT. code-path-only.

- **Si PRESENT.** game3.js:17021 (index.html:88471) const g = document.createElement("div");
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To ABSENT.** no gameplay-reachable impact, rumble, or row touch call
- **Sm ABSENT.** no scent class applied by a gameplay-reachable function of this row
- **Ta PRESENT.** game3.js:17030 (index.html:88480) fillEl.style.height = `${Math.round(frame.fill * 100)}%`;
- **Ti PRESENT.** game3.js:4015 (index.html:75465) const ageS = Math.floor((now - opened) / 1000);

### Row 16 — THE FLICKER (monster) — FULLY PRESENT

ledger FULLY PRESENT. code-path-only.

- **Si PRESENT.** game3.js:13952 (index.html:85402) buildMonsterMesh kind === "flicker" builds this creature; syncMonsterMeshes draws it every animate frame
- **So PRESENT.** game3.js:5373 (index.html:76823) signatureVoice plays this kind's own call; syncMonsterMeshes:16022 fires it once when the scent first shows
- **To PRESENT.** game3.js:4956 (index.html:76406) monsterHurt("flicker") is this kind's own hit noise; applyStrikeHit calls it at game3.js:20259 when a strike lands
- **Sm PRESENT.** world.js SCENT_KIND_CLASS flicker; game3.js:15976 scentColorFor lerps that class into the mesh emissive at game3.js:15990 while the creature is not in hit-heat
- **Ta PRESENT.** game3.js:13952 (index.html:85402) the flicker branch builds its own parts (not only a tint on the shared body)
- **Ti PRESENT.** game3.js:16040 (index.html:87490) the Flicker strobe follows _flickerBursting, and mesh.scale includes Math.sin(now/260) at game3.js:16037, consumed by setScalar at 16055

### Row 17 — Ladder harness delta fix — NOT

ledger FULLY PRESENT. code-path-only.

- **Si PRESENT.** game3.js:17095 (index.html:88545) const g = document.createElement("div");
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To ABSENT.** no gameplay-reachable impact, rumble, or row touch call
- **Sm ABSENT.** no scent class applied by a gameplay-reachable function of this row
- **Ta PRESENT.** game3.js:17104 (index.html:88554) fillEl.style.height = `${Math.round(frame.fill * 100)}%`;
- **Ti PRESENT.** game3.js:4087 (index.html:75537) const ageS = Math.floor((now - opened) / 1000);

### Row 18 — The Workshop (portal 168 world) — NOT

ledger FULLY PRESENT. code-path-only.

- **Si PRESENT.** game3.js:12832 (index.html:84282) const slab = new THREE.Mesh(new THREE.BoxGeometry(rec.proportions.w, rec.proportions.h, rec.proportions.d), plateMat);
- **So PRESENT.** game3.js:12874 (index.html:84324) if (show !== m5CraftWas) m5Seam(18, "ui", show ? "open" : "close"); // M5 (EE 2869) row 18: the Workshop's crafting panel opens/closes in the Q3 panel voice, on
- **To PRESENT.** game3.js:26686 (index.html:98136) if (craftingTableAimed()) m4Touch(18, { block: "WOOD" }); // M4 (EE 2869): row 18 — the hand meets the crafting table
- **Sm ABSENT.** no scent class applied by a gameplay-reachable function of this row
- **Ta PRESENT.** game3.js:12862 (index.html:84312) tile.mesh.scale.y = hgt;
- **Ti PRESENT.** game3.js:12771 (index.html:84221) const dirx = -Math.sin(state.yaw), dirz = -Math.cos(state.yaw);

### Row 19 — #24 harness hardening — NOT

ledger FULLY PRESENT. code-path-only.

- **Si PRESENT.** game3.js:17145 (index.html:88595) const g = document.createElement("div");
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To ABSENT.** no gameplay-reachable impact, rumble, or row touch call
- **Sm ABSENT.** no scent class applied by a gameplay-reachable function of this row
- **Ta PRESENT.** game3.js:17154 (index.html:88604) fillEl.style.height = `${Math.round(frame.fill * 100)}%`;
- **Ti PRESENT.** game3.js:4156 (index.html:75606) const ageS = Math.floor((now - opened) / 1000);

### Row 20 — THE BRACEHOLD (monster) — FULLY PRESENT

ledger FULLY PRESENT. code-path-only.

- **Si PRESENT.** game3.js:13938 (index.html:85388) buildMonsterMesh kind === "bracehold" builds this creature; syncMonsterMeshes draws it every animate frame
- **So PRESENT.** game3.js:5365 (index.html:76815) signatureVoice plays this kind's own call; syncMonsterMeshes:16022 fires it once when the scent first shows
- **To PRESENT.** game3.js:4960 (index.html:76410) monsterHurt("bracehold") is this kind's own hit noise; applyStrikeHit calls it at game3.js:20259 when a strike lands
- **Sm PRESENT.** world.js SCENT_KIND_CLASS bracehold; game3.js:15976 scentColorFor lerps that class into the mesh emissive at game3.js:15990 while the creature is not in hit-heat
- **Ta PRESENT.** game3.js:13938 (index.html:85388) the bracehold branch builds its own parts (not only a tint on the shared body)
- **Ti PRESENT.** game3.js:16037 (index.html:87487) bracehold scale coefficient is in the same expression as Math.sin(now/260); mesh.scale.setScalar at game3.js:16055 consumes it every frame. Shared breath, not a private clock

### Row 21 — crossHomeToNova logging instrumentation (reclassified infrastructure) — NOT

ledger NOT. code-path-only.

- **Si ABSENT.** no draw, DOM, or mesh write in a gameplay-reachable function of this row
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To ABSENT.** no gameplay-reachable impact, rumble, or row touch call
- **Sm ABSENT.** no scent class applied by a gameplay-reachable function of this row
- **Ta ABSENT.** no shape frame drawn by a gameplay-reachable function of this row
- **Ti ABSENT.** no gameplay-reachable time carrier for this row

### Row 22 — F-GAME-50 Hall name — NOT

ledger NOT. code-path-only.

- **Si ABSENT.** no draw, DOM, or mesh write in a gameplay-reachable function of this row
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To ABSENT.** no gameplay-reachable impact, rumble, or row touch call
- **Sm ABSENT.** no scent class applied by a gameplay-reachable function of this row
- **Ta ABSENT.** no shape frame drawn by a gameplay-reachable function of this row
- **Ti ABSENT.** no gameplay-reachable time carrier for this row

### Row 23 — F-GAME-52 portals connect realms — NOT

ledger FULLY PRESENT. code-path-only.

- **Si ABSENT.** no draw, DOM, or mesh write in a gameplay-reachable function of this row
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To PRESENT.** game3.js:22407 (index.html:93857) m4Touch(10, { surface: landingSurfaceMaterial() }); m4Touch(23, { surface: landingSurfaceMaterial() }); m4Touch(119, { surface: landingSurfaceMaterial() });
- **Sm ABSENT.** no scent class applied by a gameplay-reachable function of this row
- **Ta ABSENT.** no shape frame drawn by a gameplay-reachable function of this row
- **Ti ABSENT.** no gameplay-reachable time carrier for this row

### Row 24 — F-GAME-51 monster acceleration motion — NOT

ledger NOT. code-path-only.

- **Si ABSENT.** no draw, DOM, or mesh write in a gameplay-reachable function of this row
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To ABSENT.** no gameplay-reachable impact, rumble, or row touch call
- **Sm ABSENT.** no scent class applied by a gameplay-reachable function of this row
- **Ta ABSENT.** no shape frame drawn by a gameplay-reachable function of this row
- **Ti ABSENT.** no gameplay-reachable time carrier for this row

### Row 25 — THE UNDERCUT (monster) — FULLY PRESENT

ledger FULLY PRESENT. code-path-only.

- **Si PRESENT.** game3.js:14157 (index.html:85607) buildMonsterMesh kind === "undercut" builds this creature; syncMonsterMeshes draws it every animate frame
- **So PRESENT.** game3.js:5366 (index.html:76816) signatureVoice plays this kind's own call; syncMonsterMeshes:16022 fires it once when the scent first shows
- **To PRESENT.** game3.js:5008 (index.html:76458) monsterHurt("undercut") is this kind's own hit noise; applyStrikeHit calls it at game3.js:20259 when a strike lands
- **Sm PRESENT.** world.js SCENT_KIND_CLASS undercut; game3.js:15976 scentColorFor lerps that class into the mesh emissive at game3.js:15990 while the creature is not in hit-heat
- **Ta PRESENT.** game3.js:14157 (index.html:85607) the undercut branch builds its own parts (not only a tint on the shared body)
- **Ti PRESENT.** game3.js:16037 (index.html:87487) undercut scale coefficient is in the same expression as Math.sin(now/260); mesh.scale.setScalar at game3.js:16055 consumes it every frame. Shared breath, not a private clock

### Row 26 — Player identity (F-GAME-45) — NOT

ledger NOT. code-path-only.

- **Si PRESENT.** game3.js:24255 (index.html:95705) if (note) note.textContent = "each component is a whole number from 1 to 999 — the coordinate was not written.";
- **So PRESENT.** game3.js:24259 (index.html:95709) sfx.uiSound("accept"); // M5b (EE 2875, row 31, DERIVED): the coordinate choice is seated like the key — on the answer (chooseHome's ok), never on the click; a 
- **To PRESENT.** game3.js:8960 (index.html:80410) if (id) { m4Touch(26, {}); persistIdentity(); queueIdentityLine(); renderIdentity(); m5Seam(26, "ui", "accept"); } // M4 (EE 2869): row 26 — the identity taken 
- **Sm ABSENT.** no scent class applied by a gameplay-reachable function of this row
- **Ta ABSENT.** no shape frame drawn by a gameplay-reachable function of this row
- **Ti PARTIAL.** game3.js:8948 a clock or timestamp is read but does not by itself change a drawn or heard output

### Row 27 — F-GAME-60 Hall boss exits — NOT

ledger NOT. code-path-only.

- **Si ABSENT.** no draw, DOM, or mesh write in a gameplay-reachable function of this row
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To PRESENT.** game3.js:19110 (index.html:90560) m4bTouch(27, {}); // M4b (EE 2876): row 27 — the Hall lets go (the exit beat)
- **Sm ABSENT.** no scent class applied by a gameplay-reachable function of this row
- **Ta ABSENT.** no shape frame drawn by a gameplay-reachable function of this row
- **Ti ABSENT.** no gameplay-reachable time carrier for this row

### Row 28 — F-GAME-61 Hall boss challenge — NOT

ledger FULLY PRESENT. code-path-only.

- **Si PRESENT.** game3.js:18797 (index.html:90247) el.textContent = text;
- **So PRESENT.** game3.js:18442 (index.html:89892) sound in the same reachable function as m5Seam(28, "own") at 18442
- **To PRESENT.** game3.js:18605 (index.html:90055) if (!m4bGuardianHitHeld) { m4bGuardianHitHeld = true; m4bTouch(28, {}); } // M4b (EE 2876): row 28 — the challenge's first landed hit, at the boss's own site
- **Sm ABSENT.** no scent class applied by a gameplay-reachable function of this row
- **Ta ABSENT.** no shape frame drawn by a gameplay-reachable function of this row
- **Ti PARTIAL.** game3.js:18442 a clock or timestamp is read but does not by itself change a drawn or heard output

### Row 29 — F-GAME-62 Joy stays in view — NOT

ledger NOT. code-path-only.

- **Si PRESENT.** game3.js:17471 (index.html:88921) joyMesh.scale.setScalar(joyMesh.scale.x + (target - joyMesh.scale.x) * Math.min(1, dt * 6));
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To PRESENT.** game3.js:18277 (index.html:89727) m4Touch(29, {}); // M4 (EE 2869): row 29 — Joy's rescue contact (A7; A10 considered and not chosen)
- **Sm ABSENT.** no scent class applied by a gameplay-reachable function of this row
- **Ta ABSENT.** no shape frame drawn by a gameplay-reachable function of this row
- **Ti PRESENT.** game3.js:17442 (index.html:88892) const ty = anchor.y + Math.sin(now / 340) * 0.12;

### Row 30 — F-GAME-44 no dead zone in the bubble — NOT

ledger NOT. code-path-only.

- **Si ABSENT.** no draw, DOM, or mesh write in a gameplay-reachable function of this row
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To PRESENT.** game3.js:15850 (index.html:87300) if (adm && !m4bAdmitted.has(m.id)) { m4bAdmitted.add(m.id); m4bTouch(30, { kind: m.kind }); }
- **Sm ABSENT.** no scent class applied by a gameplay-reachable function of this row
- **Ta ABSENT.** no shape frame drawn by a gameplay-reachable function of this row
- **Ti ABSENT.** no gameplay-reachable time carrier for this row

### Row 31 — Hardcore suite (F-GAME-54..58) — NOT

ledger FULLY PRESENT. code-path-only.

- **Si ABSENT.** no draw, DOM, or mesh write in a gameplay-reachable function of this row
- **So PRESENT.** game3.js:24259 (index.html:95709) sfx.uiSound("accept"); // M5b (EE 2875, row 31, DERIVED): the coordinate choice is seated like the key — on the answer (chooseHome's ok), never on the click; a 
- **To PRESENT.** game3.js:18243 (index.html:89693) if (plan.burned) { m4Touch(31, { force: 0.6 }); queueIdentityLine(); } // M4 (EE 2869): row 31 — Hardcore's burn is a taking
- **Sm ABSENT.** no scent class applied by a gameplay-reachable function of this row
- **Ta PRESENT.** game3.js:1638 (index.html:73088) topProfile: m6WardTopProfile(rec.split), splitGap: burned ? M6_HARDCORE_SPLIT_GAP : 0,
- **Ti PARTIAL.** game3.js:8948 a clock or timestamp is read but does not by itself change a drawn or heard output

### Row 32 — Slope-probe hardening — NOT

ledger NOT. code-path-only.

- **Si PARTIAL.** game3.js:16607 ba2RenderSlopeRecord draws text via q6RenderLines when a Workshop viewport is used (useViewport:22044); the log itself is written only by the nfLegSlope console probe (game3.js:16485, command table game3.js:29365)
- **So PRESENT.** game3.js:16616 ba2SlopeLook plays sfx.travelSound on the player viewport-look path (useViewport game3.js:22044)
- **To PRESENT.** game3.js:16616 the same look plays sfx.impactSound
- **Sm ABSENT.** game3.js:4638 ba2SlopeRecipe sets accent S-GLIMMER, but q6RenderLines (game3.js:16359) prints lines only and never reads accent
- **Ta ABSENT.** game3.js:4639 shapeFamily ANGULAR is set on the recipe and never read; q6RenderLines draws no glyph
- **Ti ABSENT.** ba2SlopeRecipe has no phase, age, or marker; the slope panel does not change with time

### Row 33 — Contact-noise fix — NOT

ledger FULLY PRESENT. code-path-only.

- **Si PRESENT.** game3.js:16309 (index.html:87759) ring = new THREE.Mesh(new THREE.TorusGeometry(0.55, 0.05, 8, frame33 ? frame33.segments : 24, frame33 ? frame33.arc : Math.PI * 2),
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To ABSENT.** no gameplay-reachable impact, rumble, or row touch call
- **Sm PARTIAL.** game3.js:4202 scent class is computed or stored but this line does not apply it to a color
- **Ta PARTIAL.** game3.js:4200 a shape word or frame is named but not shown changing a drawn measure
- **Ti PARTIAL.** game3.js:16296 a clock or timestamp is read but does not by itself change a drawn or heard output

### Row 34 — THE STRATUM (monster) — FULLY PRESENT

ledger FULLY PRESENT. code-path-only.

- **Si PRESENT.** game3.js:14172 (index.html:85622) buildMonsterMesh kind === "stratum" builds this creature; syncMonsterMeshes draws it every animate frame
- **So PRESENT.** game3.js:5367 (index.html:76817) signatureVoice plays this kind's own call; syncMonsterMeshes:16022 fires it once when the scent first shows
- **To PRESENT.** game3.js:4964 (index.html:76414) monsterHurt("stratum") is this kind's own hit noise; applyStrikeHit calls it at game3.js:20259 when a strike lands
- **Sm PRESENT.** world.js SCENT_KIND_CLASS stratum; game3.js:15976 scentColorFor lerps that class into the mesh emissive at game3.js:15990 while the creature is not in hit-heat
- **Ta PRESENT.** game3.js:14172 (index.html:85622) the stratum branch builds its own parts (not only a tint on the shared body)
- **Ti PRESENT.** game3.js:16037 (index.html:87487) stratum scale coefficient is in the same expression as Math.sin(now/260); mesh.scale.setScalar at game3.js:16055 consumes it every frame. Shared breath, not a private clock

### Row 35 — crossHomeToNova timeout follow-up — NOT

ledger NOT. code-path-only.

- **Si PRESENT.** game3.js:22273 (index.html:93723) const arc = new THREE.Mesh(
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To PRESENT.** game3.js:8323 (index.html:79773) site: "the home crossing's timeout follow-up: transitStep's walked-back-out branch on a walk home to Nova calls row35CrossingStall, which keeps the walk's progr
- **Sm PARTIAL.** game3.js:8354 scent class is computed or stored but this line does not apply it to a color
- **Ta PRESENT.** game3.js:22262 (index.html:93712) const key = frame && r && r.mesh && row35LinkId != null && state.riftLink && state.riftLink.id === row35LinkId && frame.fill > 0 ? `${frame.twelfths}|${frame.he
- **Ti PRESENT.** game3.js:8396 (index.html:79846) const ageS = Math.floor((now - r.openedAt) / 1000);

### Row 36 — THE THICKET (monster) — FULLY PRESENT

ledger FULLY PRESENT. code-path-only.

- **Si PRESENT.** game3.js:14189 (index.html:85639) buildMonsterMesh kind === "thicket" builds this creature; syncMonsterMeshes draws it every animate frame
- **So PRESENT.** game3.js:5368 (index.html:76818) signatureVoice plays this kind's own call; syncMonsterMeshes:16022 fires it once when the scent first shows
- **To PRESENT.** game3.js:4968 (index.html:76418) monsterHurt("thicket") is this kind's own hit noise; applyStrikeHit calls it at game3.js:20259 when a strike lands
- **Sm PRESENT.** world.js SCENT_KIND_CLASS thicket; game3.js:15976 scentColorFor lerps that class into the mesh emissive at game3.js:15990 while the creature is not in hit-heat
- **Ta PRESENT.** game3.js:14189 (index.html:85639) the thicket branch builds its own parts (not only a tint on the shared body)
- **Ti PRESENT.** game3.js:16037 (index.html:87487) thicket scale coefficient is in the same expression as Math.sin(now/260); mesh.scale.setScalar at game3.js:16055 consumes it every frame. Shared breath, not a private clock

### Row 37 — classifyStroke seam fix — NOT

ledger FULLY PRESENT. code-path-only.

- **Si PRESENT.** game3.js:26879 (index.html:98329) if (!pts || pts.length < 2) { if (strokeTrailEl && strokeTrailEl.style.display !== "none") strokeTrailEl.style.display = "none"; return; }
- **So PRESENT.** game3.js:26930 (index.html:98380) sfx.uiSound("press"); // M5b (EE 2875, row 37, DERIVED): the classified stroke resolves — the classifier's act ticks; unrecognised strokes (null shape) never re
- **To PRESENT.** game3.js:26827 (index.html:98277) const r = sfx.impactSound(a.material, a.action, a.force, {});
- **Sm PARTIAL.** game3.js:26799 scent class is computed or stored but this line does not apply it to a color
- **Ta ABSENT.** no shape frame drawn by a gameplay-reachable function of this row
- **Ti PARTIAL.** game3.js:26913 a clock or timestamp is read but does not by itself change a drawn or heard output

### Row 38 — THE WITHE (monster) — FULLY PRESENT

ledger FULLY PRESENT. code-path-only.

- **Si PRESENT.** game3.js:14206 (index.html:85656) buildMonsterMesh kind === "withe" builds this creature; syncMonsterMeshes draws it every animate frame
- **So PRESENT.** game3.js:5369 (index.html:76819) signatureVoice plays this kind's own call; syncMonsterMeshes:16022 fires it once when the scent first shows
- **To PRESENT.** game3.js:4972 (index.html:76422) monsterHurt("withe") is this kind's own hit noise; applyStrikeHit calls it at game3.js:20259 when a strike lands
- **Sm PRESENT.** world.js SCENT_KIND_CLASS withe; game3.js:15976 scentColorFor lerps that class into the mesh emissive at game3.js:15990 while the creature is not in hit-heat
- **Ta PRESENT.** game3.js:14206 (index.html:85656) the withe branch builds its own parts (not only a tint on the shared body)
- **Ti PRESENT.** game3.js:16037 (index.html:87487) withe scale coefficient is in the same expression as Math.sin(now/260); mesh.scale.setScalar at game3.js:16055 consumes it every frame. Shared breath, not a private clock

### Row 39 — THE BLOOM (monster) — FULLY PRESENT

ledger FULLY PRESENT. code-path-only.

- **Si PRESENT.** game3.js:14226 (index.html:85676) buildMonsterMesh kind === "bloom" builds this creature; syncMonsterMeshes draws it every animate frame
- **So PRESENT.** game3.js:5370 (index.html:76820) signatureVoice plays this kind's own call; syncMonsterMeshes:16022 fires it once when the scent first shows
- **To PRESENT.** game3.js:4976 (index.html:76426) monsterHurt("bloom") is this kind's own hit noise; applyStrikeHit calls it at game3.js:20259 when a strike lands
- **Sm PRESENT.** world.js SCENT_KIND_CLASS bloom; game3.js:15976 scentColorFor lerps that class into the mesh emissive at game3.js:15990 while the creature is not in hit-heat
- **Ta PRESENT.** game3.js:14226 (index.html:85676) the bloom branch builds its own parts (not only a tint on the shared body)
- **Ti PRESENT.** game3.js:16037 (index.html:87487) bloom scale coefficient is in the same expression as Math.sin(now/260); mesh.scale.setScalar at game3.js:16055 consumes it every frame. Shared breath, not a private clock

### Row 40 — THE REACH (monster) — FULLY PRESENT

ledger FULLY PRESENT. code-path-only.

- **Si PRESENT.** game3.js:14246 (index.html:85696) buildMonsterMesh kind === "reach" builds this creature; syncMonsterMeshes draws it every animate frame
- **So PRESENT.** game3.js:5372 (index.html:76822) signatureVoice plays this kind's own call; syncMonsterMeshes:16022 fires it once when the scent first shows
- **To PRESENT.** game3.js:4980 (index.html:76430) monsterHurt("reach") is this kind's own hit noise; applyStrikeHit calls it at game3.js:20259 when a strike lands
- **Sm PRESENT.** world.js SCENT_KIND_CLASS reach; game3.js:15976 scentColorFor lerps that class into the mesh emissive at game3.js:15990 while the creature is not in hit-heat
- **Ta PRESENT.** game3.js:14246 (index.html:85696) the reach branch builds its own parts (not only a tint on the shared body)
- **Ti PRESENT.** game3.js:16037 (index.html:87487) reach scale coefficient is in the same expression as Math.sin(now/260); mesh.scale.setScalar at game3.js:16055 consumes it every frame. Shared breath, not a private clock

### Row 41 — THE PALE (monster) — FULLY PRESENT

ledger FULLY PRESENT. code-path-only.

- **Si PRESENT.** game3.js:14264 (index.html:85714) buildMonsterMesh kind === "pale" builds this creature; syncMonsterMeshes draws it every animate frame
- **So PRESENT.** game3.js:5371 (index.html:76821) signatureVoice plays this kind's own call; syncMonsterMeshes:16022 fires it once when the scent first shows
- **To PRESENT.** game3.js:4984 (index.html:76434) monsterHurt("pale") is this kind's own hit noise; applyStrikeHit calls it at game3.js:20259 when a strike lands
- **Sm PRESENT.** world.js SCENT_KIND_CLASS pale; game3.js:15976 scentColorFor lerps that class into the mesh emissive at game3.js:15990 while the creature is not in hit-heat
- **Ta PRESENT.** game3.js:14264 (index.html:85714) the pale branch builds its own parts (not only a tint on the shared body)
- **Ti PRESENT.** game3.js:16037 (index.html:87487) pale scale coefficient is in the same expression as Math.sin(now/260); mesh.scale.setScalar at game3.js:16055 consumes it every frame. Shared breath, not a private clock

### Row 42 — THE PILLAR (monster) — FULLY PRESENT

ledger FULLY PRESENT. code-path-only.

- **Si PRESENT.** game3.js:14283 (index.html:85733) buildMonsterMesh kind === "pillar" builds this creature; syncMonsterMeshes draws it every animate frame
- **So PRESENT.** game3.js:5360 (index.html:76810) signatureVoice plays this kind's own call; syncMonsterMeshes:16022 fires it once when the scent first shows
- **To PRESENT.** game3.js:4988 (index.html:76438) monsterHurt("pillar") is this kind's own hit noise; applyStrikeHit calls it at game3.js:20259 when a strike lands
- **Sm PRESENT.** world.js SCENT_KIND_CLASS pillar; game3.js:15976 scentColorFor lerps that class into the mesh emissive at game3.js:15990 while the creature is not in hit-heat
- **Ta PRESENT.** game3.js:14283 (index.html:85733) the pillar branch builds its own parts (not only a tint on the shared body)
- **Ti PRESENT.** game3.js:16037 (index.html:87487) pillar scale coefficient is in the same expression as Math.sin(now/260); mesh.scale.setScalar at game3.js:16055 consumes it every frame. Shared breath, not a private clock

### Row 43 — F-GAME-85 water cue — NOT

ledger FULLY PRESENT. code-path-only.

- **Si PRESENT.** game3.js:28565 (index.html:100015) washRipple43 = new THREE.Mesh(new THREE.RingGeometry(0.42, 0.52, 48, 1, 0, Math.max(0.0001, frame.arc)),
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To ABSENT.** no gameplay-reachable impact, rumble, or row touch call
- **Sm PARTIAL.** game3.js:1784 scent class is computed or stored but this line does not apply it to a color
- **Ta PRESENT.** game3.js:28570 (index.html:100020) washSeg43 = frame.filledSegments;
- **Ti PARTIAL.** game3.js:18049 a clock or timestamp is read but does not by itself change a drawn or heard output

### Row 44 — F-GAME-86 sand-shaping cue — NOT

ledger NOT. code-path-only.

- **Si ABSENT.** no draw, DOM, or mesh write in a gameplay-reachable function of this row
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To ABSENT.** no gameplay-reachable impact, rumble, or row touch call
- **Sm ABSENT.** no scent class applied by a gameplay-reachable function of this row
- **Ta ABSENT.** no shape frame drawn by a gameplay-reachable function of this row
- **Ti ABSENT.** no gameplay-reachable time carrier for this row

### Row 45 — F-GAME-83 attack animation half size — NOT

ledger FULLY PRESENT. code-path-only.

- **Si PRESENT.** game3.js:18765 (index.html:90215) swoosh.material.color.setHex(frame.hex);
- **So PARTIAL.** game3.js:18739 m5Seam(45, "own") only records the row; it plays no sound
- **To PRESENT.** game3.js:20237 (index.html:91687) m4Touch(55, c); m4Touch(45, c);
- **Sm PARTIAL.** game3.js:1860 scent class is computed or stored but this line does not apply it to a color
- **Ta PARTIAL.** game3.js:1862 a shape word or frame is named but not shown changing a drawn measure
- **Ti PRESENT.** game3.js:1877 (index.html:73327) lift: Math.sin(t * Math.PI), opacity: 0.75 * (1 - t) };

### Row 46 — F-GAME-87 Joy hum cue — NOT

ledger NOT. code-path-only.

- **Si ABSENT.** no draw, DOM, or mesh write in a gameplay-reachable function of this row
- **So PRESENT.** game3.js:7079 (index.html:78529) sfx.humTone(humNoteHz(humNoteStep++), { peak: 0.06, decay: Math.max(0.25, sched.noteLengthMs / 1000) });
- **To ABSENT.** no gameplay-reachable impact, rumble, or row touch call
- **Sm ABSENT.** no scent class applied by a gameplay-reachable function of this row
- **Ta ABSENT.** no shape frame drawn by a gameplay-reachable function of this row
- **Ti ABSENT.** no gameplay-reachable time carrier for this row

### Row 47 — Quest Givers S1 (Seren) — NOT

ledger FULLY PRESENT. play-verified touch (sfx m4Rows['47'] went 0 to 1 while walking nova) and a giver voice stat appeared.

- **Si PRESENT.** game3.js:10365 (index.html:81815) mesh = buildGiverMesh(giver);
- **So PRESENT.** game3.js:10610 (index.html:82060) sfx.giverVoice(giver.id, "offer"); // Q3 (EE 2482): the giver sounds at the approach edge, beside their words
- **To PRESENT.** game3.js:10528 (index.html:81978) m4Touch(47, {}); // M4 (EE 2869): row 47 — the hand takes what the giver hands over, beside the voice (the Sm leg is M3's)
- **Sm PARTIAL.** game3.js:10574 scent class is computed or stored but this line does not apply it to a color
- **Ta ABSENT.** no shape frame drawn by a gameplay-reachable function of this row
- **Ti PARTIAL.** game3.js:10577 a clock or timestamp is read but does not by itself change a drawn or heard output

### Row 48 — THE MESA (monster) — FULLY PRESENT

ledger FULLY PRESENT. code-path-only.

- **Si PRESENT.** game3.js:14384 (index.html:85834) buildMonsterMesh kind === "mesa" builds this creature; syncMonsterMeshes draws it every animate frame
- **So PRESENT.** game3.js:5361 (index.html:76811) signatureVoice plays this kind's own call; syncMonsterMeshes:16022 fires it once when the scent first shows
- **To PRESENT.** game3.js:4992 (index.html:76442) monsterHurt("mesa") is this kind's own hit noise; applyStrikeHit calls it at game3.js:20259 when a strike lands
- **Sm PRESENT.** world.js SCENT_KIND_CLASS mesa; game3.js:15976 scentColorFor lerps that class into the mesh emissive at game3.js:15990 while the creature is not in hit-heat
- **Ta PRESENT.** game3.js:14384 (index.html:85834) the mesa branch builds its own parts (not only a tint on the shared body)
- **Ti PRESENT.** game3.js:16037 (index.html:87487) mesa scale coefficient is in the same expression as Math.sin(now/260); mesh.scale.setScalar at game3.js:16055 consumes it every frame. Shared breath, not a private clock

### Row 49 — Dopamine D1 — score floater — NOT

ledger FULLY PRESENT. code-path-only.

- **Si ABSENT.** no draw, DOM, or mesh write in a gameplay-reachable function of this row
- **So PRESENT.** game3.js:23856 (index.html:95306) if (scoreFloatD1) sfx.uiSound("press"); // M5b (EE 2875, row 49, DERIVED): the score floater's rise ticks — the score's own tick, only when a floater is shown (
- **To PRESENT.** game3.js:23857 (index.html:95307) if (scoreFloatD1) m4Touch(49, {}); // M4 (EE 2869): row 49 — the floater's rise is pickup-born (consumer composition EE 2972: M5b's press sits beside coinFloate
- **Sm PARTIAL.** game3.js:1920 scent class is computed or stored but this line does not apply it to a color
- **Ta PARTIAL.** game3.js:1926 a shape word or frame is named but not shown changing a drawn measure
- **Ti ABSENT.** no gameplay-reachable time carrier for this row

### Row 50 — The Whistler — FULLY PRESENT

ledger FULLY PRESENT. code-path-only.

- **Si PRESENT.** game3.js:13952 (index.html:85402) buildMonsterMesh kind === "flicker" builds this creature; syncMonsterMeshes draws it every animate frame
- **So PRESENT.** game3.js:5373 (index.html:76823) signatureVoice plays this kind's own call; syncMonsterMeshes:16022 fires it once when the scent first shows
- **To PRESENT.** game3.js:4956 (index.html:76406) monsterHurt("flicker") is this kind's own hit noise; applyStrikeHit calls it at game3.js:20259 when a strike lands
- **Sm PRESENT.** world.js SCENT_KIND_CLASS flicker; game3.js:15976 scentColorFor lerps that class into the mesh emissive at game3.js:15990 while the creature is not in hit-heat
- **Ta PRESENT.** game3.js:13952 (index.html:85402) the flicker branch builds its own parts (not only a tint on the shared body)
- **Ti PRESENT.** game3.js:15845 (index.html:87295) whistlerKeepingTick ages the Whistler every frame and the whistle's stage reads that age; he also breathes with the shared clock at game3.js:16037

### Row 51 — ExoSand XS-2 (grains / sand skill) — NOT

ledger FULLY PRESENT. code-path-only.

- **Si ABSENT.** no draw, DOM, or mesh write in a gameplay-reachable function of this row
- **So PRESENT.** game3.js:19354 (index.html:90804) sfx.uiSound("fold", { open: true }); // M5b (EE 2875, row 51, DERIVED): the sand skill's shaping act — the melt SETS — unfolds into glass; the melt's own hiss s
- **To PRESENT.** game3.js:20849 (index.html:92299) if (block === BLOCK.SANDSTONE) m4Touch(51, { surface: blockMaterialOf(block) }); // M4 (EE 2869): row 51 — a sand-bearing grain placed (block resolver's materia
- **Sm PARTIAL.** game3.js:1988 scent class is computed or stored but this line does not apply it to a color
- **Ta PARTIAL.** game3.js:1994 a shape word or frame is named but not shown changing a drawn measure
- **Ti ABSENT.** no gameplay-reachable time carrier for this row

### Row 52 — name not carried in the EE 2816 gap table (pre-programme FULLY PRESENT) — NOT

ledger FULLY PRESENT. code-path-only.

- **Si ABSENT.** no draw, DOM, or mesh write in a gameplay-reachable function of this row
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To ABSENT.** no gameplay-reachable impact, rumble, or row touch call
- **Sm ABSENT.** no scent class applied by a gameplay-reachable function of this row
- **Ta ABSENT.** no shape frame drawn by a gameplay-reachable function of this row
- **Ti ABSENT.** no gameplay-reachable time carrier for this row

### Row 53 — Presence fix (other foxes present) — NOT

ledger NOT. code-path-only.

- **Si ABSENT.** no draw, DOM, or mesh write in a gameplay-reachable function of this row
- **So PRESENT.** game3.js:25643 (index.html:97093) if (evts.joined && evts.joined.length) sfx.uiSound("preview", { value: 0.5 }); // M5b (EE 2875, row 53, DERIVED): a fox arriving sounds — once per roster messag
- **To ABSENT.** no gameplay-reachable impact, rumble, or row touch call
- **Sm ABSENT.** no scent class applied by a gameplay-reachable function of this row
- **Ta ABSENT.** no shape frame drawn by a gameplay-reachable function of this row
- **Ti ABSENT.** no gameplay-reachable time carrier for this row

### Row 54 — F-GAME-92 post-boss sequence — NOT

ledger NOT. code-path-only.

- **Si ABSENT.** no draw, DOM, or mesh write in a gameplay-reachable function of this row
- **So PARTIAL.** game3.js:19098 m5Seam(54, "own") only records the row; it plays no sound
- **To PRESENT.** game3.js:19099 (index.html:90549) m4bTouch(54, {}); // M4b (EE 2876): row 54 — the grip takes hold (EE 3051: at the Heart-piece pickup, the post-boss beat)
- **Sm ABSENT.** no scent class applied by a gameplay-reachable function of this row
- **Ta ABSENT.** no shape frame drawn by a gameplay-reachable function of this row
- **Ti ABSENT.** no gameplay-reachable time carrier for this row

### Row 55 — F-GAME-95 a landed strike visibly lands — FULLY PRESENT

ledger FULLY PRESENT. code-path-only.

- **Si PRESENT.** game3.js:15529 (index.html:86979) const cv = document.createElement("canvas");
- **So PRESENT.** game3.js:20263 (index.html:91713) applyStrikeHit plays impactSound A1 and A3 for the struck kind, then m5LandedStrikeRows, whose comment names those impacts as this row's sound
- **To PRESENT.** game3.js:20237 (index.html:91687) m4Touch(55, c); m4Touch(45, c);
- **Sm PRESENT.** game3.js:15518 (index.html:86968) return scentHaloK(ROW55_FLASH_TIER, distBlocks) * f * f;
- **Ta PRESENT.** game3.js:15523 (index.html:86973) const fill = frame ? Math.max(0, Math.min(1, Number(frame.fill) || 0)) : 0;
- **Ti PRESENT.** game3.js:15563 (index.html:87013) row55StepHalo sets the strike halo's opacity to row55FlashK(now-at); called from syncMonsterMeshes at game3.js:16092 every frame

### Row 56 — F-GAME-93 F1 aggro truth — NOT

ledger FULLY PRESENT. code-path-only.

- **Si PRESENT.** game3.js:15440 (index.html:86890) const cv = document.createElement("canvas");
- **So PRESENT.** game3.js:15846 (index.html:87296) if (m.aggro && !m._m5Aggro) { m._m5Aggro = true; m5Seam(56, "ui", "press"); } else if (!m.aggro) m._m5Aggro = false; // M5 (EE 2869) row 56 (F-GAME-93): the agg
- **To PRESENT.** game3.js:20730 (index.html:92180) m4Touch(56, c);
- **Sm PRESENT.** game3.js:15429 (index.html:86879) return scentHaloK(ROW56_HALO_TIER, distBlocks);
- **Ta PRESENT.** game3.js:15434 (index.html:86884) const fill = frame ? Math.max(0, Math.min(1, Number(frame.fill) || 0)) : 0;
- **Ti PARTIAL.** game3.js:15847 a clock or timestamp is read but does not by itself change a drawn or heard output

### Row 57 — F-GAME-94 monsters wear their hits — NOT

ledger FULLY PRESENT. code-path-only.

- **Si PRESENT.** game3.js:13470 (index.html:84920) function drawHpBarSprite(rec, bar, recTicks = 0, recTotal = 0, tintCss57 = null) {
- **So PRESENT.** game3.js:20263 (index.html:91713) same landed-strike impacts as row 55; m5LandedStrikeRows records row 57 beside them
- **To PRESENT.** game3.js:20238 (index.html:91688) m4Touch(57, c); m4Touch(58, { kind: m.kind, force: Math.min(1, 0.3 + 0.2 * m._q2HitStreak), hits: m._q2HitStreak });
- **Sm PARTIAL.** game3.js:2196 scent class is computed or stored but this line does not apply it to a color
- **Ta PARTIAL.** game3.js:2194 a shape word or frame is named but not shown changing a drawn measure
- **Ti PARTIAL.** game3.js:13532 a clock or timestamp is read but does not by itself change a drawn or heard output

### Row 58 — F-GAME-96 struck monster recoils — NOT

ledger FULLY PRESENT. code-path-only.

- **Si PRESENT.** game3.js:13418 (index.html:84868) const cv = document.createElement("canvas");
- **So PRESENT.** game3.js:20264 (index.html:91714) the A3 recoil impactSound is the struck-monster sound, immediately before m5LandedStrikeRows
- **To PRESENT.** game3.js:20238 (index.html:91688) m4Touch(57, c); m4Touch(58, { kind: m.kind, force: Math.min(1, 0.3 + 0.2 * m._q2HitStreak), hits: m._q2HitStreak });
- **Sm PRESENT.** game3.js:13407 (index.html:84857) return scentHaloK(ROW58_HALO_TIER, distBlocks);
- **Ta PRESENT.** game3.js:13412 (index.html:84862) const fill = frame ? Math.max(0, Math.min(1, Number(frame.fill) || 0)) : 0;
- **Ti ABSENT.** no gameplay-reachable time carrier for this row

### Row 59 — F-GAME-97 threat presentation (first form) — NOT

ledger FULLY PRESENT. code-path-only.

- **Si PRESENT.** game3.js:13340 (index.html:84790) const cv = document.createElement("canvas");
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To PRESENT.** game3.js:20731 (index.html:92181) if (!m4FirstContactIds.has(author.id)) { m4FirstContactIds.add(author.id); m4Touch(59, c); m4Touch(125, c); }
- **Sm PRESENT.** game3.js:13329 (index.html:84779) return scentHaloK(ROW59_HALO_TIER, distBlocks);
- **Ta PRESENT.** game3.js:13334 (index.html:84784) const fill = frame ? Math.max(0, Math.min(1, Number(frame.fill) || 0)) : 0;
- **Ti ABSENT.** no gameplay-reachable time carrier for this row

### Row 60 — Modularization step 1 — NOT

ledger FULLY PRESENT. code-path-only.

- **Si PRESENT.** game3.js:16552 (index.html:88002) const g = document.createElement("div");
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To ABSENT.** no gameplay-reachable impact, rumble, or row touch call
- **Sm PRESENT.** game3.js:16562 (index.html:88012) const acc = scentUiAccent(frame.scentClass);
- **Ta PRESENT.** game3.js:16564 (index.html:88014) fillEl.style.height = `${Math.round(frame.fill * 100)}%`;
- **Ti ABSENT.** no gameplay-reachable time carrier for this row

### Row 61 — F-GAME-98 license-key dialog — NOT

ledger FULLY PRESENT. code-path-only.

- **Si PRESENT.** game3.js:9563 (index.html:81013) g = document.createElement("div");
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To PRESENT.** game3.js:9627 (index.html:81077) m4Touch(61, {}); // M4 (EE 2869): row 61 — the key taken in hand, on the same answer
- **Sm PRESENT.** game3.js:9576 (index.html:81026) const acc = scentUiAccent(frame.scentClass);
- **Ta PRESENT.** game3.js:9572 (index.html:81022) g.style.cssText = "position:relative;width:40px;height:46px;margin:8px 0 2px 2px;clip-path:polygon(50% 0,100% 25%,100% 75%,50% 100%,0 75%,0 25%);";
- **Ti ABSENT.** no gameplay-reachable time carrier for this row

### Row 62 — Door-harness fix — FULLY PRESENT

ledger NOT. code-path-only.

- **Si PRESENT.** game3.js:16794 row62DrawPlaqueGlyph draws the arch on the door plaque; row62StepDoorCheck (game3.js:16862) calls ba1DrawDoorPlaque from animate (game3.js:28331)
- **So PRESENT.** game3.js:16781 playRow62Voice(kit, "so") plays impactSound M8/A10 or A9 when doorStep fires the check
- **To PRESENT.** game3.js:16780 playRow62Voice(kit, "to") plays a wood A4 impact on the same check
- **Sm PRESENT.** game3.js:16802 the arch fill uses scentUiAccent(frame.scentClass); the flash ring at game3.js:16828 does the same
- **Ta PRESENT.** game3.js:16810 the arch fill height is frame.fill; NOTCH and SPLIT change the glyph (game3.js:16815)
- **Ti PRESENT.** game3.js:16819 the freshness bar width is 1-time.phase and ages from row62StepDoorCheck on animate

### Row 63 — F-GAME-105 dance emote — NOT

ledger NOT. code-path-only.

- **Si ABSENT.** no draw, DOM, or mesh write in a gameplay-reachable function of this row
- **So PRESENT.** game3.js:983 (index.html:72433) if (m5DanceWas && !dancing) m5Seam(63, "giver", ["joi", "complete"]);
- **To ABSENT.** no gameplay-reachable impact, rumble, or row touch call
- **Sm ABSENT.** no scent class applied by a gameplay-reachable function of this row
- **Ta ABSENT.** no shape frame drawn by a gameplay-reachable function of this row
- **Ti ABSENT.** no gameplay-reachable time carrier for this row

### Row 64 — ExoSand micro-optimizations — NOT

ledger FULLY PRESENT. code-path-only.

- **Si PRESENT.** game3.js:16641 (index.html:88091) if (typeof document === "undefined" || !el.appendChild) return frame;
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To ABSENT.** no gameplay-reachable impact, rumble, or row touch call
- **Sm PRESENT.** game3.js:16651 (index.html:88101) const acc = scentUiAccent(desc.accent);
- **Ta PRESENT.** game3.js:16653 (index.html:88103) fillEl.style.height = `${Math.round(frame.fill * 100)}%`;
- **Ti PRESENT.** game3.js:2614 (index.html:74064) const ageS = Math.floor((now - opened) / 1000);

### Row 65 — Procedural voxel grains — NOT

ledger FULLY PRESENT. code-path-only.

- **Si ABSENT.** no draw, DOM, or mesh write in a gameplay-reachable function of this row
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To ABSENT.** no gameplay-reachable impact, rumble, or row touch call
- **Sm ABSENT.** no scent class applied by a gameplay-reachable function of this row
- **Ta ABSENT.** no shape frame drawn by a gameplay-reachable function of this row
- **Ti PRESENT.** game3.js:8564 (index.html:80014) const fresh = xsGrainRealm !== realm;

### Row 66 — Atmosphere stack (lighting/water/wind) — NOT

ledger FULLY PRESENT. code-path-only.

- **Si PRESENT.** game3.js:28610 (index.html:100060) wm.material.opacity = op;
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To PRESENT.** game3.js:18046 (index.html:89496) m4Touch(66, {}); m4Touch(102, {}); // M4 (EE 2869): rows 66/102 — the river-entry edge: the fox meets water (M9), once per entry
- **Sm ABSENT.** no scent class applied by a gameplay-reachable function of this row
- **Ta PARTIAL.** game3.js:1673 a shape word or frame is named but not shown changing a drawn measure
- **Ti PRESENT.** game3.js:28606 (index.html:100056) const op = 0.60 + 0.05 * Math.sin(t * 1.7);

### Row 67 — Historic variants (menu, first form) — NOT

ledger NOT. code-path-only.

- **Si ABSENT.** no draw, DOM, or mesh write in a gameplay-reachable function of this row
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To PRESENT.** game3.js:26159 (index.html:97609) m4bTouch(67, {}); // M4b (EE 2876): rows 67/70/72 — the contact leg rides this same listener as its own impactSound call
- **Sm ABSENT.** no scent class applied by a gameplay-reachable function of this row
- **Ta ABSENT.** no shape frame drawn by a gameplay-reachable function of this row
- **Ti ABSENT.** no gameplay-reachable time carrier for this row

### Row 68 — Telemetry client emitter — NOT

ledger NOT. code-path-only.

- **Si ABSENT.** no draw, DOM, or mesh write in a gameplay-reachable function of this row
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To ABSENT.** no gameplay-reachable impact, rumble, or row touch call
- **Sm ABSENT.** no scent class applied by a gameplay-reachable function of this row
- **Ta ABSENT.** no shape frame drawn by a gameplay-reachable function of this row
- **Ti ABSENT.** no gameplay-reachable time carrier for this row

### Row 69 — F-GAME-119 mobile presentation (first form) — NOT

ledger NOT. code-path-only.

- **Si ABSENT.** no draw, DOM, or mesh write in a gameplay-reachable function of this row
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To ABSENT.** no gameplay-reachable impact, rumble, or row touch call
- **Sm ABSENT.** no scent class applied by a gameplay-reachable function of this row
- **Ta ABSENT.** no shape frame drawn by a gameplay-reachable function of this row
- **Ti ABSENT.** no gameplay-reachable time carrier for this row

### Row 70 — Historic-variants registry regeneration — NOT

ledger NOT. code-path-only.

- **Si ABSENT.** no draw, DOM, or mesh write in a gameplay-reachable function of this row
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To ABSENT.** no gameplay-reachable impact, rumble, or row touch call
- **Sm ABSENT.** no scent class applied by a gameplay-reachable function of this row
- **Ta ABSENT.** no shape frame drawn by a gameplay-reachable function of this row
- **Ti ABSENT.** no gameplay-reachable time carrier for this row

### Row 71 — name not carried in the EE 2816 gap table (pre-programme FULLY PRESENT) — NOT

ledger FULLY PRESENT. code-path-only.

- **Si ABSENT.** no draw, DOM, or mesh write in a gameplay-reachable function of this row
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To ABSENT.** no gameplay-reachable impact, rumble, or row touch call
- **Sm ABSENT.** no scent class applied by a gameplay-reachable function of this row
- **Ta ABSENT.** no shape frame drawn by a gameplay-reachable function of this row
- **Ti ABSENT.** no gameplay-reachable time carrier for this row

### Row 72 — Variants trim to 2 anchors — NOT

ledger NOT. code-path-only.

- **Si ABSENT.** no draw, DOM, or mesh write in a gameplay-reachable function of this row
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To ABSENT.** no gameplay-reachable impact, rumble, or row touch call
- **Sm ABSENT.** no scent class applied by a gameplay-reachable function of this row
- **Ta ABSENT.** no shape frame drawn by a gameplay-reachable function of this row
- **Ti ABSENT.** no gameplay-reachable time carrier for this row

### Row 73 — name not carried in the EE 2816 gap table (pre-programme FULLY PRESENT) — NOT

ledger FULLY PRESENT. code-path-only.

- **Si ABSENT.** no draw, DOM, or mesh write in a gameplay-reachable function of this row
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To ABSENT.** no gameplay-reachable impact, rumble, or row touch call
- **Sm ABSENT.** no scent class applied by a gameplay-reachable function of this row
- **Ta ABSENT.** no shape frame drawn by a gameplay-reachable function of this row
- **Ti ABSENT.** no gameplay-reachable time carrier for this row

### Row 74 — F-GAME-120 rift crosses from its own cell — NOT

ledger FULLY PRESENT. code-path-only.

- **Si PRESENT.** game3.js:21645 (index.html:93095) const glyph = new THREE.Mesh(
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To PRESENT.** game3.js:21657 (index.html:93107) if (state.transit && state.transit.crossed) { m4Touch(74, { surface: landingSurfaceMaterial() }); m4Touch(119, { surface: landingSurfaceMaterial() }); row74Rend
- **Sm PARTIAL.** game3.js:2667 scent class is computed or stored but this line does not apply it to a color
- **Ta PRESENT.** game3.js:21643 (index.html:93093) if (!(frame.fill > 0)) return frame;
- **Ti ABSENT.** no gameplay-reachable time carrier for this row

### Row 75 — F-GAME-119 landscape + viewport grid — NOT

ledger NOT. code-path-only.

- **Si ABSENT.** no draw, DOM, or mesh write in a gameplay-reachable function of this row
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To ABSENT.** no gameplay-reachable impact, rumble, or row touch call
- **Sm ABSENT.** no scent class applied by a gameplay-reachable function of this row
- **Ta ABSENT.** no shape frame drawn by a gameplay-reachable function of this row
- **Ti ABSENT.** no gameplay-reachable time carrier for this row

### Row 76 — name not carried in the EE 2816 gap table (pre-programme FULLY PRESENT) — NOT

ledger FULLY PRESENT. code-path-only.

- **Si ABSENT.** no draw, DOM, or mesh write in a gameplay-reachable function of this row
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To ABSENT.** no gameplay-reachable impact, rumble, or row touch call
- **Sm ABSENT.** no scent class applied by a gameplay-reachable function of this row
- **Ta ABSENT.** no shape frame drawn by a gameplay-reachable function of this row
- **Ti ABSENT.** no gameplay-reachable time carrier for this row

### Row 77 — F-GAME-114 guardian never enters the wall — NOT

ledger NOT. code-path-only.

- **Si ABSENT.** no draw, DOM, or mesh write in a gameplay-reachable function of this row
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To ABSENT.** no gameplay-reachable impact, rumble, or row touch call
- **Sm ABSENT.** no scent class applied by a gameplay-reachable function of this row
- **Ta ABSENT.** no shape frame drawn by a gameplay-reachable function of this row
- **Ti ABSENT.** no gameplay-reachable time carrier for this row

### Row 78 — name not carried in the EE 2816 gap table (pre-programme FULLY PRESENT) — NOT

ledger FULLY PRESENT. code-path-only.

- **Si ABSENT.** no draw, DOM, or mesh write in a gameplay-reachable function of this row
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To ABSENT.** no gameplay-reachable impact, rumble, or row touch call
- **Sm ABSENT.** no scent class applied by a gameplay-reachable function of this row
- **Ta ABSENT.** no shape frame drawn by a gameplay-reachable function of this row
- **Ti ABSENT.** no gameplay-reachable time carrier for this row

### Row 79 — Prince ear-flick trigger wiring — NOT

ledger FULLY PRESENT. code-path-only.

- **Si PRESENT.** game3.js:15336 (index.html:86786) glyph = new THREE.Mesh(
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To PRESENT.** game3.js:15367 (index.html:86817) if (snd && snd !== u.princeSoundSeen) { u.princeSoundSeen = snd; u.princeEarFlickAt = princeEarFlickAt(snd); m4Touch(79, { kind: "prince" }); } // M4 (EE 2869):
- **Sm PARTIAL.** game3.js:2737 scent class is computed or stored but this line does not apply it to a color
- **Ta PARTIAL.** game3.js:2744 a shape word or frame is named but not shown changing a drawn measure
- **Ti ABSENT.** no gameplay-reachable time carrier for this row

### Row 80 — name not carried in the EE 2816 gap table (pre-programme FULLY PRESENT) — NOT

ledger FULLY PRESENT. code-path-only.

- **Si ABSENT.** no draw, DOM, or mesh write in a gameplay-reachable function of this row
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To ABSENT.** no gameplay-reachable impact, rumble, or row touch call
- **Sm ABSENT.** no scent class applied by a gameplay-reachable function of this row
- **Ta ABSENT.** no shape frame drawn by a gameplay-reachable function of this row
- **Ti ABSENT.** no gameplay-reachable time carrier for this row

### Row 81 — name not carried in the EE 2816 gap table (pre-programme FULLY PRESENT) — NOT

ledger FULLY PRESENT. code-path-only.

- **Si ABSENT.** no draw, DOM, or mesh write in a gameplay-reachable function of this row
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To ABSENT.** no gameplay-reachable impact, rumble, or row touch call
- **Sm ABSENT.** no scent class applied by a gameplay-reachable function of this row
- **Ta ABSENT.** no shape frame drawn by a gameplay-reachable function of this row
- **Ti ABSENT.** no gameplay-reachable time carrier for this row

### Row 82 — Snapshot / persistence engine — NOT

ledger FULLY PRESENT. code-path-only.

- **Si PRESENT.** game3.js:9063 (index.html:80513) const el = document.createElement("div");
- **So PRESENT.** game3.js:9099 (index.html:80549) m5Seam(82, "ui", "save"); // M5 (EE 2869) row 82: the snapshot act sounds at each snapshot write
- **To PRESENT.** game3.js:9097 (index.html:80547) m4Touch(82, {}); // M4 (EE 2869): row 82 — the snapshot taken
- **Sm PRESENT.** game3.js:9084 (index.html:80534) const accent = typeof scentUiAccent === "function" ? scentUiAccent(frame.scentClass) : null;
- **Ta PRESENT.** game3.js:9075 (index.html:80525) gl.style.width = "11px"; gl.style.height = "11px";
- **Ti PARTIAL.** game3.js:9087 a clock or timestamp is read but does not by itself change a drawn or heard output

### Row 83 — F-GAME-121 Bouncer chirp retune — NOT

ledger FULLY PRESENT. play-verified touch (m4Rows['83'] = 5) and spring sound (bouncerSprings stat appeared) during the walk.

- **Si PRESENT.** game3.js:15614 (index.html:87064) const cv = document.createElement("canvas");
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To PRESENT.** game3.js:15780 (index.html:87230) m4Touch(83, { kind: "bouncer" }); // M4 (EE 2869): row 83 — the chirp's spring contact, metal through the kind resolver
- **Sm PRESENT.** game3.js:15605 (index.html:87055) return scentHaloK(ROW83_FLASH_TIER, distBlocks) * f * f;
- **Ta PRESENT.** game3.js:15608 (index.html:87058) const fill = frame ? Math.max(0, Math.min(1, Number(frame.fill) || 0)) : 0;
- **Ti ABSENT.** no gameplay-reachable time carrier for this row

### Row 84 — F-GAME-122 the Bouncer can be attacked — NOT

ledger FULLY PRESENT. code-path-only.

- **Si PRESENT.** game3.js:15662 (index.html:87112) const cv = document.createElement("canvas");
- **So PRESENT.** game3.js:20263 (index.html:91713) a Bouncer takes the same landed-strike impacts; m5LandedStrikeRows adds row 84 when kind is bouncer
- **To ABSENT.** no gameplay-reachable impact, rumble, or row touch call
- **Sm PRESENT.** game3.js:1074 (index.html:72524) return scentHaloK(ROW84_FLASH_TIER, distBlocks) * f * f;
- **Ta PARTIAL.** game3.js:1994 a shape word or frame is named but not shown changing a drawn measure
- **Ti PARTIAL.** game3.js:975 a clock or timestamp is read but does not by itself change a drawn or heard output

### Row 85 — F-GAME-123 mouse auto-capture (first form) — NOT

ledger FULLY PRESENT. play-verified touch (m4Rows['85'] = 1 on the splash/world click).

- **Si PRESENT.** game3.js:26397 (index.html:97847) g = document.createElement("div");
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To PRESENT.** game3.js:26450 (index.html:97900) if (cause === "auto") { m4Touch(85, {}); m4Touch(126, {});
- **Sm PRESENT.** game3.js:26416 (index.html:97866) const acc = scentUiAccent(frame.scentClass);
- **Ta PRESENT.** game3.js:26418 (index.html:97868) fillEl.style.height = `${Math.round(frame.fill * 100)}%`;
- **Ti PARTIAL.** game3.js:26451 a clock or timestamp is read but does not by itself change a drawn or heard output

### Row 86 — F-GAME-124 Nova Heart fully heals — NOT

ledger NOT. code-path-only.

- **Si ABSENT.** no draw, DOM, or mesh write in a gameplay-reachable function of this row
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To ABSENT.** no gameplay-reachable impact, rumble, or row touch call
- **Sm ABSENT.** no scent class applied by a gameplay-reachable function of this row
- **Ta ABSENT.** no shape frame drawn by a gameplay-reachable function of this row
- **Ti ABSENT.** no gameplay-reachable time carrier for this row

### Row 87 — F-GAME-125 portals in 168 are not empty — NOT

ledger FULLY PRESENT. code-path-only.

- **Si ABSENT.** no draw, DOM, or mesh write in a gameplay-reachable function of this row
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To PRESENT.** game3.js:22096 (index.html:93546) tvTouch(87, { surface: landingSurfaceMaterial() }); tvTouch(94, { surface: landingSurfaceMaterial() }); // TRAVEL-VOCAB (EE 3272): rows 87 (the 168 portal stepp
- **Sm ABSENT.** no scent class applied by a gameplay-reachable function of this row
- **Ta ABSENT.** no shape frame drawn by a gameplay-reachable function of this row
- **Ti ABSENT.** no gameplay-reachable time carrier for this row

### Row 88 — Character audio set (F-GAME-34..39) — NOT

ledger FULLY PRESENT. code-path-only.

- **Si PRESENT.** game3.js:17795 (index.html:89245) g = document.createElement("div");
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To ABSENT.** no gameplay-reachable impact, rumble, or row touch call
- **Sm PRESENT.** game3.js:17814 (index.html:89264) const acc = scentUiAccent(frame.scentClass);
- **Ta PRESENT.** game3.js:17816 (index.html:89266) fillEl.style.height = `${Math.round(frame.fill * 100)}%`;
- **Ti PRESENT.** game3.js:18027 (index.html:89477) if (Math.sin(prevPhase) > 0 && Math.sin(state.bobPhase) <= 0) { sfx.step(); humNoteFoxAction(); if (typeof row88StepFire === "function") row88StepFire(performan

### Row 89 — Token economy core — NOT

ledger FULLY PRESENT. code-path-only.

- **Si ABSENT.** no draw, DOM, or mesh write in a gameplay-reachable function of this row
- **So PRESENT.** game3.js:18092 (index.html:89542) if (prize.won) m5Seam(89, "ui", "accept"); // M5 (EE 2869) row 89: the draw's award is a seating - the key's ring, at the award
- **To PRESENT.** game3.js:18093 (index.html:89543) if (prize.won && prize.credits > 0) m4bTouch(89, {}); // M4b (EE 2876): row 89 — the draw's prize claimed, beside the shipped fanfare
- **Sm ABSENT.** no scent class applied by a gameplay-reachable function of this row
- **Ta ABSENT.** no shape frame drawn by a gameplay-reachable function of this row
- **Ti ABSENT.** no gameplay-reachable time carrier for this row

### Row 90 — Nova Wiki player surface — NOT

ledger NOT. code-path-only.

- **Si ABSENT.** no draw, DOM, or mesh write in a gameplay-reachable function of this row
- **So PRESENT.** game3.js:27251 (index.html:98701) case "wiki": m5Seam(90, "ui", "open"); window.open(WIKI_URL, "_blank", "noopener"); break; // M5 (EE 2869) row 90: the wiki surface opens in the Q3 panel voice,
- **To ABSENT.** no gameplay-reachable impact, rumble, or row touch call
- **Sm ABSENT.** no scent class applied by a gameplay-reachable function of this row
- **Ta ABSENT.** no shape frame drawn by a gameplay-reachable function of this row
- **Ti ABSENT.** no gameplay-reachable time carrier for this row

### Row 91 — Giveaway channel — NOT

ledger NOT. code-path-only.

- **Si ABSENT.** no giveaway symbol in the shipped game (game3.js, world.js, economy.js, index.html). builds/demo369/test3.mjs asserts the game source does not contain the word giveaway. Gift keys (NFG-) are the economy, not this row
- **So ABSENT.** no giveaway symbol in the shipped game (game3.js, world.js, economy.js, index.html). builds/demo369/test3.mjs asserts the game source does not contain the word giveaway. Gift keys (NFG-) are the economy, not this row
- **To ABSENT.** no giveaway symbol in the shipped game (game3.js, world.js, economy.js, index.html). builds/demo369/test3.mjs asserts the game source does not contain the word giveaway. Gift keys (NFG-) are the economy, not this row
- **Sm ABSENT.** no giveaway symbol in the shipped game (game3.js, world.js, economy.js, index.html). builds/demo369/test3.mjs asserts the game source does not contain the word giveaway. Gift keys (NFG-) are the economy, not this row
- **Ta ABSENT.** no giveaway symbol in the shipped game (game3.js, world.js, economy.js, index.html). builds/demo369/test3.mjs asserts the game source does not contain the word giveaway. Gift keys (NFG-) are the economy, not this row
- **Ti ABSENT.** no giveaway symbol in the shipped game (game3.js, world.js, economy.js, index.html). builds/demo369/test3.mjs asserts the game source does not contain the word giveaway. Gift keys (NFG-) are the economy, not this row

### Row 92 — Auto-attack preference — NOT

ledger NOT. code-path-only.

- **Si PRESENT.** game3.js:19442 (index.html:90892) g = document.createElement("div");
- **So PRESENT.** game3.js:26221 (index.html:97671) m5Seam(92, "ui", "press"); // M5 (EE 2869) row 92: the preference's toggle ticks, on its answer (the setting has flipped)
- **To PRESENT.** game3.js:20239 (index.html:91689) if (auto) { m4Touch(92, c); if (typeof row92SwingFire === "function") row92SwingFire(m, performance.now()); }
- **Sm PRESENT.** game3.js:19461 (index.html:90911) const acc = scentUiAccent(frame.scentClass);
- **Ta PRESENT.** game3.js:19463 (index.html:90913) fillEl.style.height = `${Math.round(frame.fill * 100)}%`;
- **Ti PARTIAL.** game3.js:20239 a clock or timestamp is read but does not by itself change a drawn or heard output

### Row 93 — True proximity auto-attack — NOT

ledger NOT. code-path-only.

- **Si PRESENT.** game3.js:19518 (index.html:90968) g = document.createElement("div");
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To ABSENT.** no gameplay-reachable impact, rumble, or row touch call
- **Sm PRESENT.** game3.js:19537 (index.html:90987) const acc = scentUiAccent(frame.scentClass);
- **Ta PRESENT.** game3.js:19539 (index.html:90989) fillEl.style.height = `${Math.round(frame.fill * 100)}%`;
- **Ti ABSENT.** no gameplay-reachable time carrier for this row

### Row 94 — Portal live-view — NOT

ledger FULLY PRESENT. code-path-only.

- **Si ABSENT.** no draw, DOM, or mesh write in a gameplay-reachable function of this row
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To PRESENT.** game3.js:22096 (index.html:93546) tvTouch(87, { surface: landingSurfaceMaterial() }); tvTouch(94, { surface: landingSurfaceMaterial() }); // TRAVEL-VOCAB (EE 3272): rows 87 (the 168 portal stepp
- **Sm ABSENT.** no scent class applied by a gameplay-reachable function of this row
- **Ta ABSENT.** no shape frame drawn by a gameplay-reachable function of this row
- **Ti ABSENT.** no gameplay-reachable time carrier for this row

### Row 95 — Death-band mechanism fix — NOT

ledger NOT. code-path-only.

- **Si PRESENT.** game3.js:13493 drawHpBarSprite paints one segment per recovery tick under the HP row; syncHpBarSprite runs from syncMonsterMeshes (game3.js:15853) inside animate (game3.js:28346)
- **So PRESENT.** game3.js:15859 sfx.recoveryReady() fires when the recovery window closes, from syncMonsterMeshes
- **To ABSENT.** game3.js:437 M4_ROWS[95].seam is null; no impact or rumble is tied to the recovery window or to deathBandTicks
- **Sm ABSENT.** game3.js:13282 RECOVERY_SEGMENT_COLOR is the fixed hex #ffe9a8, not a scent class
- **Ta PARTIAL.** game3.js:13507 the segment count changes with ticks, but it is a countdown bar, not a shape-family frame (no FILL/SHRINK/SPLIT verb is drawn)
- **Ti PRESENT.** game3.js:13285 recoveryTicksFor counts the window down on sub.tickCount, and drawHpBarSprite empties segments as it falls. deathBandTicks is not this reader (game3.js:13279)

### Row 96 — The Scatter — Small One dodge — NOT

ledger FULLY PRESENT. code-path-only.

- **Si PRESENT.** game3.js:15709 (index.html:87159) const cv = document.createElement("canvas");
- **So PRESENT.** game3.js:20245 (index.html:91695) m5Seam(96, "ui", "dodge"); // M5 (EE 2869) row 96: the dodge is heard as the Small One's act, not as silence where a hit was expected
- **To PRESENT.** game3.js:20247 (index.html:91697) m4Touch(96, { kind: m.kind }); // M4 (EE 2869): the Scatter's dodge contact — the Small One's own material
- **Sm PRESENT.** game3.js:1145 (index.html:72595) return scentHaloK(ROW96_FLASH_TIER, distBlocks) * f * f;
- **Ta ABSENT.** no shape frame drawn by a gameplay-reachable function of this row
- **Ti PARTIAL.** game3.js:20246 a clock or timestamp is read but does not by itself change a drawn or heard output

### Row 97 — F-GAME-127 enemies walk, never teleport — NOT

ledger NOT. code-path-only.

- **Si ABSENT.** no draw, DOM, or mesh write in a gameplay-reachable function of this row
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To ABSENT.** no gameplay-reachable impact, rumble, or row touch call
- **Sm ABSENT.** no scent class applied by a gameplay-reachable function of this row
- **Ta ABSENT.** no shape frame drawn by a gameplay-reachable function of this row
- **Ti ABSENT.** no gameplay-reachable time carrier for this row

### Row 98 — F-GAME-128 galaxies move slowly — NOT

ledger NOT. code-path-only.

- **Si ABSENT.** no draw, DOM, or mesh write in a gameplay-reachable function of this row
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To PRESENT.** game3.js:7506 (index.html:78956) const r = kit.impactSound(mat, spec.action, spec.force);
- **Sm ABSENT.** no scent class applied by a gameplay-reachable function of this row
- **Ta ABSENT.** no shape frame drawn by a gameplay-reachable function of this row
- **Ti ABSENT.** no gameplay-reachable time carrier for this row

### Row 99 — F-GAME-129 text density cut — NOT

ledger NOT. code-path-only.

- **Si ABSENT.** no draw, DOM, or mesh write in a gameplay-reachable function of this row
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To ABSENT.** no gameplay-reachable impact, rumble, or row touch call
- **Sm ABSENT.** no scent class applied by a gameplay-reachable function of this row
- **Ta ABSENT.** no shape frame drawn by a gameplay-reachable function of this row
- **Ti ABSENT.** no gameplay-reachable time carrier for this row

### Row 100 — F-GAME-130 mobile panels behind menus — NOT

ledger NOT. code-path-only.

- **Si PRESENT.** game3.js:19597 (index.html:91047) g = document.createElement("div");
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To PRESENT.** game3.js:3313 (index.html:74763) site: "btn-moremenu more-menu fold: the fold handler fires row100FoldFire at its own fold, beside its shipped uiSound and m4Touch(100); drawn by row100StepFold 
- **Sm PRESENT.** game3.js:19616 (index.html:91066) const acc = scentUiAccent(frame.scentClass);
- **Ta PRESENT.** game3.js:19618 (index.html:91068) fillEl.style.height = `${Math.round(frame.fill * 100)}%`;
- **Ti ABSENT.** no gameplay-reachable time carrier for this row

### Row 101 — Graphics #1 — realm palettes — NOT

ledger NOT. play-verified sight (paletteNow applied nova, fog set, before any debug call).

- **Si PRESENT.** game3.js:12287 applyRealmPalette sets background, fog, lights, chunk tint, and sky on realm entry
- **So ABSENT.** applyRealmPalette plays no sound; no row101 sound call exists
- **To ABSENT.** game3.js:413 M4_ROWS[101].seam is null and no later touch call names row 101
- **Sm ABSENT.** the palette colors are the sight leg; no SCENT_CLASSES lookup is applied at the palette change
- **Ta ABSENT.** no shape frame is resolved for the palette
- **Ti PARTIAL.** game3.js:12289 l6SyncPhase() runs inside applyRealmPalette, but that clock belongs to the lighting phase, not to a palette-owned timer

### Row 102 — Graphics #2 — atmosphere stack +1 — NOT

ledger FULLY PRESENT. code-path-only.

- **Si PRESENT.** game3.js:28610 (index.html:100060) wm.material.opacity = op;
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To PRESENT.** game3.js:18046 (index.html:89496) m4Touch(66, {}); m4Touch(102, {}); // M4 (EE 2869): rows 66/102 — the river-entry edge: the fox meets water (M9), once per entry
- **Sm ABSENT.** no scent class applied by a gameplay-reachable function of this row
- **Ta PARTIAL.** game3.js:1722 a shape word or frame is named but not shown changing a drawn measure
- **Ti PRESENT.** game3.js:28606 (index.html:100056) const op = 0.60 + 0.05 * Math.sin(t * 1.7);

### Row 103 — Graphics #3 — the sky & galaxies — NOT

ledger NOT. code-path-only.

- **Si PRESENT.** game3.js:12464 (index.html:83914) glow.scale.set(d / glow.geometry.parameters.width, d / glow.geometry.parameters.height, 1);
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To PRESENT.** game3.js:7608 (index.html:79058) const r = kit.impactSound(mat, spec.action, spec.force);
- **Sm ABSENT.** no scent class applied by a gameplay-reachable function of this row
- **Ta ABSENT.** no shape frame drawn by a gameplay-reachable function of this row
- **Ti PRESENT.** game3.js:7590 (index.html:79040) site: "the sky presentation in refreshSkyForRealm (a new realm's sky re-projected: To) and in stepPhase (the phased sky re-derived at the EE rollover: So): row1

### Row 104 — Graphics #4 — ExoSand presence — NOT

ledger NOT. code-path-only.

- **Si PRESENT.** game3.js:8656 (index.html:80106) g = document.createElement("div");
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To PRESENT.** game3.js:7724 (index.html:79174) const r = kit.impactSound(mat, spec.action, spec.force);
- **Sm PRESENT.** game3.js:8676 (index.html:80126) const acc = cls && typeof scentUiAccent === "function" ? scentUiAccent(cls) : null;
- **Ta PRESENT.** game3.js:8678 (index.html:80128) fillEl.style.height = `${Math.round(frame.fill * 100)}%`;
- **Ti PARTIAL.** game3.js:8682 a clock or timestamp is read but does not by itself change a drawn or heard output

### Row 105 — Graphics #5 — ExoSand melt — NOT

ledger FULLY PRESENT. code-path-only.

- **Si ABSENT.** no draw, DOM, or mesh write in a gameplay-reachable function of this row
- **So PRESENT.** game3.js:677 (index.html:72127) function playMeltVoice(kit, stage, info) {
- **To ABSENT.** no gameplay-reachable impact, rumble, or row touch call
- **Sm ABSENT.** no scent class applied by a gameplay-reachable function of this row
- **Ta ABSENT.** no shape frame drawn by a gameplay-reachable function of this row
- **Ti ABSENT.** no gameplay-reachable time carrier for this row

### Row 106 — F-GAME-131 phone screen busyness fix — NOT

ledger NOT. code-path-only.

- **Si PRESENT.** game3.js:19684 (index.html:91134) g = document.createElement("div");
- **So PRESENT.** game3.js:27332 (index.html:98782) sfx.travelSound("recall"); // Q3 (EE 2482): the home whoosh (V5) — a return, nothing crossed; the refused recalls above stay silent
- **To PRESENT.** game3.js:3395 (index.html:74845) site: "tBtn touch row: the touch handlers fire row106TouchFire at their own press, beside the shipped m4bTouch(106); drawn by row106StepTouch beside row100StepF
- **Sm PRESENT.** game3.js:19703 (index.html:91153) const acc = scentUiAccent(frame.scentClass);
- **Ta PRESENT.** game3.js:19705 (index.html:91155) fillEl.style.height = `${Math.round(frame.fill * 100)}%`;
- **Ti PARTIAL.** game3.js:27764 a clock or timestamp is read but does not by itself change a drawn or heard output

### Row 107 — F-GAME-132 drag re-captures — NOT

ledger NOT. code-path-only.

- **Si ABSENT.** no draw, DOM, or mesh write in a gameplay-reachable function of this row
- **So PARTIAL.** game3.js:26559 m5Seam(107, "own") only records the row; it plays no sound
- **To PRESENT.** game3.js:26454 (index.html:97904) else if (cause === "drag") m4Touch(107, {});
- **Sm ABSENT.** no scent class applied by a gameplay-reachable function of this row
- **Ta ABSENT.** no shape frame drawn by a gameplay-reachable function of this row
- **Ti ABSENT.** no gameplay-reachable time carrier for this row

### Row 108 — Coin/credit audio + collection identity — NOT

ledger FULLY PRESENT. code-path-only.

- **Si ABSENT.** no draw, DOM, or mesh write in a gameplay-reachable function of this row
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To ABSENT.** no gameplay-reachable impact, rumble, or row touch call
- **Sm ABSENT.** no scent class applied by a gameplay-reachable function of this row
- **Ta ABSENT.** no shape frame drawn by a gameplay-reachable function of this row
- **Ti ABSENT.** no gameplay-reachable time carrier for this row

### Row 109 — F-key map + action buttons + quick recall — FULLY PRESENT

ledger NOT. code-path-only.

- **Si PRESENT.** game3.js:27403 (index.html:98853) if (!wrap || !wrap.appendChild) return frame;
- **So PRESENT.** game3.js:27332 (index.html:98782) sfx.travelSound("recall"); // Q3 (EE 2482): the home whoosh (V5) — a return, nothing crossed; the refused recalls above stay silent
- **To PRESENT.** game3.js:27498 (index.html:98948) m4bTouch(109, { recall: entry.t === "recall" }); // M4b (EE 2876): row 109 — the hand on an action button (metal for the recall key)
- **Sm PRESENT.** game3.js:27414 (index.html:98864) const acc = typeof candLegsSm === "function" && typeof scentUiAccent === "function" ? scentUiAccent(candLegsSm(109, CANDLEGS1_RECALL_CLASS)) : null;
- **Ta PRESENT.** game3.js:27416 (index.html:98866) fillEl.style.height = `${Math.round(frame.fill * 100)}%`;
- **Ti PRESENT.** game3.js:7811 (index.html:79261) const ageS = Math.floor((now - opened) / 1000);

### Row 110 — F-GAME-133 context-sensitive mouse capture — NOT

ledger NOT. code-path-only.

- **Si ABSENT.** no draw, DOM, or mesh write in a gameplay-reachable function of this row
- **So PARTIAL.** game3.js:26559 m5Seam(110, "own") only records the row; it plays no sound
- **To PRESENT.** game3.js:26453 (index.html:97903) else if (cause === "intent") m4Touch(110, {});
- **Sm ABSENT.** no scent class applied by a gameplay-reachable function of this row
- **Ta ABSENT.** no shape frame drawn by a gameplay-reachable function of this row
- **Ti ABSENT.** no gameplay-reachable time carrier for this row

### Row 111 — F-GAME-134 click to place blocks — NOT

ledger FULLY PRESENT. code-path-only.

- **Si PRESENT.** game3.js:20781 (index.html:92231) const mesh = new THREE.Mesh(new THREE.BoxGeometry(1.04, 1.04, 1.04),
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To PRESENT.** game3.js:20850 (index.html:92300) sfx.impactSound(blockMaterialOf(block), "A4", 0.5); // Q2 (EE 2469): the placement thock — successful placement only, the placed block's material
- **Sm PARTIAL.** game3.js:20779 scent class is computed or stored but this line does not apply it to a color
- **Ta ABSENT.** no shape frame drawn by a gameplay-reachable function of this row
- **Ti PARTIAL.** game3.js:20785 a clock or timestamp is read but does not by itself change a drawn or heard output

### Row 112 — F-GAME-135 falling damage — NOT

ledger NOT. code-path-only.

- **Si PRESENT.** game3.js:19772 (index.html:91222) g = document.createElement("div");
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To ABSENT.** no gameplay-reachable impact, rumble, or row touch call
- **Sm PRESENT.** game3.js:19791 (index.html:91241) const acc = scentUiAccent(frame.scentClass);
- **Ta PRESENT.** game3.js:19793 (index.html:91243) fillEl.style.height = `${Math.round(frame.fill * 100)}%`;
- **Ti PARTIAL.** game3.js:18006 a clock or timestamp is read but does not by itself change a drawn or heard output

### Row 113 — F-GAME-136+137 Sliders first crossing + infinite world — NOT

ledger NOT. code-path-only.

- **Si PRESENT.** game3.js:19861 (index.html:91311) g = document.createElement("div");
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To PRESENT.** game3.js:3551 (index.html:75001) site: "the sliders crossing in slidersPullCross: row113CrossFire fires on the line after the shipped m4Touch(113) landing-contact line, beside the land thump, t
- **Sm PRESENT.** game3.js:19880 (index.html:91330) const acc = scentUiAccent(frame.scentClass);
- **Ta PRESENT.** game3.js:19882 (index.html:91332) fillEl.style.height = `${Math.round(frame.fill * 100)}%`;
- **Ti PARTIAL.** game3.js:19107 a clock or timestamp is read but does not by itself change a drawn or heard output

### Row 114 — F-GAME-138 text 40% larger — NOT

ledger NOT. code-path-only.

- **Si ABSENT.** no draw, DOM, or mesh write in a gameplay-reachable function of this row
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To ABSENT.** no gameplay-reachable impact, rumble, or row touch call
- **Sm ABSENT.** no scent class applied by a gameplay-reachable function of this row
- **Ta ABSENT.** no shape frame drawn by a gameplay-reachable function of this row
- **Ti ABSENT.** no gameplay-reachable time carrier for this row

### Row 115 — F-GAME-139 board panel not busy — NOT

ledger NOT. code-path-only.

- **Si ABSENT.** no draw, DOM, or mesh write in a gameplay-reachable function of this row
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To PRESENT.** game3.js:24439 (index.html:95889) m4Touch(115, {}); // M4 (EE 2869): row 115 — the hand on the board panel
- **Sm ABSENT.** no scent class applied by a gameplay-reachable function of this row
- **Ta ABSENT.** no shape frame drawn by a gameplay-reachable function of this row
- **Ti ABSENT.** no gameplay-reachable time carrier for this row

### Row 116 — F-GAME-140 menu row not busy — NOT

ledger NOT. code-path-only.

- **Si ABSENT.** no draw, DOM, or mesh write in a gameplay-reachable function of this row
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To PRESENT.** game3.js:25395 (index.html:96845) m4Touch(116, {}); // M4 (EE 2869): row 116 — the hand on the menu rows
- **Sm ABSENT.** no scent class applied by a gameplay-reachable function of this row
- **Ta ABSENT.** no shape frame drawn by a gameplay-reachable function of this row
- **Ti ABSENT.** no gameplay-reachable time carrier for this row

### Row 117 — F-GAME-141 EE pill never covered — NOT

ledger NOT. code-path-only.

- **Si ABSENT.** no draw, DOM, or mesh write in a gameplay-reachable function of this row
- **So PRESENT.** game3.js:27911 (index.html:99361) m5Seam(117, "ui", "preview", { value: q4pill && q4pill.pulse ? 0.8 : 0.4 }); // M5 (EE 2869) row 117 (display leg ONLY): the pill is shown with its held tone; n
- **To ABSENT.** no gameplay-reachable impact, rumble, or row touch call
- **Sm ABSENT.** no scent class applied by a gameplay-reachable function of this row
- **Ta ABSENT.** no shape frame drawn by a gameplay-reachable function of this row
- **Ti ABSENT.** no gameplay-reachable time carrier for this row

### Row 118 — F-GAME-142 stored flux speeds the melt — NOT

ledger NOT. code-path-only.

- **Si ABSENT.** no draw, DOM, or mesh write in a gameplay-reachable function of this row
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To ABSENT.** no gameplay-reachable impact, rumble, or row touch call
- **Sm ABSENT.** no scent class applied by a gameplay-reachable function of this row
- **Ta ABSENT.** no shape frame drawn by a gameplay-reachable function of this row
- **Ti ABSENT.** no gameplay-reachable time carrier for this row

### Row 119 — F-GAME-143 travel is legible — NOT

ledger NOT. code-path-only.

- **Si PRESENT.** game3.js:19948 (index.html:91398) g = document.createElement("div");
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To PRESENT.** game3.js:3632 (index.html:75082) site: "the travel landing in endTransit: row119TravelFire fires on the line after the shipped m4Touch(119) landing-contact line, beside the travel line, the tra
- **Sm PRESENT.** game3.js:19967 (index.html:91417) const acc = scentUiAccent(frame.scentClass);
- **Ta PRESENT.** game3.js:19969 (index.html:91419) fillEl.style.height = `${Math.round(frame.fill * 100)}%`;
- **Ti PARTIAL.** game3.js:21658 a clock or timestamp is read but does not by itself change a drawn or heard output

### Row 120 — F-GAME-144 music flows with events — NOT

ledger NOT. code-path-only.

- **Si ABSENT.** no draw, DOM, or mesh write in a gameplay-reachable function of this row
- **So PRESENT.** game3.js:7079 (index.html:78529) sfx.humTone(humNoteHz(humNoteStep++), { peak: 0.06, decay: Math.max(0.25, sched.noteLengthMs / 1000) });
- **To ABSENT.** no gameplay-reachable impact, rumble, or row touch call
- **Sm ABSENT.** no scent class applied by a gameplay-reachable function of this row
- **Ta ABSENT.** no shape frame drawn by a gameplay-reachable function of this row
- **Ti ABSENT.** no gameplay-reachable time carrier for this row

### Row 121 — Graphics #6 — portal frames — NOT

ledger NOT. code-path-only.

- **Si ABSENT.** no draw, DOM, or mesh write in a gameplay-reachable function of this row
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To PRESENT.** game3.js:22041 (index.html:93491) m4bTouch(121, {}); // M4b (EE 2876): row 121 — the hand on a viewport frame
- **Sm ABSENT.** no scent class applied by a gameplay-reachable function of this row
- **Ta ABSENT.** no shape frame drawn by a gameplay-reachable function of this row
- **Ti ABSENT.** no gameplay-reachable time carrier for this row

### Row 122 — Graphics #7 — the visual bar (visualbar.js) — NOT

ledger NOT. code-path-only.

- **Si ABSENT.** no draw, DOM, or mesh write in a gameplay-reachable function of this row
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To ABSENT.** no gameplay-reachable impact, rumble, or row touch call
- **Sm ABSENT.** no scent class applied by a gameplay-reachable function of this row
- **Ta ABSENT.** no shape frame drawn by a gameplay-reachable function of this row
- **Ti ABSENT.** no gameplay-reachable time carrier for this row

### Row 123 — Graphics #8 — video tuning surface — NOT

ledger NOT. code-path-only.

- **Si ABSENT.** no draw, DOM, or mesh write in a gameplay-reachable function of this row
- **So PRESENT.** game3.js:26029 (index.html:97479) sfx.uiSound("preview", { value: Number(e.target.value) }); // Q3 (EE 2482): the tunable previews itself in sound (row 123) m4Touch(123, {}); // M4 (EE 2869): ro
- **To ABSENT.** no gameplay-reachable impact, rumble, or row touch call
- **Sm ABSENT.** no scent class applied by a gameplay-reachable function of this row
- **Ta ABSENT.** no shape frame drawn by a gameplay-reachable function of this row
- **Ti ABSENT.** no gameplay-reachable time carrier for this row

### Row 124 — Gameplay #1 — CX5-1 The Blow Lands — NOT

ledger FULLY PRESENT. code-path-only.

- **Si ABSENT.** no draw, DOM, or mesh write in a gameplay-reachable function of this row
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To ABSENT.** no gameplay-reachable impact, rumble, or row touch call
- **Sm ABSENT.** no scent class applied by a gameplay-reachable function of this row
- **Ta ABSENT.** no shape frame drawn by a gameplay-reachable function of this row
- **Ti ABSENT.** no gameplay-reachable time carrier for this row

### Row 125 — Gameplay #2 — CX5-2 The Threat Presents — NOT

ledger NOT. code-path-only.

- **Si PRESENT.** game3.js:20032 (index.html:91482) g = document.createElement("div");
- **So PRESENT.** game3.js:18314 (index.html:89764) sfx.hurt();
- **To PRESENT.** game3.js:20731 (index.html:92181) if (!m4FirstContactIds.has(author.id)) { m4FirstContactIds.add(author.id); m4Touch(59, c); m4Touch(125, c); }
- **Sm PRESENT.** game3.js:20051 (index.html:91501) const acc = scentUiAccent(frame.scentClass);
- **Ta PRESENT.** game3.js:20053 (index.html:91503) fillEl.style.height = `${Math.round(frame.fill * 100)}%`;
- **Ti PARTIAL.** game3.js:16123 a clock or timestamp is read but does not by itself change a drawn or heard output

### Row 126 — Gameplay #3 — mouse auto-capture cut leg — NOT

ledger NOT. play-verified touch (m4Rows['126'] = 1 on the same click).

- **Si ABSENT.** no draw, DOM, or mesh write in a gameplay-reachable function of this row
- **So PARTIAL.** game3.js:26559 m5Seam(126, "own") only records the row; it plays no sound
- **To PRESENT.** game3.js:26450 (index.html:97900) if (cause === "auto") { m4Touch(85, {}); m4Touch(126, {});
- **Sm ABSENT.** no scent class applied by a gameplay-reachable function of this row
- **Ta ABSENT.** no shape frame drawn by a gameplay-reachable function of this row
- **Ti ABSENT.** no gameplay-reachable time carrier for this row

### Row 127 — Gameplay #4 — CX5-3 The Hit You Take Is Readable — NOT

ledger NOT. code-path-only.

- **Si PRESENT.** game3.js:20110 (index.html:91560) g = document.createElement("div");
- **So PRESENT.** game3.js:18314 (index.html:89764) sfx.hurt();
- **To ABSENT.** no gameplay-reachable impact, rumble, or row touch call
- **Sm PRESENT.** game3.js:20129 (index.html:91579) const acc = scentUiAccent(frame.scentClass);
- **Ta PRESENT.** game3.js:20131 (index.html:91581) fillEl.style.height = `${Math.round(frame.fill * 100)}%`;
- **Ti PARTIAL.** game3.js:18285 a clock or timestamp is read but does not by itself change a drawn or heard output

### Row B-1 — Gameplay #5 — dopamine D2+D3 — NOT

ledger FULLY PRESENT. code-path-only.

- **Si ABSENT.** no draw, DOM, or mesh write in a gameplay-reachable function of this row
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To ABSENT.** no gameplay-reachable impact, rumble, or row touch call
- **Sm ABSENT.** no scent class applied by a gameplay-reachable function of this row
- **Ta PARTIAL.** game3.js:4265 a shape word or frame is named but not shown changing a drawn measure
- **Ti ABSENT.** no gameplay-reachable time carrier for this row

### Row D-2 — CX5-3 amendment — off-screen orange flash — NOT

ledger NOT. code-path-only.

- **Si PRESENT.** game3.js:20190 (index.html:91640) g = document.createElement("div");
- **So ABSENT.** no gameplay-reachable voice, UI, travel, or music call for this row
- **To ABSENT.** no gameplay-reachable impact, rumble, or row touch call
- **Sm PRESENT.** game3.js:20209 (index.html:91659) const acc = scentUiAccent(frame.scentClass);
- **Ta PRESENT.** game3.js:20211 (index.html:91661) fillEl.style.height = `${Math.round(frame.fill * 100)}%`;
- **Ti PARTIAL.** game3.js:20746 a clock or timestamp is read but does not by itself change a drawn or heard output

## Limits

- The nine unnamed ledger rows (3, 4, 52, 71, 73, 76, 78, 80, 81) are scored ABSENT because this audit would not invent a mapping. If they are the guardian, the honeybear, the husk, the moss, the wisp, the bouncer arc, and two other early systems, the true fully-present count is higher. Row 80's only cite is the refusal at `game3.js:2858`.
- Monster time is one shared breath consumed per mesh. Counting it as PRESENT matches the programme's own Ti check for those creatures. Calling it PARTIAL (indirect) would drop all twelve monster rows except where the Flicker strobe or the Whistler keeping-clock stands alone, and the headline would fall by about ten.
- Row 16 and row 50 share kind `flicker`. Scoring both does not mean two creatures.
- `m5Seam(n, "own")` does not play a sound. Rows 55, 57, 58 and 84 get sound credit only because `applyStrikeHit` plays the impacts on the lines immediately above that call.
- Smell requires a scent class applied to a color. Realm palettes, the recovery bar's `#ffe9a8`, and the Workshop plates' fixed hexes fail that test on purpose.
- Play covered one spawn in nova: splash click, a short walk, a jump. It did not cross a portal, open the menu, strike to a kill, fly, or walk up to the telling door. Rows not listed in the play session are code-path-only.
- The line scanner can still miss a channel whose draw and its clock sit in different functions with no shared name. The hand corrections in this file are the ones that miss would have gotten wrong (rows 1, 7, 55, 57, 58, 84, and the monster cites). Other PARTIAL time marks may hide a real clock. They were not upgraded without a read.
- `builds/demo369` is the only demo tree in this checkout. The stamp in both `index.html` and `game3.js` is `NF_SHIP_EE:4200`. A later exo commit may already say 4205. This audit is pinned to 829c173 and does not follow the serial loop.
- No game code was changed. No secret is in this file.
