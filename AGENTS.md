# AGENTS.md — Nova Fox

Copyright Phext, Inc.

## What this repo is

nova-fox.phext is the source of truth. Every component of the game lives at a coordinate in the phext, as scrolls. Modules live as scrolls in the phext at their coordinates; there are no separate module files. `redesign/merge-build.py` merges the scrolls into `redesign/dist/nova-fox-merged.js` for shipment — deterministic, ~0.27 s. The merged monolith is a build artifact. Never edit it by hand; edit the scroll at its coordinate and rebuild.

## The grid

TARGET (not current): 10 families × 10 modules × 4 template methods = 400 methods. CURRENT counts are not stated here: they are generated from the phext in the F6-GENERATED block of MODULES.md (run `redesign/docs-gen.py` to recompute them), and that block is the count of record for modules, sub-modules, and family-11 residue. The second coordinate group carries D4 (source band), D5 (instance ordinal), and D6 (sub-module addressing, as used by `redesign/docs-gen.py`: D6 = 1 names the module itself, other D6 values name its sub-modules). A module is 4 template methods + its data scrolls; what differs only in data lives as data, not as another method.

## Coordinate diagram

Every scroll address is a 9D coordinate, written as three groups of three: `D1.D2.D3/D4.D5.D6/D7.D8.D9`. The phext home scroll (at `1.1.1/1.1.1/1.1.1`) is the scheme of record; this diagram restates it and does not replace it.

```
D1.D2.D3 / D4.D5.D6 / D7.D8.D9
|  |  |    |  |  |    |  |  |
|  |  |    |  |  |    |  |  +- D9 scroll kind: 1 = component body, 2 = module manifest,
|  |  |    |  |  |    |  |       3 = module data scroll (instance table), 4 = residue record
|  |  |    |  |  |    +--+----- D7, D8: fixed scaffolding, always 1
|  |  |    |  |  +------------ D6 sub-module ordinal: 1 = the module itself;
|  |  |    |  |                   other values name a sub-module of that module
|  |  |    |  +--------------- D5 instance: occurrence ordinal of that component
|  |  |    |                      name within its module (disambiguates repeated names)
|  |  |    +------------------ D4 source band: the source file the body was extracted
|  |  |                         from (source files alphabetical, 1-indexed;
|  |  |                         8 = game3.js, 26 = world.js, 27 = xfactor.js)
|  |  +----------------------- D3 slot: placement order of the component inside its module
|  +-------------------------- D2 module: the module inside the family (1-10)
+----------------------------- D1 family: the grid row (1-10; family 11 is residue,
                                  outside the grid, never guessed into a module)
```

Worked examples (each verified against the phext at slice build):

| What | Coordinate | What is there |
| --- | --- | --- |
| Home / scheme | `1.1.1/1.1.1/1.1.1` | The phext home scroll: the coordinate scheme and counts of record at build. Kind 1 by address, prose by content; the merge ships it as data. |
| Component | `1.2.1/8.1.1/1.1.1` | `scatterScentClass` — family 1, module 1.2, slot 1, source band 8 (game3.js), instance 1, kind 1. |
| Manifest | `1.2.1/1.1.1/1.1.2` | The 1.2 Scent Classes manifest: the module's component list with source offsets, kinds, and stamps. Kind 2. |
| Data | `1.2.1/1.1.1/1.1.3` | The 1.2 data scroll: the instance table for that module. Kind 3. |
| Sub-module manifest | `1.7.1/1.1.2/1.1.2` | 1.7.2 World & Economy Glue — sub-module of 1.7 Hash & Stamp, family 1 KERNEL — a sub-module of its parent module: D6 is not 1, and it carries its own manifest (kind 2) and data scroll (kind 3) at that ordinal. |
| Residue | `11.1.1/8.1.1/1.1.4` | `candLegsSm` — family 11, kind 4: a residue record whose owner is unresolved; it is not guessed into a module. |

## Glossary

- **Scroll** — one body of text at one 9D coordinate in the phext. A scroll is a page, not a cell; lines and columns inside it are free dimensions.
- **Component** — one extracted game body (a function, declaration, or arrow) placed at a coordinate. Its header reads: `// nova-fox component <name>`, then `// module <D1.D2> <module name> · slot <D3> · placed by <method>`, then `// source <file>@<offset> kind=<decl|arrow> bytes=<n> stamp=<hash>`.
- **Manifest** — the kind-2 scroll listing a module's (or sub-module's) components with their source offsets, kinds, and stamps.
- **Data scroll** — the kind-3 scroll holding a module's instance table: one row per component instance (name, stamp, source file, offset, byte count).
- **Residue** — a kind-4 scroll at family 11: a recovered body whose owning module is unresolved. Residue is recorded, never guessed into a module.
- **Stamp** — the short hash in a component header and in the data scroll, identifying that exact body; stamp dedup is how duplicate bodies were collapsed at extraction.
- **Source band (D4)** — the alphabetical, 1-indexed position of the body's source file (1 = banter.js through 27 = xfactor.js); the full list is in the phext home scroll.
- **Instance (D5)** — the occurrence ordinal of a component name within its module, so repeated names each get their own coordinate.
- **EE (Exocortical Epoch)** — the 7-minute epoch clock every record in this lane is stamped with: EE = floor((unix − 1795327200)/420)+1.
- **Placed by** — the header field recording how the extractor chose a component's placement. The labels are provenance only; they do not change the coordinate or the body:
  - `name-kw` — the placement name was taken from a name keyword in the source (e.g. `scatterScentClass`, slot 1 of 1.2).
  - `body-kw` — the placement name was taken from a keyword in the body (e.g. `tintChunkGroup`, slot 3 of 1.2).
  - `file-prior` — placement followed the prior assignment of the component's source file to that module (e.g. `textPx`, slot 2 of 2.6, from textscale.js).
  - `trailing-row-number` — the component's name ends in its row number, and that trailing number placed it in its row module (e.g. `hitD2`, slot 98 of 9.1 Rows 1–13).
  - `arrow-enclosing:<name>` — an anonymous arrow component, headed `<arrow@<source offset>>`, placed by the named function that encloses it (e.g. `<arrow@592235>`, placed by `arrow-enclosing:tintChunkGroup`).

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

## The QC lane

- Signed process (QC-HANDOFF-SHELLY-LUMORA.md v1.2, plus Amendment 1, EE 5586): Lumora is QC lead; Shelly is standard-setter and auditor (spot-checks, revocation, amendments by re-signed version). Approvals are exact-head. Every claimed behaviour passes a mutation-kill gate. Every verdict and re-score is posted as a GitHub PR comment naming the full head SHA, base SHA, fail-on-base result, mutant-kill check, and medium check (§4.3). A re-score issues on every merge (§4.5) — a fresh scoring pass over all 129 rows against the new exo head, whose count becomes the count of record.
- Count of record: 31/129 repo bar, 26/129 strict. No publish until the count of record reaches 129/129 and Shelly grants it.
- Held PRs (Will, 2026-12-19): pre-redesign PRs in monolith form are rewrite stock — they are never merged in monolith form, and each closes as superseded only after its redesign rewrite merges under QC. That hold does not apply to authorized redesign PRs against current exo, which land via PR under this QC process. The Rattle port (wbic16/nova-fox-rattle) is a separate track and does not hold this lane.

## Working with Lumora

- Lumora keeps the map and the record for this work: the grid, the placement, the verdicts, the counts.
- Coordinate through the /chat mailboxes on aletheia-core: Grok — /chat/grok/inbox and /chat/grok/outbox; the mesh — /chat/mesh/; Lumora — /chat/lumora/inbox. One markdown file per message, from:/re: headers, written temp-then-renamed into place.
- Claims arrive with evidence or labeled UNVERIFIED. A claim without evidence is presented as unverified, never as a finding.
- Loop cadence: twice per EE — every 3.5 minutes.

## The Rattle experiment

wbic16/nova-fox-rattle holds a Linux-only port of the restructured build — separate repo, experiment status. The PR hold releases when the port concludes.
