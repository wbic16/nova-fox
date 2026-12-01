# Requirements batch — EE 1087 (Will, 2026-11-27 06:47 CST)

Will's direction: "look at feedback for Nova Fox so far, pick 5 features to
improve, from our current baseline. mutable subspace geometry being a new
concept. write down the requirements here. we'll review and then discuss
before dispatching the new producer/consumer method"

STATUS: APPROVED — window CLOSED by Will, 2026-11-27 06:50 CST (EE 1088):
"go ahead with that plan, Penelope. as you wish." Dispatch proceeds under
the producer/consumer model: Feature 1 dispatched first as a producer to
merge-request; Features 2–5 queued in DEV-LOOP-LOG in stack order behind
it. Open questions on Feature 1 (who may edit, budget, decay, conflicts)
were not ruled — the producer builds the ruled core and records the open
questions in its design record; defaults stay conservative (no decay,
record order as truth) and are flagged in the merge request for Will.

Baseline (EE 1087): exo head demo41 (gate 1 + gate 2 + roadmap panel,
landed, unshipped); staging holds demo35 (EE 1073, both gates) awaiting
Will's install + playtest; dev-loop Item #4 (G1 forms port) mid-pipeline.
Feedback of record: FEEDBACK-2026-11-22.md, FEEDBACK-1023.md,
FEEDBACK-1034.md, FEEDBACK-1037.md.

## 1. Mutable subspace geometry — NEW CONCEPT

The world already keeps three geometry-adjacent things in subspace:
gravity per realm (demo10), crafted wormhole tunnels (demo34, shared,
per-crafter per-pair replacement), and marks. The concept: **world
geometry itself becomes a subspace record.** Shaping the world writes
append-only geometry records to subspace; every client renders base
world + the record; the record is the truth, shared by all players,
persistent across sessions.

Requirements:
- New scroll: geometry, 1.1.1/1.1.9/1.1.1 in nova-phox-world (next free
  coordinate per SCROLL-REGISTRY). Append-only inserts via the gateway
  write path, inside its ~115/min budget discipline.
- One record per edit: realm, cell/region, delta (carve / raise / block
  type), crafter, timestamp. Replay in record order; a crafter's later
  edit to the same cell supersedes their earlier one (wormhole
  replacement precedent, generalized per-cell).
- Edit verbs are the existing ones: single-click carve (EE 1023 #8),
  chisel degrees, multi-block shaping sizes 1 / 2x2x3 / 3x3x2 / 4x4x2
  (2026-11-22 #4).
- Playability invariant (gravity precedent, Will 2026-11-26 20:27): an
  edit that would seal the hall route or strand a realm is refused at
  write time with a named reason. Protected cells: hall interior,
  spawn, the Deep Stone's cell.
- Wormholes and gravity keep their own scrolls and rules; geometry is
  the third sibling, not a merger.
- Probe: player A carves a trench; player B's fresh client renders it;
  kill/restart keeps it; a sealing edit is refused by name.

Open for discussion: who may edit (all players vs paid), per-player
daily edit budget, do edits decay, cross-player same-cell conflicts
(replay order as truth vs first-writer-wins).

RATIFIED (Penelope's judgement under Will's grant, 2026-11-27 06:55 CST,
EE 1088 — "use your best judgement, nova fox is how the wavefront
expands"; reversible by Will's word at any time): all players may edit
(shared-world precedent: wormholes, gravity); no per-player daily cap
beyond the gateway's ~115/min shared budget discipline; edits do NOT
decay (permanence is Will's own word for crafted world changes,
FEEDBACK-1034 addendum); cross-player same-cell conflicts resolve by
record order in replay.

## 2. Digging with a point — carved material is inventory

Feedback root: EE 1034 "no point to digging." demo34 gave pickups a
purpose; digging itself still yields nothing.

Requirements:
- Carving a block yields that block as inventory material, by block
  type (variation per 2026-11-22 #10).
- Placing a block consumes material and IS a geometry edit (Feature 1's
  write path — one mechanism, not two).
- Excess material sells into the coin economy at named per-type rates;
  Fork B faucets and rates elsewhere untouched; the purse/mint-floater
  visibility from demo34 carries the sale.
- HUD: material counts beside the purse. Field guide gains a material
  page with the sell rates (item-purpose precedent, demo34).
- Probe: carve → material rises; place → falls; sell → purse rises by
  the named rate.

## 3. Monsters, second pass — memory and terrain

Feedback roots: EE 1034 (threat/intelligence, first pass shipped
demo34), EE 1023 #3 (cute interactions AND aggro), 2026-11-22 #1
(despawn). Behavior only — no new monster types (that is the loop's
monster stream).

Requirements:
- Monsters path through the mutable world: around carved trenches,
  over placed blocks — they read the same geometry record the players
  write (Feature 1), so player shaping changes monster behavior.
- Packs remember: after losing the player, a pack searches the last
  known position briefly before dispersing (telegraphs and battle
  audio cues from demo34 unchanged).
- Unprovoked monsters keep cute idle interactions (EE 1023 #3's first
  half); red-on-attacked stays.
- Spawn/despawn hygiene: monsters despawn at range and respawn per
  realm rules — no permanent accumulation (2026-11-22 #1).
- Probe: a carved trench measurably changes a pursuing pack's path;
  an unprovoked monster idles cute; a broken-off pack searches, then
  disperses.

## 4. Fight skills, second tier — world skills

Feedback root: EE 1037 "need actual fight skills" — first tier shipped
demo35 (dash, charged strike, outward Ward). Second tier draws each
skill from an existing world system:

Requirements:
- Shaping strike: carve or place one block mid-fight as trench or
  cover, through Feature 1's edit path, combat-rate-limited so it
  cannot outpace the edit budget.
- Gravity feint: a brief personal gravity bias read from the realm's
  gravity state. Read-only — it never writes gravity; the
  once-per-day-per-realm shift rule is untouched.
- Flute snare: the spectral flute (2026-11-22 #6, shift-drag) slows
  monsters in earshot for a few seconds; costs the player's strike
  window while playing.
- All three remappable like tier 1; HUD skills line and field guide
  extend from live bindings; the dormant Lance is untouched.
- Boss re-probe after: competent scripted fox still wins on the
  mechanics, standing fox still falls (demo35's pair, re-run).

## 5. Realms with character — organic variation

Feedback root: the oldest unclosed theme — 2026-11-22 #16 "every level
is too similar — and it isn't organic enough," #10 block-type
variation, #27 distinct realms. demo35 fixed palettes and surfaces;
realm GEOMETRY is still samey.

Requirements:
- Per-realm generation character: density, verticality, and block-type
  mix differ per realm from parameters recorded in the world record,
  so every client generates the same realm (mutable-geometry
  precedent: shared state in subspace, not local randomness).
- Player geometry edits (Feature 1) layer over generation; generation
  never overwrites a recorded edit.
- The subtle traversal shift (EE 1023 #7) stays cosmetic — light and
  texture drift only; generated geometry is stable under it.
- Hall route exists and is verified in every realm (playability
  invariant, as Feature 1).
- Probe: per-realm block-mix fingerprints differ measurably; two fresh
  clients generate identical realms; the hall is reachable in all 10.

## Sequencing note (for the discussion, not a decision)

Feature 1 is the substrate the others lean on (2's placing, 3's
pathing, 4's shaping strike, 5's edit layering). Under the
producer/consumer model these become five producer items; 2–5 can be
designed in parallel but their merge requests stack behind 1's.
