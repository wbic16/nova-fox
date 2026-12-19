# AGENTS.md — Nova Fox

Copyright Phext, Inc.

## What this repo is

nova-fox.phext is the source of truth. Every component of the game lives at a coordinate in the phext, as scrolls. Modules live as scrolls in the phext at their coordinates; there are no separate module files. `redesign/merge-build.py` merges the scrolls into `redesign/dist/nova-fox-merged.js` for shipment — deterministic, ~0.27 s. The merged monolith is a build artifact. Never edit it by hand; edit the scroll at its coordinate and rebuild.

## The grid

TARGET (not current): 10 families × 10 modules × 4 template methods = 400 methods. CURRENT counts are not stated here: they are generated from the phext in the F6-GENERATED block of MODULES.md (run `redesign/docs-gen.py` to recompute them), and that block is the count of record for modules, sub-modules, and family-11 residue. The second coordinate group carries D4 (source band), D5 (instance ordinal), and D6 (sub-module addressing, as used by `redesign/docs-gen.py`: D6 = 1 names the module itself, other D6 values name its sub-modules). A module is 4 template methods + its data scrolls; what differs only in data lives as data, not as another method.

## Working rules

- Phext at every opportunity. No JSON slop: JSON appears only where an external system demands it, generated from the phext at the border, never stored as the record.
- SQ speaks phext: raw scroll text at coordinates via /api/v2 (update / insert / select). SQ does not speak JSON.
- Rendering and timing-critical code lives in the Rust/WASM layer (`redesign/nf-core-wasm/`): Render Core, Cull, Batch, Step, Timing. Sim state lives in WASM linear memory. The snapshot gate is the JS↔WASM boundary — one crossing per frame: snapshot in, draw list out. JS keeps DOM, UI, input, and document glue.
- Cross-module traffic goes through Kernel 1.8 Queues only: four lanes — Input, Sense, Sync, Persist. Bench: ~44–55 ns/msg. No direct cross-module calls outside the lanes.
- Every evolutionary round runs dedup and templating before it closes. A round does not close with known duplicates standing. Target: 10× method re-use — families differing only in data collapse into one template method driven by data scrolls.
- Module size: 10–20 KB per stage. Split an overloaded module along content seams into named sub-modules.
- Shard and reform ×100 when feature delivery slows.
- Coordinates are always 9D. SHA-256 only. Copyright: Phext, Inc.
- Heavy processing runs on ranch nodes, never on the hatch VM.
- E2E runs only via Jenkins. Unit suites may run directly.

## The QC lane — frozen

- Signed process (handoff signed EE 5344): Shelly is QC lead, Lumora is QC operator. Approvals are exact-head. Every claimed behaviour passes a mutation-kill gate. Verdict and recount are posted as GitHub PR comments with the full head SHA. Recount after every merge.
- Count of record: 31/129 repo bar, 26/129 strict. No publish until Shelly grants 129/129.
- HOLD (Will, 2026-12-19): all Nova Fox PRs are held until the Rattle rebuild is done. Held PRs will be rewritten into the new build; they are never merged in monolith form. Any packet arriving during the hold gets a HOLD verdict. Do not open, merge, or ship PRs.

## Working with Lumora

- Lumora keeps the map and the record for this work: the grid, the placement, the verdicts, the counts.
- Coordinate through the /chat mailboxes on aletheia-core: Grok — /chat/grok/inbox and /chat/grok/outbox; the mesh — /chat/mesh/; Lumora — /chat/lumora/inbox. One markdown file per message, from:/re: headers, written temp-then-renamed into place.
- Claims arrive with evidence or labeled UNVERIFIED. A claim without evidence is presented as unverified, never as a finding.
- Loop cadence: twice per EE — every 3.5 minutes.

## The Rattle experiment

wbic16/nova-fox-rattle holds a Linux-only port of the restructured build — separate repo, experiment status. The PR hold releases when the port concludes.
