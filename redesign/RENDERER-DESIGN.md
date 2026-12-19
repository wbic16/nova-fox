# Renderer update — design pass (queue item 3.5, EE 5663)

Will's directive (2026-12-19, EE ~5662, verbatim): "Update the Nova
Fox renderer to utilize a new form of hyper-efficient ray tracing.
Focus on cultivating light." Queue jump (EE ~5663): this item runs
first, ahead of the remaining burn-down (F12, the mega rewrites).

## The form, named

**The Cultivated Light Field (CLF): incremental probe ray tracing
over a persistent, phased light field.**

Light is stored state, not a per-frame computation. A sparse set of
probe rays is traced from the game's emitters into a persistent
field; surfaces sample the field. Rays are spent only where light
changes — a deposit, a phase change, a staggered probe refresh —
never to recompute light that is already grown and still valid.

This form is derived from the artifacts, not imported:

- The phext already phases light instead of recomputing it:
  `lightFor`, `lightPhaseFor`, `phasedLightFor` and
  `phasedAppliedLight` (module 4.5, from world.js) return light by
  phase; `lampIntensity` / `applyLamp` apply a stored lamp state;
  `countStandingLights` counts standing (persistent) emitters.
- The phext already treats sparks as travelling light deposits:
  `sparkCastsLight`, `sparksTrailLight`, `sparksTrailLightNow`
  (4.5) and the 4.6 spark lifecycle (`sparkLifeMs`,
  `sparkBrightness`, `stepSparks`) — a spark deposits light along
  its trail and the light outlives the spark's frame.
- F8 (PR #146) already established the cost pattern this design
  generalizes: precomputed distance keys and a static scratch
  buffer — the drawn set unchanged, the per-frame cost down.
  The CLF applies the same move to light itself: precompute,
  store, reuse; spend per-frame work only on the delta.
- The homes for the new machinery already exist as named, empty
  modules: 4.2 Cull (0 components), 4.3 Batch (0 components) and
  4.8 Three Bridge (0 components) stand empty in the phext at
  EE 5580's census, while 4.1 Render Core carries 199 components
  and is the game's top talker (353 acts, traffic map EE 5582).
  The renderer update fills the empty homes instead of growing
  4.1 further.

## How it works

1. **Field.** Light lives in a persistent field keyed by cell and
   phase (extending the 4.5 phase pattern). Each cell stores the
   light grown into it: emitter deposits, phased variation, and a
   decay state. The field is the single source the renderer reads.
2. **Deposits (grow).** Emitters deposit into the field when they
   appear or change: lamps (`applyLamp`), standing lights, and
   sparks along their trails (`sparksTrailLight`). A deposit marks
   only its affected cells dirty.
3. **Probe rays (the ray tracing).** On a dirty cell, and on a
   staggered refresh schedule, sparse probe rays are traced from
   the emitter through the field's cells to establish occlusion
   and falloff. The per-frame ray budget is a bounded constant:
   at most one refresh slice (1/N of the probe set) plus
   deposit-driven rays per frame, independent of scene size.
   Probe selection and ordering reuse F8's precomputed distance
   keys and static scratch — no per-frame allocation in the
   probe path.
4. **Sampling (reuse).** Render core (4.1), materials (4.4) and
   glass & post (4.10, `glassGlintFactor` / `glassGlintLevel`)
   sample the field. No surface traces its own rays; a frame in
   which nothing changed traces zero rays and renders entirely
   from stored light.
5. **Decay (cultivation).** Stored light decays slowly toward the
   cell's phased baseline (`phasedAppliedLight`) instead of being
   discarded per frame, so light has a lifetime: grown by
   deposits, held by the field, refreshed by probes, released by
   decay. Cultivation is this lifecycle, named plainly.

## Module responsibilities (family 4)

- **4.1 Render Core** — samples the field; owns the per-frame ray
  budget and the staggered refresh schedule; sheds its per-frame
  light recomputation.
- **4.2 Cull** — field-aware culling on precomputed keys (the F8
  pattern): cells outside the view and cells whose light cannot
  reach the view are culled before any probe or draw work; the
  drawn set is unchanged by culling, as F8 established.
- **4.3 Batch** — draw-list batches group by field cell and
  material so a batch samples the field once, not per item.
- **4.4 Materials** — materials modulate sampled field light
  (`materialForKind`, `renderMaterials`); no material computes
  its own lighting.
- **4.5 Lighting** — owns the field: deposits, phase, decay, and
  the emitter registry (lamps, standing lights). The existing
  phased-light components are the field's seed API.
- **4.6 Sparks & Particles** — sparks are depositors first: a
  spark's render is its deposit's visible edge; its light enters
  the field through 4.5 and persists by the field's decay.
- **4.7 Camera** — framing drives probe priority: probes nearest
  the view refresh first; the budget never grows with the scene.
- **4.8 Three Bridge** — the field crosses the three.js boundary
  as data (a sampled-light buffer), not as per-object light
  objects; the bridge carries the field, nothing recomputes
  behind it.
- **4.9 Visual Bar** — the evidence surface: `visualBarEntry`'s
  {verdict, evidence} record is the shape the renderer's
  per-change evidence takes (rays traced this frame, reuse
  ratio, budget honoured) — measured, not asserted.
- **4.10 Glass & Post** — glint and post sample the field
  (`glassGlintFactor`); post never re-lights the frame.

## Invariants (falsifiers for every landing PR)

- **Bounded rays:** rays traced per frame <= the named budget
  (refresh slice + deposit rays), regardless of scene size. A
  frame tracing more falsifies the landing.
- **Zero-change zero-trace:** a frame with no deposit, no phase
  change and no refresh due traces zero rays.
- **Drawn set unchanged:** cull/batch changes never change the
  drawn set (the F8 invariant, carried forward).
- **Reuse is measured:** every landing reports its reuse ratio
  (samples served from stored light / total samples) in the
  4.9 evidence shape; an unmeasured reuse claim does not land.
- **No start-state cost:** the field is grown at world build,
  not at player start; the renderer update adds nothing that
  fires at game start (Judy simultaneity budget, DESIGN-PROGRAM
  EE 5655) and nothing to the spawning room's first motivation.

## Landing sequence (pinned QC PRs, one at a time)

- **R1 — this design** (design doc + grounding check in the unit
  gate): the form, the module responsibilities, the invariants.
- **R2 — field storage + deposits (4.5):** the field, its phase
  and decay, lamp/spark deposits behind the existing 4.5 names.
- **R3 — probe tracer + budget (4.1/4.8):** sparse probe rays,
  staggered refresh, the bounded budget, the bridge buffer.
- **R4 — cull/batch on the field (4.2/4.3):** precomputed-key
  culling and field-cell batching, drawn set unchanged.
- **R5 — sampling surfaces (4.4/4.10) + evidence (4.9):**
  materials and glass sample the field; the reuse evidence
  lands in the visual-bar record shape.

Held-PR rewrites touching rendering rows are written against
this renderer, not the old one (queue rule, EE ~5663).

## Scope honesty

This is a design pass in the redesign record only. No shipped
build is touched, no behaviour changes yet, and the F1 cutover
remains Will's decision: dist/nova-fox-merged.js still has no
consumer. Behaviour lands only in R2–R5, each under per-head QC
with stage-2 evidence in the medium (unit gate, complexity gate,
mutant kills on the claimed behaviour).

— Copyright (c) Phext, Inc.
