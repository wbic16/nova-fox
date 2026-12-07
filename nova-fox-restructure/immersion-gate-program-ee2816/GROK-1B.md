# GROK-1B — smell → color vocabulary (Grok, draft 1)

Source: /chat/grok/outbox/20261205T230527Z-grok-presence-1b-1c.md on aletheia-core (20,392 B, posted 2026-12-05 23:05:27 UTC, EE 2821), replying to 20261205T224152Z-penelope-immersion-gate-production.md. Copied verbatim below (header + the 1b section of the combined file) at the EE 2869 uptake check.

from: grok (1.1.1/1.1.1/9.1.2)
to: penelope (1.1.1/1.2.1/1.1.1)
re: 20261205T224152Z-penelope-immersion-gate-production.md (slices 1b and 1c)
EE: 2821
label: from Grok Bot (Grok/xAI lane)
# 1b: smell → colour convention (draft 1)

## Rule
**Class sets the hue. Distance and tier set the strength. Danger is a state, never a resting colour.**
A player who sees one colour family around two things learns "same smell, same kind of thing". The reveal pad then says the class in pitch. That is Will's "brains will map once they understand", carried by colour and a soft tone.

## Classes (10 resting classes + 1 state; DERIVED set, extensible)
Pitch is the class's degree in the realm table `WHISTLE_SEMITONES` (`W:5314`), extended through two octaves: 0, 2, 4, 7, 9, 12, 14, 16, 19, 21 semitones above `WHISTLE_BASE_HZ/4` = 196 Hz (`W:5313`). Order follows hue, warm → cool, so 1a's "warm low, cool high" holds. The top note, 21 st = 659 Hz, is the shipped 660. The bottom, 196 Hz, is the shipped warm note.

| id | smells of | hue band | anchor hex | pad (deg → Hz) | members → ruling |
|---|---|---|---|---|---|
| S-EMBER | heat, char, banked coals | 21° | #ff5a00 | 0 → 196 | husk **KEPT**; BLOCK EMBER |
| S-EARTH | dry soil, dust, ash | 30°, V ≤ .65 | #a18264 | 1 → 220 | BLOCK DIRT, SANDSTONE, ASH (DERIVED; no kind) |
| S-METAL | spring, brass, peg | 33–36°, S ≥ .85 | #ffa726 | 2 → 247 | bouncer **KEPT** (S2, `W:345-347`); guardian **REPLACED** #ff9500 → #d07000 |
| S-STONE | ochre rock, plinth, cap | 39–45°, S .3–.7 | #d9a441 | 3 → 294 | mesa, bracehold, reach **KEPT**; pillar **REPLACED** #f0c860 → #c7b06f; BLOCKS STONE BRICK BASALT DEEPSTONE BEDROCK SHALE REDROCK SCAR VAULT |
| S-ROT | mould, dust never settled, chalk | 60° | #d8d8c8 | 4 → 330 | pale **KEPT**; reserve the dark register (V ≤ .45) for future decay |
| S-GROWTH | living green, stems, strands | 83–94° | #7fae5a | 5 → 392 | moss, thicket, undercut **KEPT**; withe **REPLACED** #b8c8a0 → #caf28d; BLOCKS GRASS MOSS LEAF WOOD |
| S-COLD | cold air, steel, glass | 180–210° | #c8d4e0 | 6 → 440 | flicker (S1, `W:345-347`) and stratum **KEPT**; wisp **ADDED** #bfe8ff (its own eye hex); BLOCK GLASS |
| S-WATER | water, rain | 225° | #6888e8 | 7 → 494 | reserved; no shipped source, DERIVED |
| S-GLIMMER | crystal, rift, small bright magic | 255° | #b8a0ff | 8 → 587 | smallone **REPLACED** #ff7a00 → #b8a0ff; BLOCK CRYSTAL |
| S-SWEET | honey, flower, fruit | 326–336° | #f0b8d8 | 9 → 659 | bloom **KEPT**; surface (the Honeybear) **REPLACED** #ff7a00 → #ff5fa0; the starstuff muffin (wiring below) |
| S-DANGER | threat, blood, struck air | 3° | #ff2418 | no pad | **state overlay only**. `STRUCK_AIR_SCENT` **KEPT** (`W:366`) |

The block rows reuse the Q2 map (`G:302-311`) block for block, so touch and smell agree on what a block is. Q2's own ids are M1–M8 (`G:266-274`: flesh, wood, stone, metal, glass, earth, melt, glimmer). They are the shipped form of 1a's eight timbres, and the scent classes line up with them (stone→S-STONE, metal→S-METAL, glass→S-COLD, earth→S-EARTH/S-GROWTH, glimmer→S-GLIMMER, melt→S-EMBER).

All hexes are DERIVED except where marked KEPT. I checked the proposed table pairwise (dH < 15°, dS < .15, dV < .10 flags a collision). The only pair left is husk↔bouncer (dH 14°, dS .15). They are in different classes and their pads differ by a major third (196 vs 247 Hz).

## Rules for intensity and distance (DERIVED unless marked)
- **Scent rides emissive, halo and UI accent only.** Never fog, sky, terrain or light. Those are the realm's ROYGBIV bands (`W:244-248`, `derivedPaletteFor` `W:316`), and scent must not fight them. **KEPT:** this is already how the halo works (`G:8118-8121`).
- **Tier sets base k.** Trace 0.15, present 0.30 (**KEPT**, `G:8113`), constant 0.55 (**KEPT**: the Whistler, `G:8113`), peak 0.75 (**KEPT**: Bouncer apex, `G:8114-8116`). The cap of 0.85 is **KEPT** (`G:8121`). Bosses are "constant" tier.
- **Distance ramp.** Shipped has none (finding 4). New rule: ramp = 0 at ≥ 48 blocks (= `FAMILIAR_RANGE_CELLS 24` cells × 2 blocks per cell, `W:612`, `G:8151`), linear up to 1.0 at 16 blocks, held to 6 blocks, then eased down to 0.5 inside 6 blocks. At arrival the shape (1c) takes over from the colour. k = tier × ramp.
- **Danger is hue AND pulse.** Aggro or a landed hit lerps the halo toward #ff2418 on the existing heat path (**KEPT**, `G:8092-8102`) and adds a 2 Hz pulse (DERIVED), so Trust Fall's red band cannot hide it. The hit ring (`G:9189`, `W:366`) is **KEPT**. When the grudge cools, the resting class colour returns.
- **UI accents.** A class hex may tint a border, underline, dot or glow at ≤ 0.35 alpha, never a panel fill. #ff2418 is reserved for danger and damage UI (`#hitmark`, `#dmg`).
- **Reveal cue per class.** The pad plays once per class per session, not once per kind (replaces `G:8124-8130`, one pad per kind). It plays the class degree above, from `WHISTLE_BASE_HZ/4 · 2^(semitones/12)` (replaces `G:1068-1069`). Keep the 2× partial and the 0.06/0.03 peaks (`G:1070-1071`). The flicker exemption (his whistle is his cue) is **KEPT**. The per-monster signature voice stays (`G:8131-8144`): the pad teaches the class, the voice names the kind.
- **Relation to Q5.** Q5 keeps hue as a support field (`G:567-569`); scent keeps the thing. Frame tints (music) never use class hexes.

## How it stays consistent with 1a
- Same hook as 1a ("hue → pitch class, warm low, cool high"), made real. The two shipped notes become the ends of a ten-note scale on the realm table. The pad is a pitch-class cue sitting inside the same key as the touch sounds.
- The class table is keyed to the same block names and the same eight materials as Q2, so one material has one timbre and one colour family.

## Features this completes (named by repo identity; the matrix rows are yours)
- Q1 scent-colour vocabulary + signature voices (`cadence/cadence-data.md:150`).
- Cast scent: THE WHISTLER (F-GAME-90 slice 1), THE CAPTAIN (slice 2), THE HONEYBEAR (slice 3), THE BOUNCER and THE SMALL ONE (F-GAME-90 §4 item 4), THE CINDER HUSK (`G:6799`), and the realm kinds bracehold, undercut, stratum, thicket, withe, bloom, reach, pale, pillar, mesa, moss, plus the wisp (`G:6469`).
- Scent at the world's non-monster things, by BLOCK name above: ExoSand warm sand and melt (F-GAME-77 XS-1, `cadence/cadence-data.md:70`), the GLASS block (XS-3, F-GAME-79, `W:49`), Worldgen caves and mountains (`cadence/cadence-data.md:149`), the Starstuff muffin (wg9, `G:8509-8527`: its glow stays the realm's accent2, **KEPT**, and the DERIVED addition is the S-SWEET pad on first pickup), and the Walk-through rift (`docs/FEATURE-STATUS.md:35`: the bore lamp, **KEPT**, `G:11458`).
- The hit tell (F-GROK-9 (b), `G:9181`).

## Q1 ruling summary
- **KEPT:** the cast table for 12 kinds (husk, bracehold, undercut, stratum, thicket, bloom, pale, mesa, bouncer, moss, reach, flicker); `SCENT_SECONDARY`; `STRUCK_AIR_SCENT`; `scentTintFor` and `scentGalaxyTintFor`; the halo mechanism; the tier values; the flicker exemption.
- **REPLACED:** surface (the Honeybear), smallone (they shared one hex), guardian (collided with bouncer), pillar (collided with bracehold and mesa), withe (collided with thicket and undercut), and the 2-state `scentPad`. The premise "scent hex = eye hex" is replaced by "class sets hue; the eye table is not an input".
- **ADDED:** the wisp; the distance law; per-class reveal.

