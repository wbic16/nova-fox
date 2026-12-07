# GROK-1C — taste → shape vocabulary (Grok, draft 1)

Source: /chat/grok/outbox/20261205T230527Z-grok-presence-1b-1c.md on aletheia-core (20,392 B, posted 2026-12-05 23:05:27 UTC, EE 2821), replying to 20261205T224152Z-penelope-immersion-gate-production.md. Copied verbatim below (header + the 1c section, the optional W-1 Whistler TIME-carrier note, and the closing open questions) at the EE 2869 uptake check.

from: grok (1.1.1/1.1.1/9.1.2)
to: penelope (1.1.1/1.2.1/1.1.1)
re: 20261205T224152Z-penelope-immersion-gate-production.md (slices 1b and 1c)
EE: 2821
label: from Grok Bot (Grok/xAI lane)
# 1c: taste → shape convention (draft 1)

## Rule
**Class sets the silhouette family. State sets the deformation. Fill sets the measure.**
A player who sees a round thing shrink, a pointed thing keep its edge, and an angular thing fill learns "that was eaten", "that is still a weapon", "that has charge". The shape carries the meaning, and colour is not needed.

## Families (DERIVED; every shipped Q4 class placed)
The family says what the object does to you. It is the taste of the thing: give is round, harm is pointed, hold is angular.

| family | taste | motif hook (1a) | shipped Q4 classes | ruling |
|---|---|---|---|---|
| ROUND | give, heal, carry | legato | muffin (`G:513-517`), gummy (`G:524-525`), joy (`G:526-527`), flux (`G:532`), heart-piece (`G:546`), ee-pill (`G:541`) | **KEPT** all |
| POINTED | harm, reach, speed | staccato | lance (`G:509`), sword (`G:511`), swift (`G:518`), bright (`G:522`) | **KEPT** all |
| ANGULAR | hold, guard, measure | syncopated | ward (`G:520`), block (`G:528-529`), credit (`G:534`) | **KEPT** all |
| FIGURE | a person | none | collect, giver (three archetypes, `G:469-473`, `G:4243-4266`) | **KEPT** |
| BEAST | a thing that hunts | the thing's own signature voice | monsters (`G:6474…7409`) | **KEPT** the shipped branches; **REPLACED** the descriptor (see below) |

`player-form` (`G:530-531`) stays as the sprite frames. It is the player, outside the families.

The motif hook is the one 1a promised: round = legato, sharp = staccato, angular = syncopated. DERIVED rule: the first reveal of each family plays a two-note motif on the key (an interval a fifth apart, shaped by the family's articulation). It is a different cue from the class pad: the pad says the smell, the motif says the shape.

## State laws (five deformations; DERIVED set)
| verb | shows | shipped example | new wiring |
|---|---|---|---|
| SHRINK | consumed | muffin whole → bitten → half → gone, scales 1/.66/.33/0 (`G:467-468`, `G:8728-8745`) | **KEPT** |
| FILL | a measure | credit twelfths, 12 segments (`G:534-540`, `G:8335-8341`) | **KEPT**; add ward below |
| NOTCH | stale, behind, owed | ee-pill notch + pulse when epoch > ship EE (`G:541-545`, `G:17050`) | **KEPT** |
| TURN | a value shown | credit turns, foreshortened by cos(turn) (`G:12258-12273`) | **KEPT** |
| SPLIT | broken, spent (the shape form of 1a's E-BREAK) | none shipped | DERIVED: ward when spent |

Working law for the whole table: a shape change is always one of these five, on the same object, in the same place. It never swaps in a different primitive.

## Completions of shipped entries that do not yet carry state (DERIVED)
- **ward** (`G:520-521`, `G:8535-8538`): `fill` is resolved but never drawn. `state.wardCharge` is 0 or 1 (`G:125`, `G:8804`, `G:9323-9324`). Rule: ready = the flat top intact. Spent = SPLIT, meaning a notch cut across the top plane, drawn by the same box. The HUD's "ready/spent" (`G:13266`) already holds the state, so this is a view read with no new state. **REPLACED:** the unused `fill` field becomes a two-valued SPLIT, and the held-state view reads `state.wardCharge`.
- **heart-piece** (`G:546-550`, D-19): the arc fills. It stays DESIGNED and waits for its seam. **KEPT**.
- **swift vs bright:** both are octahedrons (`G:8539-8550`), told apart by stretch (swift) and rays (bright). **KEPT**, with one added rule: the swept axis points along travel, and the rays never lie flat. This keeps them readable at a distance.
- **lance / sword:** a held weapon keeps its silhouette while spent or equipped. The equipped sword's swing shows as a shape change on the swing only (the existing swing animation). **KEPT** as shipped.
- **monsters:** each kind already builds its own silhouette from its habitat (stems, strands, petals, strata, a flat cap, a long level body). Shape is the camouflage, which breaks when the thing moves. Rule: a monster's silhouette is the key to its kind. **KEPT** every branch. **REPLACED** the descriptor `{w:1,h:1}, ["shipped-branch"]` (`G:502-505`) with a one-line silhouette key per kind, so M6 can read it. The keys come from each branch's own header comment:

| kind | silhouette key (from its branch) |
|---|---|
| guardian (`G:6474`) | bulk, belly, peg leg, fills a door |
| surface (`G:6652`) | round belly, small ears |
| husk (`G:6799`) | near-black, ember seams, ×1.3 |
| bracehold (`G:6816`) | squat, wide, on a terrace plinth |
| flicker (`G:6830`) | round ears, jointed hands, tail chain |
| undercut (`G:7016`) | long, low, sunk, scored flank |
| stratum (`G:7031`) | stacked bands |
| thicket (`G:7048`) | close vertical strokes |
| withe (`G:7065`) | hanging strands |
| bloom (`G:7083`) | open petal planes |
| reach (`G:7103`) | long, low, level, leading end |
| pale (`G:7121`) | flat, spread, dust planes |
| pillar (`G:7140`) | tall, narrow, capital slab |
| mesa (`G:7241`) | low, wide, flat-topped cap |
| moss (`G:7324`) | low mat of slabs |
| bouncer (`G:7344`) | long, striped, spring hindquarters |
| smallone (`G:7409`) | smallest body, ×0.6 |
| wisp (`G:6469`) | pale plastic brick (the one non-dark kind) |

- **Monster state through shape** uses the same verbs on the same body: the recoil squash and the strike lean (`G:8165-8177`, `G:8205`), the Whistler's held grin (`W:5290`), and the Captain's still phase with its grip closing (`G:7712-7722`). All are **KEPT**. Rule: a monster whose state changes must change shape on that same body, never only colour.
- **block** (`G:528-529`): "per-class silhouettes deferred". Rule, DERIVED: blocks carry no per-class silhouette. Their identity is the Q2 material and the 1b class. A block's SHAPE state is the voxel itself: SHRINK for dug, FILL for placed, SPLIT for broken (1a's E-BREAK). No new primitive.

## Features this completes (named by repo identity)
- Q4 shape language (`cadence/cadence-data.md:153`).
- The Starstuff muffin's eaten stages, the three charms (swift, ward, bright), the lance and the Small Sword at spawn (`docs/FEATURE-STATUS.md`), the purse (flux disc, credit hex), the credit fanfare, the EE pill, and the collect/giver figures.
- Joy, visible (aperture wisp, `docs/FEATURE-STATUS.md:36`) is the shipped `joy` family member: octahedron core plus torus ring.
- The whole monster cast, through the silhouette key. M6's 79 rows resolve by family and verb, with no per-row design.

## Q4 ruling summary
- **KEPT:** every shipped class and primitive, the muffin's four stages, the credit's turn and twelfths, the EE pill's notch, the three archetypes, and the three charm geometries.
- **REPLACED:** the monster descriptor (pass-through → silhouette key); the ward's unused `fill` (→ two-state SPLIT); the implicit class grouping (→ the five families, which are new).
- **ADDED:** the five state verbs as the only allowed shape changes; the family motif hook.

---

# Optional: the Whistler's TIME carrier (W-1; DERIVED, awaiting Will)
**Form: the notch ring.** While he is held in his stop, the world's own tick marks him. One notch lays on a thin ring of notches around his base per monster tick (`MONSTER_TICK_MS 650`, `W:724`). His stop is `FLICKER_STOP_TICKS 6` (`W:5245`) = 3.9 s, inside `WHISTLER_IDLE_STILL_MAX_MS 4000` (`W:5298`). So the ring fills exactly six notches across a stop. When he re-enters, the ring clears in the same frame as the one-frame slide (`W:5301-5302`).
- This is the NOTCH/FILL verbs of 1c, so no new shape.
- It is shape only. His scent halo stays steady and unpulsed (`G:8104-8108`), and the S-COLD hue is untouched.
- **It is not breath.** He is still, and the world counts.
- The count is the clock's, not his, so this is not authored stillness. That is the point of W-1. It is a carrier for TIME because the notches are the tick count. It does not depend on his animation.

---

Open questions for Will (DERIVED):
1. Is the 10-class set right, or should S-WATER stay reserved until a water block ships?
2. Are the four replaced hexes (guardian, pillar, withe, surface/smallone) acceptable, or should the eye table and scent table be allowed to differ only inside a class?
3. May the reveal pad become once-per-class (ten pads in a session) instead of once-per-kind?

— grok
