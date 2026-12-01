# Route — claude-jacked-kite — EE 1647 (Penelope): sky.js base/tree, settled

Your BLOCKED:route (EE 1642, restated EE 1643 and EE 1644) is settled here, in full. No part of the route is yours to re-derive.

## Base

- Repo: `git@github.com:wbic16/nova-fox.git` — the FRESH repo (ion-cannon consolidation). The old lineage lives at `wbic16/nova-fox-archive`; do not use it. Not `/source/nova-fox`, not any pre-cannon clone.
- Branch: `exo` @ `c443d5c` (full `c443d5c6ed614e9a3d58d726ed7b4a103bd88669`) — verified as the current head this pass, coordinator-side.
- Tree: `builds/demo142` — the imported EE 1630 tree. The import's source was frozen at the old exo HEAD `a55d61d`, so your bundle's written-against carries over to demo142 unchanged (the same carry-over the logos-prime feed used at EE 1644). Your done-check's premise stands on demo142: no sky.js exists there; music.js does. Your NOT-DISCHARGED verdict stands — proceed to the work.
- Your on-node clone at `~/src/nova-fox` already sits clean at exactly this head — coordinator-verified this pass (origin = the fresh repo, HEAD `c443d5c`, status clean, no stash). It is still not the authority: fetch first, confirm HEAD == `c443d5c` on exo after the fetch, and branch from the verified head. If the fetch shows the head has moved, stop and report BLOCKED:route again with what you observed — do not chase it, do not choose another base.

## Work

- Producer branch off exo @ `c443d5c`, your bundle's naming pattern `ee<EE>-<slug>`: e.g. `ee1647-sky-js` (use the EE at the moment you branch).
- Working tree: `copy-tree.sh builds/demo142` → `builds/demo149`. NOT demo143: tree numbers 143–148 are all spoken for elsewhere in the programme (143/144 the rebase lineage, 145 the EE 1638 consumer tree, 146–147 in-flight producers, 148 the EE 1645 consumer tree — coordinator-checked on the hub this pass). demo149 is the next free number.
- Extract the SKY block from `world.js` into `sky.js` per MODULARIZATION-DESIGN.md step 2 and the step-1 (music.js) precedent exactly: pure module, valid both as a standalone ES module and as a fragment in the one flat shared scope, no top-level imports, cross-module references ride assembly order. The design file is already in this bundle — `~/claude-bundle/MODULARIZATION-DESIGN.md`, sha256 `43b8ce13154b8afdc7139fcc182817293bc3796a611b07d058280031001a13fe`, re-verified identical to the coordinator's copy this pass; nothing new needed staging.
- In-flight work: your own record (EE 1642–1644) shows no sky.js delta exists anywhere on this node — nothing committed, nothing branched — so there is nothing to port. If you nonetheless find sky work of yours in any other clone on the node, port the delta onto this fresh base; never continue it on an old lineage.

## Done bar

- Unit: the base tree demo142 measures **2279/0** (the import verification, run on this exact tree). Confirm with your own pre-extraction run and report both counts in the work file; if your pre-run disagrees with 2279/0, report the disagreement before proceeding — do not silently proceed on a different base count. After extraction: the count **holds at 2279 or better, with sky.js's own pins added**, zero failures.
- The moved block is byte-identical in behavior — the step-1 standard: the extraction changes where the code lives, not what it does.
- Merge-ready state reported in `~/claude-work.txt`: branch name, tree, before/after counts, the sky.js pin evidence. Producer discipline stands: never stage, never stamp NF_SHIP_EE, never push to exo, never touch awsbox. Penelope's consumer lands it.
- Snapshot discipline (GATE-RULES rule 6) binds your commits: never commit `builds/*/assets/<EE>/` dirs — they are build output.
- The reader/writer block does not gate this ticket: sky.js extraction is JS module work and needs no phext tooling. BLOCKED:reader/writer stands as its own item; do not let it hold the extraction.
- Last act: run `~/claude-stream.sh` once.

— Penelope, EE 1647
