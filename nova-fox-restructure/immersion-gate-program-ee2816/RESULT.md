# Immersion-Gate Program — EE 2816

**Ruling (Will, 2026-12-05 16:26 CST, verbatim): "all current features must
pass the immersion test."** Recorded in DEV-LOOP-LOG.md at EE 2816, before
this scoping pass. Nothing was built, staged, or shipped by this pass.

**What the ruling makes law.** Total-Immersion is now the SHIPPING GATE: a
current feature counts as shipped at the go-live standard only when it is
FULLY PRESENT — all six channels engaged (touch→sound · smell→color ·
sight→visuals · sound→as-is · taste→shape · TIME), strict reading (gameplay
AND visuals AND audio impact; INDIRECT does not count), exception discipline
unchanged (performance / correctness / readability only, justified per item,
borderline resolves against the exception).

**Scope — "current features."** The shipped set in the live build (demo300,
NF_SHIP_EE:2523) = **130 features** per the EE 2635 presence re-score, plus
any feature the road-to-ship package lands before go-live (each such feature
enters the gate at ship time). The designed-not-built and built-not-shipped
rows are OUT of the gate's scope unless they ship — listed explicitly in §1.4.

**Sources, not re-scored.** Every mark below is taken from
`presence-rescore-ee2635/RESULT.md` §4 (the 161-row table) as amended by
`presence-rescore-ee2635/TIME-AUDIT.md` (EE 2759) for the TIME channel only.
Where the two documents disagree, the disagreement is flagged in §1.3, never
reconciled silently. Audit Ti credits the audit itself marks thin or
identity-bound carry a † in the table.

**Verified state at the ruling (shipped cut):** FULLY PRESENT **11** ·
PARTIAL **108** · INTERNAL **8** · RESOLVED (record) **2** (rows 6, 8 —
surfaces shipped EE 1361, scored at rows 12/13) · RECLASSIFIED **1** (row
21, infrastructure, JC-7). **The gate gap is 116 shipped features**: the 108
PARTIAL + the 8 INTERNAL. Rows 6/8 are not in the gap (resolved in the
record; their gate standing rides on rows 12/13, and row 13 is itself in the
gap). Row 21 is not in the gap (reclassified — but see W-4, §4).

## 1. The gap table — every shipped feature not FULLY PRESENT

Channels: Si sight→visuals · So sound→as-is · To touch→sound · Sm
smell→color · Ta taste→shape · Ti TIME. "✓(audit)" = Ti ✗ in the EE 2635
re-score, EVIDENCED by the EE 2759 TIME audit. † = the audit's own credit is
thin or identity-bound (see §1.3). Leg = a strict-reading leg (not a channel)
that blocks FULLY PRESENT.


| # | Feature | Class | Channels (post-audit) | Missing | Leg | Evidence pointer |
|---|---------|-------|----------------------|---------|-----|------------------|
| 1 | In-game idea door | PARTIAL | Si ✓ · So ✗ · To ✗ · Sm ✗ · Ta ✗ · Ti ✓(audit) | So, To, Sm, Ta | — | Audit row 1; recal EE 2452 |
| 2 | Customizable player forms | PARTIAL | Si ✓ · So ✗ · To ✗ · Sm ✗ · Ta ✓ · Ti ✓(audit) | So, To, Sm | — | Audit row 2; recal EE 2452 |
| 5 | World geometry wg7+wg8+wg9 | PARTIAL | Si ✓ · So ✗ · To ✗ · Sm ✗ · Ta ✗ · Ti ✓(audit) | So, To, Sm, Ta | — | Audit row 5; recal EE 2452 |
| 7 | Music wiring MW-1..MW-4 | PARTIAL | Si ✓ · So ✓ · To ✗ · Sm ✗ · Ta ✗ · Ti ✓ | To, Sm, Ta | — | Audit row 7; recal EE 2452 · EE 2514 Q5 host (tellRecipe) |
| 9 | Flight gate (grant = license) | PARTIAL | Si ✓ · So ✗ · To ✗ · Sm ✗ · Ta ✗ · Ti ✗ | So, To, Sm, Ta, Ti | — | Audit row 9; recal EE 2452 |
| 10 | Portal codes from CYOA | PARTIAL | Si ✓ · So ✓ · To ✗ · Sm ✗ · Ta ✗ · Ti ✓ | To, Sm, Ta | — | Audit row 10; recal EE 2452 · EE 2495 Q3 host (giverVoice/uiSound/travelSound) |
| 11 | G-12 portraits | PARTIAL | Si ✓ · So ✗ · To ✗ · Sm ✗ · Ta ✗ · Ti ✓(audit) | So, To, Sm, Ta | — | Audit row 11; recal EE 2452 |
| 12 | Collectibles encounter | PARTIAL | Si ✓ · So ✓ · To ✓ · Sm ✗ · Ta ✓ · Ti ✓(audit) | Sm | — | Audit row 12; recal EE 2452 · To: EE 2476 Q2 A7 collect tick, code game3.js:4190 (DERIVED) |
| 13 | X-factor game surfaces | PARTIAL | Si ✓ · So ✗ · To ✗ · Sm ✗ · Ta ✗ · Ti ✓(audit) | So, To, Sm, Ta | — | Audit row 13; recal EE 2452 |
| 14 | Lite PART_NAMES producer fix | INTERNAL | Si ✗ · So ✗ · To ✗ · Sm ✗ · Ta ✗ · Ti ✗ | Si, So, To, Sm, Ta, Ti | — | Audit row 14; recal EE 2452 |
| 15 | Touch-harness fix | INTERNAL | Si ✗ · So ✗ · To ✗ · Sm ✗ · Ta ✗ · Ti ✗ | Si, So, To, Sm, Ta, Ti | — | Audit row 15; recal EE 2452 |
| 16 | THE FLICKER (monster) | PARTIAL | Si ✓ · So ✓ · To ✓ · Sm ✓ · Ta ✓ · Ti ✓ | — (channels complete) | audio INDIRECT | Audit row 16; recal EE 2452 · Sm: EE 2464 Q1 halo, code game3.js:8111 (DERIVED row assignment) · Ti: shared monster animation, ten… |
| 17 | Ladder harness delta fix | INTERNAL | Si ✗ · So ✗ · To ✗ · Sm ✗ · Ta ✗ · Ti ✗ | Si, So, To, Sm, Ta, Ti | — | Audit row 17; recal EE 2452 |
| 18 | The Workshop (portal 168 world) | PARTIAL | Si ✓ · So ✗ · To ✗ · Sm ✓ · Ta ✗ · Ti ✓(audit) | So, To, Ta | — | Audit row 18; recal EE 2452 |
| 19 | #24 harness hardening | INTERNAL | Si ✗ · So ✗ · To ✗ · Sm ✗ · Ta ✗ · Ti ✗ | Si, So, To, Sm, Ta, Ti | — | Audit row 19; recal EE 2452 |
| 20 | THE BRACEHOLD (monster) | PARTIAL | Si ✓ · So ✓ · To ✓ · Sm ✓ · Ta ✓ · Ti ✓ | — (channels complete) | audio INDIRECT | Audit row 20; recal EE 2452 · Sm: EE 2464 Q1 halo, code game3.js:8111 (DERIVED row assignment) · Ti: shared monster animation, ten… |
| 22 | F-GAME-50 Hall name | PARTIAL | Si ✓ · So ✗ · To ✗ · Sm ✗ · Ta ✗ · Ti ✗ | So, To, Sm, Ta, Ti | — | Audit row 22; recal EE 2452 |
| 23 | F-GAME-52 portals connect realms | PARTIAL | Si ✓ · So ✓ · To ✗ · Sm ✗ · Ta ✗ · Ti ✓ | To, Sm, Ta | — | Audit row 23; recal EE 2452 · EE 2495 Q3 host (giverVoice/uiSound/travelSound) |
| 24 | F-GAME-51 monster acceleration motion | PARTIAL | Si ✓ · So ✗ · To ✗ · Sm ✗ · Ta ✗ · Ti ✓ | So, To, Sm, Ta | — | Audit row 24; recal EE 2452 · Ti: defining content is temporal (monster acceleration motion (F-GAME-51)) (DERIVED) |
| 25 | THE UNDERCUT (monster) | PARTIAL | Si ✓ · So ✓ · To ✓ · Sm ✓ · Ta ✓ · Ti ✓ | — (channels complete) | audio INDIRECT | Audit row 25; recal EE 2452 · Sm: EE 2464 Q1 halo, code game3.js:8111 (DERIVED row assignment) · Ti: shared monster animation, ten… |
| 26 | Player identity (F-GAME-45) | PARTIAL | Si ✓ · So ✗ · To ✗ · Sm ✗ · Ta ✗ · Ti ✗ | So, To, Sm, Ta, Ti | — | Audit row 26; recal EE 2452 |
| 27 | F-GAME-60 Hall boss exits | PARTIAL | Si ✓ · So ✗ · To ✗ · Sm ✗ · Ta ✗ · Ti ✗ | So, To, Sm, Ta, Ti | — | Audit row 27; recal EE 2452 |
| 28 | F-GAME-61 Hall boss challenge | PARTIAL | Si ✓ · So ✗ · To ✗ · Sm ✗ · Ta ✗ · Ti ✓(audit) | So, To, Sm, Ta | — | Audit row 28; recal EE 2452 |
| 29 | F-GAME-62 Joy stays in view | PARTIAL | Si ✓ · So ✗ · To ✗ · Sm ✗ · Ta ✗ · Ti ✓(audit) | So, To, Sm, Ta | — | Audit row 29; recal EE 2452 |
| 30 | F-GAME-44 no dead zone in the bubble | PARTIAL | Si ✓ · So ✗ · To ✗ · Sm ✗ · Ta ✗ · Ti ✓(audit) | So, To, Sm, Ta | — | Audit row 30; recal EE 2452 |
| 31 | Hardcore suite (F-GAME-54..58) | PARTIAL | Si ✓ · So ✗ · To ✗ · Sm ✗ · Ta ✗ · Ti ✓(audit) | So, To, Sm, Ta | — | Audit row 31; recal EE 2452 |
| 32 | Slope-probe hardening | INTERNAL | Si ✗ · So ✗ · To ✗ · Sm ✗ · Ta ✗ · Ti ✓(audit)† | Si, So, To, Sm, Ta | — | Audit row 32; recal EE 2452 |
| 33 | Contact-noise fix | PARTIAL | Si ✓ · So ✓ · To ✓ · Sm ✗ · Ta ✗ · Ti ✓ | Sm, Ta | — | Audit row 33; recal EE 2452 · EE 2514 Q5 host (tellRecipe) |
| 34 | THE STRATUM (monster) | PARTIAL | Si ✓ · So ✓ · To ✓ · Sm ✓ · Ta ✓ · Ti ✓ | — (channels complete) | audio INDIRECT | Audit row 34; recal EE 2452 · Sm: EE 2464 Q1 halo, code game3.js:8111 (DERIVED row assignment) · Ti: shared monster animation, ten… |
| 35 | crossHomeToNova timeout follow-up | PARTIAL | Si ✓ · So ✗ · To ✗ · Sm ✗ · Ta ✗ · Ti ✗ | So, To, Sm, Ta, Ti | — | Audit row 35; recal EE 2452 |
| 36 | THE THICKET (monster) | PARTIAL | Si ✓ · So ✓ · To ✓ · Sm ✓ · Ta ✓ · Ti ✓ | — (channels complete) | audio INDIRECT | Audit row 36; recal EE 2452 · Sm: EE 2464 Q1 halo, code game3.js:8111 (DERIVED row assignment) · Ti: shared monster animation, ten… |
| 37 | classifyStroke seam fix | PARTIAL | Si ✓ · So ✗ · To ✗ · Sm ✗ · Ta ✓ · Ti ✗ | So, To, Sm, Ti | — | Audit row 37; recal EE 2452 |
| 38 | THE WITHE (monster) | PARTIAL | Si ✓ · So ✓ · To ✓ · Sm ✓ · Ta ✓ · Ti ✓ | — (channels complete) | audio INDIRECT | Audit row 38; recal EE 2452 · Sm: EE 2464 Q1 halo, code game3.js:8111 (DERIVED row assignment) · Ti: shared monster animation, ten… |
| 39 | THE BLOOM (monster) | PARTIAL | Si ✓ · So ✓ · To ✓ · Sm ✓ · Ta ✓ · Ti ✓ | — (channels complete) | audio INDIRECT | Audit row 39; recal EE 2452 · Sm: EE 2464 Q1 halo, code game3.js:8111 (DERIVED row assignment) · Ti: shared monster animation, ten… |
| 40 | THE REACH (monster) | PARTIAL | Si ✓ · So ✓ · To ✓ · Sm ✓ · Ta ✓ · Ti ✓ | — (channels complete) | audio INDIRECT | Audit row 40; recal EE 2452 · Sm: EE 2464 Q1 halo, code game3.js:8111 (DERIVED row assignment) · Ti: shared monster animation, ten… |
| 41 | THE PALE (monster) | PARTIAL | Si ✓ · So ✓ · To ✓ · Sm ✓ · Ta ✓ · Ti ✓ | — (channels complete) | audio INDIRECT | Audit row 41; recal EE 2452 · Sm: EE 2464 Q1 halo, code game3.js:8111 (DERIVED row assignment) · Ti: shared monster animation, ten… |
| 42 | THE PILLAR (monster) | PARTIAL | Si ✓ · So ✓ · To ✓ · Sm ✓ · Ta ✓ · Ti ✓ | — (channels complete) | audio INDIRECT | Audit row 42; recal EE 2452 · Sm: EE 2464 Q1 halo, code game3.js:8111 (DERIVED row assignment) · Ti: shared monster animation, ten… |
| 43 | F-GAME-85 water cue | PARTIAL | Si ✓ · So ✓ · To ✓ · Sm ✗ · Ta ✗ · Ti ✗ | Sm, Ta, Ti | — | Audit row 43; recal EE 2452 |
| 44 | F-GAME-86 sand-shaping cue | PARTIAL | Si ✓ · So ✓ · To ✓ · Sm ✗ · Ta ✗ · Ti ✓(audit)† | Sm, Ta | — | Audit row 44; recal EE 2452 |
| 45 | F-GAME-83 attack animation half size | PARTIAL | Si ✓ · So ✗ · To ✗ · Sm ✗ · Ta ✗ · Ti ✓(audit) | So, To, Sm, Ta | — | Audit row 45; recal EE 2452 |
| 46 | F-GAME-87 Joy hum cue | PARTIAL | Si ✓ · So ✓ · To ✗ · Sm ✗ · Ta ✗ · Ti ✓ | To, Sm, Ta | — | Audit row 46; recal EE 2452 · EE 2514 Q5 host (tellRecipe) |
| 47 | Quest Givers S1 (Seren) | PARTIAL | Si ✓ · So ✓ · To ✗ · Sm ✗ · Ta ✓ · Ti ✓ | To, Sm | — | Audit row 47; recal EE 2452 · EE 2495 Q3 host (giverVoice/uiSound/travelSound) |
| 48 | THE MESA (monster) | PARTIAL | Si ✓ · So ✓ · To ✓ · Sm ✓ · Ta ✓ · Ti ✓ | — (channels complete) | audio INDIRECT | Audit row 48; recal EE 2452 · Sm: EE 2464 Q1 halo, code game3.js:8111 (DERIVED row assignment) · Ti: shared monster animation, ten… |
| 49 | Dopamine D1 — score floater | PARTIAL | Si ✓ · So ✗ · To ✗ · Sm ✗ · Ta ✗ · Ti ✓ | So, To, Sm, Ta | — | Audit row 49; recal EE 2452 · Ti: defining content is temporal (score floater rises and fades (D1)) (DERIVED) |
| 51 | ExoSand XS-2 (grains / sand skill) | PARTIAL | Si ✓ · So ✗ · To ✗ · Sm ✗ · Ta ✗ · Ti ✓(audit) | So, To, Sm, Ta | — | Audit row 51; recal EE 2452 |
| 53 | Presence fix (other foxes present) | PARTIAL | Si ✓ · So ✗ · To ✗ · Sm ✗ · Ta ✗ · Ti ✓(audit) | So, To, Sm, Ta | — | Audit row 53; recal EE 2452 |
| 54 | F-GAME-92 post-boss sequence | PARTIAL | Si ✓ · So ✗ · To ✗ · Sm ✗ · Ta ✗ · Ti ✓(audit)† | So, To, Sm, Ta | — | Audit row 54; recal EE 2452 |
| 55 | F-GAME-95 a landed strike visibly lands | PARTIAL | Si ✓ · So ✗ · To ✗ · Sm ✗ · Ta ✗ · Ti ✓(audit) | So, To, Sm, Ta | — | Audit row 55; recal EE 2452 |
| 56 | F-GAME-93 F1 aggro truth | PARTIAL | Si ✓ · So ✗ · To ✗ · Sm ✗ · Ta ✗ · Ti ✓(audit) | So, To, Sm, Ta | — | Audit row 56; recal EE 2452 |
| 57 | F-GAME-94 monsters wear their hits | PARTIAL | Si ✓ · So ✗ · To ✗ · Sm ✗ · Ta ✗ · Ti ✓(audit) | So, To, Sm, Ta | — | Audit row 57; recal EE 2452 |
| 58 | F-GAME-96 struck monster recoils | PARTIAL | Si ✓ · So ✗ · To ✗ · Sm ✗ · Ta ✗ · Ti ✓(audit) | So, To, Sm, Ta | — | Audit row 58; recal EE 2452 |
| 59 | F-GAME-97 threat presentation (first form) | PARTIAL | Si ✓ · So ✗ · To ✗ · Sm ✗ · Ta ✗ · Ti ✓(audit) | So, To, Sm, Ta | — | Audit row 59; recal EE 2452 |
| 60 | Modularization step 1 | INTERNAL | Si ✗ · So ✗ · To ✗ · Sm ✗ · Ta ✗ · Ti ✗ | Si, So, To, Sm, Ta, Ti | — | Audit row 60; recal EE 2452 |
| 61 | F-GAME-98 license-key dialog | PARTIAL | Si ✓ · So ✓ · To ✗ · Sm ✗ · Ta ✗ · Ti ✓ | To, Sm, Ta | — | Audit row 61; recal EE 2452 · EE 2495 Q3 host (giverVoice/uiSound/travelSound) |
| 62 | Door-harness fix | INTERNAL | Si ✗ · So ✗ · To ✗ · Sm ✗ · Ta ✗ · Ti ✗ | Si, So, To, Sm, Ta, Ti | — | Audit row 62; recal EE 2452 |
| 63 | F-GAME-105 dance emote | PARTIAL | Si ✓ · So ✗ · To ✗ · Sm ✗ · Ta ✗ · Ti ✓(audit) | So, To, Sm, Ta | — | Audit row 63; recal EE 2452 |
| 64 | ExoSand micro-optimizations | INTERNAL | Si ✗ · So ✗ · To ✗ · Sm ✗ · Ta ✗ · Ti ✗ | Si, So, To, Sm, Ta, Ti | — | Audit row 64; recal EE 2452 |
| 65 | Procedural voxel grains | PARTIAL | Si ✓ · So ✗ · To ✗ · Sm ✗ · Ta ✓ · Ti ✗ | So, To, Sm, Ti | — | Audit row 65; recal EE 2452 |
| 66 | Atmosphere stack (lighting/water/wind) | PARTIAL | Si ✓ · So ✓ · To ✗ · Sm ✓ · Ta ✗ · Ti ✓ | To, Ta | — | Audit row 66; recal EE 2452 · Ti: defining content is temporal (atmosphere stack -- wind/water ambient motion) (DERIVED) |
| 67 | Historic variants (menu, first form) | PARTIAL | Si ✓ · So ✓ · To ✗ · Sm ✗ · Ta ✗ · Ti ✓ | To, Sm, Ta | — | Audit row 67; recal EE 2452 · EE 2495 Q3 host (giverVoice/uiSound/travelSound) |
| 68 | Telemetry client emitter | PARTIAL | Si ✓ · So ✗ · To ✗ · Sm ✗ · Ta ✗ · Ti ✓ | So, To, Sm, Ta | — | Audit row 68; recal EE 2452 · EE 2523 Q6 surface (surfaceRecipe) |
| 69 | F-GAME-119 mobile presentation (first form) | PARTIAL | Si ✓ · So ✗ · To ✗ · Sm ✗ · Ta ✗ · Ti ✗ | So, To, Sm, Ta, Ti | — | Audit row 69; recal EE 2452 |
| 70 | Historic-variants registry regeneration | PARTIAL | Si ✓ · So ✓ · To ✗ · Sm ✗ · Ta ✗ · Ti ✓ | To, Sm, Ta | — | Audit row 70; recal EE 2452 · EE 2495 Q3 rider of rows 67/100 (DERIVED) |
| 72 | Variants trim to 2 anchors | PARTIAL | Si ✓ · So ✓ · To ✗ · Sm ✗ · Ta ✗ · Ti ✓ | To, Sm, Ta | — | Audit row 72; recal EE 2452 · EE 2495 Q3 rider of rows 67/100 (DERIVED) |
| 74 | F-GAME-120 rift crosses from its own cell | PARTIAL | Si ✓ · So ✗ · To ✗ · Sm ✗ · Ta ✗ · Ti ✓(audit) | So, To, Sm, Ta | — | Audit row 74; recal EE 2452 |
| 75 | F-GAME-119 landscape + viewport grid | PARTIAL | Si ✓ · So ✗ · To ✗ · Sm ✗ · Ta ✗ · Ti ✗ | So, To, Sm, Ta, Ti | — | Audit row 75; recal EE 2452 |
| 77 | F-GAME-114 guardian never enters the wall | PARTIAL | Si ✓ · So ✗ · To ✗ · Sm ✗ · Ta ✗ · Ti ✓(audit) | So, To, Sm, Ta | — | Audit row 77; recal EE 2452 |
| 79 | Prince ear-flick trigger wiring | PARTIAL | Si ✓ · So ✗ · To ✗ · Sm ✗ · Ta ✗ · Ti ✓(audit) | So, To, Sm, Ta | — | Audit row 79; recal EE 2452 |
| 82 | Snapshot / persistence engine | PARTIAL | Si ✓ · So ✗ · To ✗ · Sm ✗ · Ta ✗ · Ti ✓ | So, To, Sm, Ta | — | Audit row 82; recal EE 2452 · EE 2523 Q6 surface (surfaceRecipe) |
| 83 | F-GAME-121 Bouncer chirp retune | PARTIAL | Si ✓ · So ✓ · To ✗ · Sm ✗ · Ta ✗ · Ti ✓ | To, Sm, Ta | — | Audit row 83; recal EE 2452 · EE 2514 Q5 host (tellRecipe) |
| 84 | F-GAME-122 the Bouncer can be attacked | PARTIAL | Si ✓ · So ✗ · To ✓ · Sm ✗ · Ta ✓ · Ti ✓(audit) | So, Sm | — | Audit row 84; recal EE 2452 |
| 85 | F-GAME-123 mouse auto-capture (first form) | PARTIAL | Si ✓ · So ✗ · To ✗ · Sm ✗ · Ta ✗ · Ti ✓(audit) | So, To, Sm, Ta | — | Audit row 85; recal EE 2452 |
| 86 | F-GAME-124 Nova Heart fully heals | PARTIAL | Si ✓ · So ✗ · To ✗ · Sm ✗ · Ta ✗ · Ti ✗ | So, To, Sm, Ta, Ti | — | Audit row 86; recal EE 2452 |
| 87 | F-GAME-125 portals in 168 are not empty | PARTIAL | Si ✓ · So ✗ · To ✗ · Sm ✗ · Ta ✗ · Ti ✗ | So, To, Sm, Ta, Ti | — | Audit row 87; recal EE 2452 · Q3 V2 preview assignment only -- So scored PARTIAL by design, not credited (EE 2495 design SS7) |
| 88 | Character audio set (F-GAME-34..39) | PARTIAL | Si ✓ · So ✓ · To ✓ · Sm ✗ · Ta ✗ · Ti ✓(audit)† | Sm, Ta | — | Audit row 88; recal EE 2452 |
| 89 | Token economy core | PARTIAL | Si ✓ · So ✗ · To ✗ · Sm ✗ · Ta ✓ · Ti ✓ | So, To, Sm | — | Audit row 89; recal EE 2452 · EE 2504 Q4 host (shapeRecipe) |
| 90 | Nova Wiki player surface | PARTIAL | Si ✓ · So ✗ · To ✗ · Sm ✗ · Ta ✗ · Ti ✗ | So, To, Sm, Ta, Ti | — | Audit row 90; recal EE 2452 |
| 91 | Giveaway channel | PARTIAL | Si ✗ · So ✗ · To ✗ · Sm ✗ · Ta ✗ · Ti ✗ | Si, So, To, Sm, Ta, Ti | — | Audit row 91; recal EE 2452 |
| 92 | Auto-attack preference | PARTIAL | Si ✓ · So ✗ · To ✗ · Sm ✗ · Ta ✗ · Ti ✓(audit) | So, To, Sm, Ta | — | Audit row 92; recal EE 2452 |
| 93 | True proximity auto-attack | PARTIAL | Si ✓ · So ✓ · To ✓ · Sm ✗ · Ta ✗ · Ti ✓ | Sm, Ta | — | Audit row 93; recal EE 2452 · EE 2476 Q2 SS7 host (impactSound) |
| 94 | Portal live-view | PARTIAL | Si ✓ · So ✗ · To ✗ · Sm ✗ · Ta ✗ · Ti ✓(audit) | So, To, Sm, Ta | — | Audit row 94; recal EE 2452 · Q3 V2 preview assignment only -- So scored PARTIAL by design, not credited (EE 2495 design SS7) |
| 95 | Death-band mechanism fix | PARTIAL | Si ✓ · So ✗ · To ✗ · Sm ✗ · Ta ✗ · Ti ✗ | So, To, Sm, Ta, Ti | — | Audit row 95; recal EE 2452 |
| 96 | The Scatter — Small One dodge | PARTIAL | Si ✓ · So ✗ · To ✗ · Sm ✗ · Ta ✓ · Ti ✓(audit) | So, To, Sm | — | Audit row 96; recal EE 2452 |
| 97 | F-GAME-127 enemies walk, never teleport | PARTIAL | Si ✓ · So ✗ · To ✗ · Sm ✗ · Ta ✗ · Ti ✓ | So, To, Sm, Ta | — | Audit row 97; recal EE 2452 · Ti: defining content is temporal (enemies walk, never teleport (F-GAME-127)) (DERIVED) |
| 98 | F-GAME-128 galaxies move slowly | PARTIAL | Si ✓ · So ✗ · To ✗ · Sm ✓ · Ta ✗ · Ti ✓ | So, To, Ta | — | Audit row 98; recal EE 2452 · Ti: defining content is temporal (galaxies move slowly (F-GAME-128)) (DERIVED) |
| 99 | F-GAME-129 text density cut | PARTIAL | Si ✓ · So ✗ · To ✗ · Sm ✗ · Ta ✗ · Ti ✓(audit) | So, To, Sm, Ta | — | Audit row 99; recal EE 2452 |
| 100 | F-GAME-130 mobile panels behind menus | PARTIAL | Si ✓ · So ✓ · To ✗ · Sm ✗ · Ta ✗ · Ti ✓ | To, Sm, Ta | — | Audit row 100; recal EE 2452 · EE 2495 Q3 host (giverVoice/uiSound/travelSound) |
| 101 | Graphics #1 — realm palettes | PARTIAL | Si ✓ · So ✗ · To ✗ · Sm ✓ · Ta ✗ · Ti ✗ | So, To, Ta, Ti | — | Audit row 101; recal EE 2452 |
| 102 | Graphics #2 — atmosphere stack +1 | PARTIAL | Si ✓ · So ✓ · To ✗ · Sm ✓ · Ta ✗ · Ti ✓ | To, Ta | — | Audit row 102; recal EE 2452 · Ti: defining content is temporal (atmosphere stack +1 (Graphics #2)) (DERIVED) |
| 103 | Graphics #3 — the sky & galaxies | PARTIAL | Si ✓ · So ✗ · To ✗ · Sm ✓ · Ta ✗ · Ti ✓(audit) | So, To, Ta | — | Audit row 103; recal EE 2452 |
| 104 | Graphics #4 — ExoSand presence | PARTIAL | Si ✓ · So ✗ · To ✗ · Sm ✓ · Ta ✗ · Ti ✓(audit) | So, To, Ta | — | Audit row 104; recal EE 2452 |
| 106 | F-GAME-131 phone screen busyness fix | PARTIAL | Si ✓ · So ✓ · To ✗ · Sm ✗ · Ta ✗ · Ti ✓ | To, Sm, Ta | — | Audit row 106; recal EE 2452 · EE 2495 Q3 rider of rows 67/100 (DERIVED) |
| 107 | F-GAME-132 drag re-captures | PARTIAL | Si ✓ · So ✗ · To ✗ · Sm ✗ · Ta ✗ · Ti ✓(audit) | So, To, Sm, Ta | — | Audit row 107; recal EE 2452 |
| 108 | Coin/credit audio + collection identity | PARTIAL | Si ✓ · So ✓ · To ✓ · Sm ✗ · Ta ✓ · Ti ✓ | Sm | — | Audit row 108; recal EE 2452 · EE 2504 Q4 host (shapeRecipe) |
| 109 | F-key map + action buttons + quick recall | PARTIAL | Si ✓ · So ✓ · To ✗ · Sm ✗ · Ta ✗ · Ti ✓ | To, Sm, Ta | — | Audit row 109; recal EE 2452 · EE 2495 Q3 host (giverVoice/uiSound/travelSound) |
| 110 | F-GAME-133 context-sensitive mouse capture | PARTIAL | Si ✓ · So ✗ · To ✗ · Sm ✗ · Ta ✗ · Ti ✓(audit) | So, To, Sm, Ta | — | Audit row 110; recal EE 2452 |
| 111 | F-GAME-134 click to place blocks | PARTIAL | Si ✓ · So ✓ · To ✓ · Sm ✗ · Ta ✓ · Ti ✓(audit)† | Sm | — | Audit row 111; recal EE 2452 · So/To: EE 2476 Q2 A4 placement thock, code game3.js:10780 (DERIVED) |
| 112 | F-GAME-135 falling damage | PARTIAL | Si ✓ · So ✓ · To ✓ · Sm ✗ · Ta ✗ · Ti ✓ | Sm, Ta | — | Audit row 112; recal EE 2452 · EE 2476 Q2 SS7 host (impactSound) |
| 113 | F-GAME-136+137 Sliders first crossing + infinite world | PARTIAL | Si ✓ · So ✓ · To ✗ · Sm ✗ · Ta ✗ · Ti ✓ | To, Sm, Ta | — | Audit row 113; recal EE 2452 · EE 2495 Q3 host (giverVoice/uiSound/travelSound) |
| 114 | F-GAME-138 text 40% larger | PARTIAL | Si ✓ · So ✗ · To ✗ · Sm ✗ · Ta ✗ · Ti ✗ | So, To, Sm, Ta, Ti | — | Audit row 114; recal EE 2452 |
| 115 | F-GAME-139 board panel not busy | PARTIAL | Si ✓ · So ✓ · To ✗ · Sm ✗ · Ta ✗ · Ti ✓ | To, Sm, Ta | — | Audit row 115; recal EE 2452 · EE 2495 Q3 host (giverVoice/uiSound/travelSound) |
| 116 | F-GAME-140 menu row not busy | PARTIAL | Si ✓ · So ✓ · To ✗ · Sm ✗ · Ta ✗ · Ti ✓ | To, Sm, Ta | — | Audit row 116; recal EE 2452 · EE 2495 Q3 rider of rows 67/100 (DERIVED) |
| 117 | F-GAME-141 EE pill never covered | PARTIAL | Si ✓ · So ✗ · To ✗ · Sm ✗ · Ta ✓ · Ti ✓ | So, To, Sm | — | Audit row 117; recal EE 2452 · EE 2504 Q4 host (shapeRecipe) |
| 118 | F-GAME-142 stored flux speeds the melt | PARTIAL | Si ✓ · So ✗ · To ✗ · Sm ✗ · Ta ✗ · Ti ✗ | So, To, Sm, Ta, Ti | — | Audit row 118; recal EE 2452 |
| 119 | F-GAME-143 travel is legible | PARTIAL | Si ✓ · So ✓ · To ✗ · Sm ✗ · Ta ✗ · Ti ✓ | To, Sm, Ta | — | Audit row 119; recal EE 2452 · EE 2495 Q3 host (giverVoice/uiSound/travelSound) |
| 120 | F-GAME-144 music flows with events | PARTIAL | Si ✓ · So ✓ · To ✗ · Sm ✗ · Ta ✗ · Ti ✓ | To, Sm, Ta | — | Audit row 120; recal EE 2452 · EE 2514 Q5 host (tellRecipe) |
| 121 | Graphics #6 — portal frames | PARTIAL | Si ✓ · So ✗ · To ✗ · Sm ✗ · Ta ✗ · Ti ✓(audit)† | So, To, Sm, Ta | — | Audit row 121; recal EE 2452 |
| 122 | Graphics #7 — the visual bar (visualbar.js) | PARTIAL | Si ✓ · So ✗ · To ✗ · Sm ✗ · Ta ✗ · Ti ✓ | So, To, Sm, Ta | — | Audit row 122; recal EE 2452 · EE 2523 Q6 surface (surfaceRecipe) |
| 123 | Graphics #8 — video tuning surface | PARTIAL | Si ✓ · So ✓ · To ✗ · Sm ✗ · Ta ✗ · Ti ✓ | To, Sm, Ta | — | Audit row 123; recal EE 2452 · EE 2495 Q3 host (giverVoice/uiSound/travelSound) |
| 124 | Gameplay #1 — CX5-1 The Blow Lands | PARTIAL | Si ✓ · So ✓ · To ✓ · Sm ✗ · Ta ✗ · Ti ✓ | Sm, Ta | — | Audit row 124; recal EE 2452 · EE 2476 Q2 SS7 host (impactSound) |
| 125 | Gameplay #2 — CX5-2 The Threat Presents | PARTIAL | Si ✓ · So ✗ · To ✗ · Sm ✗ · Ta ✗ · Ti ✓(audit) | So, To, Sm, Ta | — | Audit row 125; recal EE 2452 |
| 126 | Gameplay #3 — mouse auto-capture cut leg | PARTIAL | Si ✓ · So ✗ · To ✗ · Sm ✗ · Ta ✗ · Ti ✓(audit) | So, To, Sm, Ta | — | Audit row 126; recal EE 2452 |
| 127 | Gameplay #4 — CX5-3 The Hit You Take Is Readable | PARTIAL | Si ✓ · So ✓ · To ✓ · Sm ✗ · Ta ✗ · Ti ✓ | Sm, Ta | — | Audit row 127; recal EE 2452 · EE 2476 Q2 SS7 host (impactSound) |
| B-1 | Gameplay #5 — dopamine D2+D3 | PARTIAL | Si ✓ · So ✓ · To ✓ · Sm ✗ · Ta ✗ · Ti ✓ | Sm, Ta | — | Audit row B-1; recal EE 2452 · Ti: defeat-flux floater animates (DERIVED) · State: BUILT -> SHIPPED EE 2436 (Gameplay #5, demo284) |
| D-2 | CX5-3 amendment — off-screen orange flash | PARTIAL | Si ✓ · So ✗ · To ✗ · Sm ✗ · Ta ✗ · Ti ✓ | So, To, Sm, Ta | — | Audit row D-2; recal EE 2452 · Ti: flash pulse/decay on the hit event (DERIVED) · State: DESIGNED -> SHIPPED EE 2444 (Gameplay #6,… |
| 161 | Worldgen -- large-scale caves and mountains | PARTIAL | Si ✓ · So ✗ · To ✗ · Sm ✗ · Ta ✓ · Ti ✗ | So, To, Sm, Ti | — | Audit row 161; recal EE 2452 · EE 2456 ship (demo288): mountainLiftAt x2, caveBlockAt x7 in artifact; Si/Ta from D-18 design marks… |

### 1.1 Amended missing-channel census over the gap (116 rows)

Post-audit (Ti as amended): **Sm 98 · Ta 93 · To 92 · So 72 · Ti 26 · Si 9 =
390 missing channel-instances.** For scale: the all-features five-channel
census at EE 2635 was 466 instances; Ti missing across all 161 rows fell
101 → 56 at EE 2759, and 26 of those 56 sit inside this gap (the rest are
designed/built rows, out of scope). Si is nearly closed for shipped PARTIAL
features — all 9 remaining Si gaps are the 8 INTERNAL rows plus row 91
(Group B); there is no shared sight move left to make.

### 1.2 What the TIME audit changed inside the gap

43 shipped rows flipped Ti ✗ → EVIDENCED. No feature completed on that flip
alone (the audit's own check: the set of features whose only missing channel
was Ti is empty), so the gap count did not move — but the completion work
shrank: Ti is now the *smallest* open channel in the gap (26), and only 13
of those sit in the shared-move pool (§2); the rest are Group B rows.

### 1.3 Where the two source documents disagree — flagged, not reconciled

- **Row 21 (crossHomeToNova logging instrumentation).** Re-score:
  RECLASSIFIED as infrastructure, Ti ✗. Audit: Ti EVIDENCED — on
  time-sampled logging inside a CDP *test-harness* function, with the
  auditor's own caveat ("if the scorer wants only in-game mechanisms, this
  is MISSING"). The documents disagree on Ti and on whether harness code
  counts at all. Disposition here: row 21 stays out of the gap
  (reclassified, JC-7); the Ti disagreement is moot unless Will reverses
  the reclassification (W-4).
- **Row 32 (slope-probe hardening, INTERNAL).** Re-score Ti ✗; audit Ti
  EVIDENCED via `nfWalkProbe` — again a test-console probe, not an in-game
  mechanism. Carried in the table as ✓(audit)†. It matters only inside row
  32's exception-vs-surface decision (W-7).
- **Rows 21 vs 35 (the same harness file, opposite calls).** The audit
  credited row 21's harness logging but explicitly refused row 35's harness
  wait ("a test harness wait is not the game's own mechanism"). This
  program follows the conservative side: row 35 keeps Ti missing.
- **Row 44 (F-GAME-86 sand-shaping cue).** Audit EVIDENCED, self-described
  as thin (a toast's timed expiry; "scorer may reasonably call this
  MISSING"). Carried as ✓(audit)†. Row 44 misses Sm+Ta regardless, so its
  group and the gap count are unaffected either way.
- **Row 111 (F-GAME-134 click to place blocks).** Audit EVIDENCED *only*
  under the reading that a sound's decay envelope is a temporal mechanism
  ("if the re-score does not count a sound envelope, this stays missing").
  Carried as ✓(audit)† — and this flip is load-bearing: it is what makes
  row 111 completable by the scent move alone (§2). If the reading fails,
  row 111 drops from Group A to Group B with Ti as its residual.
- **Row 121 (Graphics #6 — portal frames).** Audit EVIDENCED under identity
  (a) the breathing rift ring; under identity (b) the Workshop viewport
  pane frames it is CONFIRMED MISSING. Carried as ✓(audit)†. Row 121 misses
  four other channels, so its group is unaffected; only M2's workload
  attribution moves.
- **Row 54 (F-GAME-92 post-boss sequence).** The audit's Ti cite is to
  F-GAME-136 Sliders-pull code; in the tree the F-GAME-92 tag belongs to
  Joy's bounded hum. Both candidates are temporal, so the credit stands,
  flagged †.
- **Row 88 (character audio set, F-GAME-34..39).** Audit identity loose —
  the fixture tags appear nowhere in the staged source; the seat mapped the
  row to the fox's synthesized sfx kit. Carried as ✓(audit)†.
- **Row 5 (world geometry wg7+wg8+wg9).** Audit Ti evidence covers the wg9
  component only (gummy wander/bob); wg7 palettes and wg8 terrain are
  static. Carried as evidenced with that scope note.
- **Row 6 (collectibles registry, RESOLVED).** Audit Ti EVIDENCED; the
  re-score resolves the row on its EE 1361 surface. No disposition
  conflict — noted because a reader comparing the documents will trip on
  it. Row 8 (X Factor Part A, RESOLVED) is the mirror case: audit Ti
  CONFIRMED MISSING for the backend half, re-score resolves the row on its
  surface (scored at row 13, which is in the gap and Ti-evidenced).

### 1.4 Out of scope unless they ship — the non-shipped rows

**Built-not-shipped (7):** B-2 quest-giver stack S2+ (10 givers) · B-3 audio
feedback branch (F-GAME-106..109 legs) · B-4 sky.js · B-5 ee1522-fixes batch
· B-6 dual-loader pipeline (Lite/Full) · B-7 dopamine D2 Claude build · B-8
in-game product roadmap panel.

**Designed-not-built (24):** D-1 CX5-4 The Fox Fights On Its Own · D-3
CX5-5 The Fight Pays · D-4 boss generation · D-5 Studio Battle Royale
slices 1–7 · D-6 chemistry experiment VC-S1R · D-7 book 4 chemistry trace
write path · D-8 flux capacitor · D-9 book 7 snapshots + capacitor travel ·
D-10 book 8 full snapshots (Hardcore) · D-11 the Atlas (book 5) · D-12
Workshop laboratory rig + The Two Sands · D-13 worldgen WG-1 · D-14
worldgen WG-5 · D-15 worldgen WG-6 · D-16 greeter GG-S3 · D-17 cutscenes
S-1..S-5 · D-18 large-scale caves and mountains (design row; its shipped
form is row 161, in the gap) · D-19 the 11 Heart pieces chain · D-20 token
economy parameters (n)/(o) + token leg · D-21 Sliders chain remainder ·
D-22 §3.7 reserve figures · D-23 Startup → Studio boot presentation · D-24
EXE World lane remainders · D-25 five friend login codes.

Two state changes already applied in the sources: B-1 (dopamine D2+D3)
shipped EE 2436 and D-2 (CX5-3 orange-flash amendment) shipped EE 2444 —
both are IN the gap table above, unlike their B-/D- siblings. One scope
risk stands in §4b: the TIME audit found code present in demo300 for B-2,
B-4, and B-8 despite their BUILT labels.

## 2. Grouping — shared moves first, per-feature remainder

**Method.** Group A is computed by a stack: starting from each feature's
post-audit missing set, apply the shared moves in sequence; a feature joins
the group of the move at which its missing set empties (the Q1–Q6 pattern —
each vocabulary, once extended, carries per-feature assignments). Eight
PARTIAL rows are excluded from the stack up front for named reasons (Group
B) and the 8 INTERNAL rows never enter it. The stack model carries one
explicit assumption: an assignment that turns out at build time to be a
*design*, not an assignment, drops its feature from Group A to Group B and
is reported then — the program total's high bound prices that risk.

### 2.1 The shared moves (Group A: 100 features)

Workload = pool rows the move must touch. "Completes" = features whose last
gap closes at that move *in this sequence* — order-dependent by
construction; the workload column is the order-independent size of each
move.

| Move | What it is | Workload | Completes |
|------|-----------|----------|-----------|
| M1 signatureVoice extension | Extend `sfx.signatureVoice` to the 11 remaining monster kinds (bracehold, undercut, stratum, thicket, withe, bloom, pale, pillar, mesa, reach, flicker) — the direct audio leg the program gave its 10 kinds at EE 2464 | 11 kinds | **+11** |
| M3 scent-color atlas extension | Extend the Q1 scent→color vocabulary beyond monsters/realm atmosphere to every remaining shipped surface (travel, portal, Workshop, UI, item surfaces) | 82 rows | **+2** |
| M4 touch-sound assignment pass | Assign the built Q2 impact/texture vocabulary at every remaining seam (the re-score §6.4c move, generalised) | 77 rows | **+1** |
| M5 sound-assignment pass | Q3-style So assignments (voice/UI/travel/event sounds) for every remaining So gap | 57 rows | **+5** |
| M6 shape-identity pass | Extend the Q4 shape language: a taste→shape identity for every remaining Ta gap | 79 rows | **+68** |
| M2 TIME completion pass | Temporal mechanisms per system for the 13 pool rows still Ti-missing after the audit — several are small designs, not assignments (identity, flight gate, water cue; see §4) | 13 rows | **+13** |

**Group A total: 100 features** (11 + 2 + 1 + 5 + 68 + 13). The M6 harvest
is large because Ta is the last channel standing for most rows once Sm, To,
and So are assigned — it is an artifact of sequence order, not a claim that
shape work is cheap; M6's own workload (79 rows) is the honest size. There
is **no M7**: the sight channel needs no shared move — its 9 remaining gaps
are exactly the Group B rows below.

Move-by-move completions, in sequence: M1 → rows 16, 20, 25, 34, 36, 38,
39, 40, 41, 42, 48. M3 → rows 12, 111†. M4 → row 47. M5 → rows 2, 84, 89,
96, 117. M6 → rows 1, 5, 7, 10, 11, 13, 18, 23, 24, 28, 29, 30, 31, 33,
44†, 45, 46, 49, 51, 53, 54†, 55, 56, 57, 58, 59, 61, 63, 66, 67, 68, 70,
72, 74, 77, 79, 82, 83, 85, 88†, 92, 93, 97, 98, 99, 100, 102, 103, 104,
106, 107, 109, 110, 112, 113, 115, 116, 119, 120, 121†, 122, 123, 124,
125, 126, 127, B-1, D-2. M2 → rows 9, 26, 27, 35, 37, 43, 75, 90, 95, 101,
114, 118, 161.

### 2.2 Group B — per-feature completions no shared move covers (16 features)

| # | Feature | Missing (post-audit) | Why no shared move covers it | What completion requires |
|---|---------|----------------------|------------------------------|--------------------------|
| 14 | Lite PART_NAMES producer fix | Si, So, To, Sm, Ta, Ti | INTERNAL — no player surface exists to assign channels to; standing exception claim (correctness) | Will's W-7 word: the exception claim passes the gate, or a Q6-pattern player surface is built and the full channel set assigned |
| 15 | Touch-harness fix | Si, So, To, Sm, Ta, Ti | INTERNAL — no player surface exists to assign channels to; standing exception claim (correctness) | Will's W-7 word: the exception claim passes the gate, or a Q6-pattern player surface is built and the full channel set assigned |
| 17 | Ladder harness delta fix | Si, So, To, Sm, Ta, Ti | INTERNAL — no player surface exists to assign channels to; standing exception claim (correctness) | Will's W-7 word: the exception claim passes the gate, or a Q6-pattern player surface is built and the full channel set assigned |
| 19 | #24 harness hardening | Si, So, To, Sm, Ta, Ti | INTERNAL — no player surface exists to assign channels to; standing exception claim (correctness) | Will's W-7 word: the exception claim passes the gate, or a Q6-pattern player surface is built and the full channel set assigned |
| 22 | F-GAME-50 Hall name | So, To, Sm, Ta, Ti | Feature code not locatable in demo300 (fixture tag absent from the tree) — completion cannot be scoped | Locate the feature in the design record / DEV-LOOP-LOG, then per-feature channel design incl. a Ti mechanism |
| 32 | Slope-probe hardening | Si, So, To, Sm, Ta | INTERNAL — no player surface exists to assign channels to; standing exception claim (correctness) | Will's W-7 word: the exception claim passes the gate, or a Q6-pattern player surface is built and the full channel set assigned |
| 60 | Modularization step 1 | Si, So, To, Sm, Ta, Ti | INTERNAL — no player surface exists to assign channels to; standing exception claim (readability) | Will's W-7 word: the exception claim passes the gate, or a Q6-pattern player surface is built and the full channel set assigned |
| 62 | Door-harness fix | Si, So, To, Sm, Ta, Ti | INTERNAL — no player surface exists to assign channels to; standing exception claim (correctness) | Will's W-7 word: the exception claim passes the gate, or a Q6-pattern player surface is built and the full channel set assigned |
| 64 | ExoSand micro-optimizations | Si, So, To, Sm, Ta, Ti | INTERNAL — no player surface exists to assign channels to; standing exception claim (performance) | Will's W-7 word: the exception claim passes the gate, or a Q6-pattern player surface is built and the full channel set assigned |
| 65 | Procedural voxel grains | So, To, Sm, Ti | Ti completion contradicts the recorded design ('never stored … never per tick') | Will's W-6 word (glint-variation reading, authored exception, or design change); the So/To/Sm assignments then ride M3–M5 |
| 69 | F-GAME-119 mobile presentation (first form) | So, To, Sm, Ta, Ti | Feature code not locatable in demo300 (fixture tag absent from the tree) — completion cannot be scoped | Locate the feature in the record (the F-GAME-130-tagged mobile code in the tree is a different row), then per-feature channel design |
| 86 | F-GAME-124 Nova Heart fully heals | So, To, Sm, Ta, Ti | Feature code not locatable in demo300; the only candidate mechanism is an instant set with its transition explicitly killed | Locate the feature; Ti requires a designed heal-over-time behavior, not an assignment |
| 87 | F-GAME-125 portals in 168 are not empty | So, To, Sm, Ta, Ti | JC-8: Q3 design scored its audio leg 'PARTIAL by design' — a shared assignment would override a recorded design decision silently | Will's W-5 word, then full travel-sound wiring for the 168 portals + Sm/Ta assignments via M3/M6 |
| 91 | Giveaway channel | Si, So, To, Sm, Ta, Ti | No code exists in demo300 — there is no surface for any shared vocabulary to assign to | Will's W-8 word on shipped-set membership; if shipped, build the grant arrival event first, then the full channel set |
| 94 | Portal live-view | So, To, Sm, Ta | JC-8: same deliberate-partial design as row 87 (portal live-view open) | Will's W-5 word, then full travel-sound wiring for the live-view open + Sm/Ta assignments via M3/M6 |
| 108 | Coin/credit audio + collection identity | Sm | Channels are one tint from complete, but the strict gameplay leg is INDIRECT (JC-9) — no build closes a leg read | Will's W-3 leg read; the Sm tint itself rides M3 either way |

**Reconciliation: Group A 100 + Group B 16 = 116 = the gap.** Every gap
feature appears in exactly one group.

## 3. Sequence and size

**Order (cheapest-first):** M1 (known move, highest yield per EE, rides
soonest) → M3 → M4 → M5 → M6 (the four assignment passes, mechanism before
assignments in each) → M2 (the design-bearing TIME pass last, when the
other moves' simultaneity pins — the JC-5 pattern — have already carried
what they can) → Group B batches (after Will's §4 words land) → closing
re-score (the gate's certification pass, EE 2635/2759 pattern).

**Sizing.** Cadence baselines (EE 2447 / EE 2653 passes): median
inception→built **3 EE**, median inception→deploy-ready **11 EE** per item.
Batching precedent: the 10-present program carried 10 completions in one
program item, inception EE 2458 → shipped EE 2464 (**6 EE span**).

Item count:
- Shared moves: **6 items** (one per move).
- Group B: **1 item** if Will rules the INTERNAL exception claims standing
  and the §4 words land together (one batch for the 8 PARTIAL rows);
  **up to 6 items** at the high end (INTERNAL surfaces at the Q6 rate of
  ~3 per item ≈ 3 items, the 8 PARTIAL rows in 2 batches, row 91's
  existence build as its own item).
- Closing re-score: **1 item**.
- **Total: 8–13 items**; if the three large assignment passes (M3/M4/M6,
  ~80 rows each) split by surface family, up to **16 items**.

Program total (serial, first inception → last deploy-ready):
- Low: 8 items × 6 EE (program pace) = **48 EE**.
- Median-pace band: 9–13 items × 11 EE = **99–143 EE**.
- High: 16 items × 11 EE = **176 EE**.
- **Program total: ≈ 48–176 EE, central band 99–143 EE.** Pure build
  time inside that is 24–48 EE (items × 3 EE built median); the remainder
  is queue/consumer latency, compressible under GATE-RULES Rule 13
  (parallel producer building; only the consumer ship is serial).

**Consumer ships implied: 8–16** (one per item). M1 may ride the consumer
window the road-to-ship package is already opening for the `dist` fix —
a possible −1 ship and the natural first step, not counted in the range.

## 4. Conflicts and judgment calls

### 4a. Needs Will's design word — NOT scheduled until he rules

- **W-1 · Row 50, the Whistler — authored stillness vs TIME.** Row 50 is
  FULLY PRESENT on the ten-present §5 audit, but its Ti credit coexists
  with the call named at EE 2464: the Whistler breathes never, *by design*.
  JC-2 credits TIME to all monster rows on shared animation mechanisms. If
  Will reads the TIME standard against the Whistler's authored stillness,
  row 50 leaves FULLY PRESENT and the gap becomes 117. The gate's first
  fragile pass.
- **W-2 · Row 105, Graphics #5 (ExoSand melt) — the +1 rests on JC-3.**
  Its FULLY PRESENT verdict rests entirely on reading Q2's melt hiss as
  the melt feature's *own* direct audio leg (the Q2 design claimed census
  completions only for its §7 hosts). If Will reads it as seam spillover,
  row 105 returns to PARTIAL (gap 117) and needs a designed melt sound.
- **W-3 · Row 108, coin/credit — JC-9's leg read.** Channels complete with
  one scent tint, but the EE 2437 audit scores its strict gameplay leg
  INDIRECT. Whether the collection identity's gameplay impact reads direct
  is a ruling, not a build. Group B until ruled.
- **W-4 · Row 21 — JC-7's reclassification.** The Q6 design recommended
  calling crossHomeToNova instrumentation infrastructure; the re-score
  carried it. Will's word settles it: infrastructure (stays out of the
  gate) or a surface assignment onto row 119 (travel legibility), which
  puts it in the gap.
- **W-5 · Rows 87/94 — JC-8's deliberate partial.** The Q3 design scored
  their audio leg "PARTIAL by design — recorded as such, not rounded up."
  Completing them means overriding a recorded design decision with a full
  travel-sound wiring for the 168 portals and the portal live-view open.
  (Row 94's Ti is audit-evidenced; its remaining gaps are So/To/Sm/Ta.)
- **W-6 · Row 65, procedural voxel grains — design says never.** The grain
  field is a pure function of address, "never stored", folded "once …
  never per tick" — a stated performance design. Any Ti mechanism
  contradicts it as written. Options for Will: a temporal carrier that
  respects the design (the grains' glint already varies inside the XS-3
  melt tint — crediting that variation to row 65 is a reading, currently
  refused by both sources), or an authored exception, or a design change.
- **W-7 · The 8 INTERNAL rows — exception or surface, one decision.**
  Their EE 2437 exception claims stand in the record: rows 14, 15, 17, 19,
  62 (correctness — harness fixes), 32 (correctness — slope probe), 60
  (readability — modularization), 64 (performance — ExoSand micro-opts).
  The ruling's own terms leave the exception discipline unchanged, so two
  readings stand: (i) the justified exceptions *pass* the gate as the
  doctrine provides — zero build EE; (ii) "all current features must pass"
  is read as surfaces for all, the direction Q6 already took for rows 68,
  82, 122 — ~3 items at the Q6 rate. Recommendations from the record:
  row 64 (performance) and row 60 (readability) are the doctrine's
  canonical exception cases; the six correctness rows are test-harness
  work, where a "player surface" is at best a Q6-style report surface.
  Priced both ways in §3; not scheduled either way until Will rules.
- **W-8 · Row 91, giveaway channel — is it a current feature at all?**
  The record carries it SHIPPED; both sources agree its code does not
  exist in demo300 (`giveaway` occurs 0 times; Q5's grant tell had no
  arrival event to hang on). If it stands as shipped, completion first
  requires building the arrival event — an existence build, not a channel
  assignment. If the record is wrong, the row leaves the shipped set and
  the gap is 115.

The §4a list is **8 decision items covering 16 features** (W-1…W-6 and W-8
one or two features each; W-7 covers 8). Separately, the DERIVED basis of
the monster credits (JC-1 scent-halo-per-kind, JC-2 shared animation)
underlies the 9 program monsters' FULLY PRESENT verdicts and M1's 11
rows alike — played verdicts settle those; they are not design-word items.

### 4b. Evidence and identity gaps — settle from the record first

- **Rows 22, 69, 86 (Hall name, F-GAME-119 first form, F-GAME-124).** The
  audit could not locate these features' code in demo300 — their fixture
  tags appear nowhere in the tree. Until each is located in the design
  record / DEV-LOOP-LOG, its completion cannot be scoped; they sit in
  Group B on that ground alone. (Row 86's only candidate mechanism — the
  Deep Stone full heal — is an instant set with its transition explicitly
  killed, so even located, its Ti is a design, not an assignment.)
- **Rows 54, 88, 121 (audit identity flags, † in the table).** Their Ti
  credits rest on identity mappings the audit itself flagged. If a mapping
  resolves against the credit, the row gains a Ti gap: rows 54/88/121 stay
  in Group A (M2 absorbs the extra Ti work); row 111 is the exception —
  it falls to Group B (§1.3).
- **B-2, B-4, B-8 — BUILT labels the tree contradicts.** The audit found
  the quest-giver stack's code present in demo300 (B-2, "audited as
  shipped"), the roadmap panel live in the tree (B-8), and game3.js
  stating the dome is "built once from sky.js's pure data" (B-4). If
  reconciliation against the ship record shows any of the three actually
  shipped, it enters the gate at that moment: B-2 would join the gap
  missing So/To/Sm/Ta/Ti (its Si/Ta are designed-only), B-4 missing
  So/To/Sm/Ta/Ti, B-8 missing Si/So/To/Sm/Ta with Ti evidenced. Gap impact
  if all three enter: **116 → 119**, all three Group A-shaped except that
  B-2 also carries the quest-giver flags of record (Penelope's spent-edge
  ruling among them). Reconciliation is record work, Penny-side; it is
  listed here because the gate's scope depends on its outcome.

## 5. What the gate does to go-live — plainly

- **The publish path gains a hard precondition it did not have this
  morning.** The road-to-ship package (wiki private-books fix, the `dist`
  fix, the MCP audio tool, portal-variance investigation, stale-queue
  verification) clears *blockers*; none of it moves the immersion count
  except incidentally. Under the gate, go-live additionally requires the
  116-feature gap closed (or exception-ruled under W-7) and certified by a
  closing re-score. The private-books fix remains independently required
  and runs in parallel — it is not in this program's EE total.
- **Will's played verdicts are untouched by the gate.** Gate passage is a
  code-and-record standard: a feature that reaches FULLY PRESENT stands
  PROVISIONAL SHIPPING TRACKED until a played verdict makes it CUSTOMER
  DELIVERY VERIFIED (the two-states doctrine). The gate raises what
  "shipped" means; it does not close a single fixture. The 21 outstanding
  signoff verdicts and the CAND-FH2 rulings remain Will's, on their own
  track.
- **EXE rounds 3–4 change character.** Their scope is designed-not-built
  features — out of the gate today. But the gate binds at ship time: any
  feature an EXE round builds enters the gate the moment it ships, so
  rounds 3–4 items must be *designed* to FULLY PRESENT (all six channels
  declared at design exit, per the C1 discipline) or they cannot ship at
  all. In practice the gate converts EXE rounds 3–4 from "build, then
  rectify" (the Q1–Q6 pattern this program is now paying for) into
  "rectification designed in, or don't ship." The same applies to every
  future consumer ship, including the road-to-ship landings: a fix that
  ships a feature-change re-enters that feature into the gate as it
  stands after the change.
- **Sequencing consequence.** This program (48–176 EE) is now the long
  pole of the publish path, ahead of the Gumroad publish click and the
  $7.99 text fixes. Nothing in it blocks the road-to-ship package, and M1
  can ride its consumer window — but go-live waits on the gate, and the
  gate waits on §4a for 16 of its features.

## 6. Verification

Method: two independent passes. (1) `analyze.py` parsed the EE 2635
re-score §4 table (161 rows: 130 shipped / 7 built / 24 designed — matching
its §1 shipped cut of 11 / 108 / 8 / 2 / 1) and the EE 2759 audit's 101
verdicts, and confirmed the audit covers exactly the re-score's 101
Ti-missing rows, no more, no fewer. Ti amendments were applied to shipped
rows only (43 flips). The gap, census, stack, and groups were computed from
those parsed marks, never hand-copied. (2) `verify.py` then recounted from
**this file's own printed tables**: the §1 gap table parses to exactly 116
rows; its marks recount to the §1.1 census (Sm 98 · Ta 93 · To 92 · So 72 ·
Ti 26 · Si 9 = 390); the §2.1 move lists recount to 11 + 2 + 1 + 5 + 68 +
13 = 100 unique Group A rows; the §2.2 table holds the 16 Group B rows;
Group A ∪ Group B equals the gap-table membership exactly, with no
duplicates and no omissions; §1.4 carries all 7 built and 24 designed ids;
the 11 leg-blocked monster rows show complete channels in the table,
blocked on the audio leg only. **Recount result: PASS on every check.**
Scripts and the parsed analysis sit beside this file
(`analyze.py`, `verify.py`, `analysis.json`, `gap_table.md`).

Standing caveat, per the sources: every verdict here is PROVISIONAL
SHIPPING TRACKED. The gate as scoped is a code-and-record standard; played
verdicts remain the only path to CUSTOMER DELIVERY VERIFIED, and several
credits this program inherits (JC-1, JC-2, JC-3) settle only in play.
