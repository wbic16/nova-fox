# Nova Fox build queue + integration protocol (Will, 2026-11-26 15:39 CST: "find a way to build quickly, try to keep up with my pace")

## Builder environment (qexo nf-env — GREEN at EE 1018, 2026-11-26)
All builder briefs reference this environment instead of describing ad-hoc
steps. Full manifest: `~/nf-env/ENVIRONMENT.md` on aletheia-core (status line
is computed from evidence; briefs may only dispatch into the environment
while it reads GREEN — re-check it at dispatch time).

- **Clone of record:** `~/nf-repo` on aletheia-core (wbic16/nova-fox, branch
  exo). NO per-builder fresh clones, ever. Sync discipline:
  `~/nf-env/bin/nf-sync.sh` (fetch always; ff-only when the tree is clean;
  report-only while in-flight work occupies it — never touch, reset, or
  rebase another builder's tree).
- **Isolation:** `~/nf-env/bin/nf-area.sh create <name>` exports origin/exo
  into `~/nf-env/areas/<name>` and registers a private CDP port (env range
  starts at 9411, +1 per area, registry `~/nf-env/registry/ports.tsv`;
  legacy 9381/9393 are not reused). Builders work in their area, not in the
  shared tree.
- **Unit suite:** `~/nf-env/bin/nf-unit.sh <area>` (test3.mjs; exit code is
  the suite's).
- **E2E:** only via Jenkins (Will, 2026-11-26). Template job
  `nova-fox-e2e-template` (params TREE, COMMIT, MODE=full|smoke). While the
  REST trigger is down (LDAP realm), invoke via
  `~/nf-env/bin/nf-jenkins.sh run <TREE> [MODE] [COMMIT]` and collect with
  `~/nf-env/bin/nf-jenkins-wait.sh <TREE>`. Do not invent per-build job XML.
- **Staging:** `~/nf-env/bin/nf-stage.sh ship <index.html>` is the only
  staging route (hub → awsbox ~/fox-phext-launch/site/, sha256 verified at
  both ends). Installing into the webroot remains Will's step.
- **Authorization:** wbic16 clones are auto-approved for building; Will's
  repos are act-immediately. Briefs state this up front so no builder parks
  on a generic execution-risk check for clone/build work in this frame.
- Setup record: ~/workspace/nova-fox/QEXO-ENV-REPORT.md (setup was itself
  dispatched through qexo stage-1 spool jobs A–I, per Will 2026-11-26 22:25).

## The problem this solves
Feature-per-tree from a frozen base (demo5) means every feature pays a full
copy + full test suite, and reconciliation is deferred to ship time. Will's
direction pace in a live session is one ruling/feature every ~30 seconds;
the pipeline must absorb specs at that rate and integrate continuously.

## Protocol
1. ONE rolling integration tree: ~/workspace/nova-fox/integration/ — the
   next ship. It only ever moves forward; feature work lands here as it
   goes green, in landing order, one merge at a time, full suite after
   each merge batch.
2. Specs land in this file's queue the moment Will states them — a spec in
   the queue is dispatched work, never a note for later.
3. Builders work from the integration tree (delta briefs) when their
   feature doesn't conflict with in-flight work; a fresh numbered tree is
   used only when the integrator flags a conflict. Tree discipline stands:
   never edit a staged or live tree.
4. Verification is tiered: the builder runs the affected checks + unit
   suite; the FULL suite runs once per integration merge, not once per
   feature tree.
5. During a live direction session, a builder floor stays warm: queued
   specs are pulled continuously so dispatch latency never gates Will.

## Merge order for the current backlog (as reports land)
portal fix (demo7) → gravity subspace + wooziness (demo8) → loading trail
(demo9) → form editor (demo6, after its verification report) → Fox Vision
(demo11) → strike hint (demo12) → Esc menu (demo13) → console (demo15) →
speedrun (demo16). demo14 (forms+ideas integration, dev loop) folds in at
its ship step. The dev loop's staged builds supersede per its own rules.

## Queue (specs received, builds in flight or done — see reports)
- demo6 form editor · demo7 portals · demo8 gravity · demo9 loading trail
- demo10 dev-loop idea door · demo11 Fox Vision · demo12 strike hint
- demo13 Esc menu (8 items) · demo14 dev-loop integration · demo15 console
- demo16 speedrun modes

## Builder rules
- **FIRST TO SHIP GETS THE CAKE (Will, 2026-11-26 23:23 CST).** The first tree to land on exo and stage green becomes the base of record. Every tree still in flight rebases onto it; a shipped tree NEVER rebases onto an unshipped one. (First application: demo29 shipped EE 1023 while demo28 was still in gates — demo28 rebases onto demo29, demo30 rebases onto demo29 then onto demo28-rebased.)
