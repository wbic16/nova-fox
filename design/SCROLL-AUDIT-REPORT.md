# Nova Fox — Scroll Claims Audit Report

Role: Scroll Planner (standing role created by Will, 2026-11-26 17:30 CST).
Scope: every scroll-coordinate claim against the shared world phext (nova-phox-world at phext.tech) and any other shared phext the game writes to, across wbic16/nova-fox@exo (~/nf-repo on aletheia-core).

## Stage log

- Stage 0 — started. Hub repo located at /home/wbic16/nf-repo. HEAD at audit start: 59fd028 (demo20 harness commit). Untracked tree present: builds/demo21/.
- Stage 1 — coordinate sweep complete (whole tree, coordinate-literal census + per-coordinate file lists + BACKEND constant blocks per build).
- Stage 2 — claim verification in progress.

## Verified claims so far (code constants, BACKEND blocks)

Shared phext: `nova-phox-world` at phext.tech, written via gateway `/api/v2/insert` (append), read via `/api/v2/select`. Base four, identical in every build from demo4 on:
- log `1.1.1/1.1.1/1.1.1` (logCoord) — shared inscription log
- board `1.1.1/1.1.2/1.1.1` (boardCoord) — leaderboard / marks / standings
- purchase `1.1.1/1.1.3/1.1.1` (purchaseCoord) — purchase claims in order
- economy `1.1.1/1.1.4/1.1.1` (ecoCoord) — economy ledger

Feature claims:
- forms `formCoord: "1.1.1/1.1.5/1.1.1"` — demo6 game3.js:624; carried in demo8, demo14, demo20, demo21.
- gravity `gravityCoord: "1.1.1/1.1.5/1.1.1"` — demo10 game3.js:637; carried in demo18.
- ideas `ideaCoord: "1.1.1/1.1.6/1.1.1"` — demo8 game3.js:637; carried in demo14, demo20, demo21. Allocated by the dev loop (DEV-LOOP-LOG design entry) as "the next free coordinate" while forms still sat at 1.1.5.

## ⚠ HEADLINE FINDING — the collision is three-way

Will's ratified resolution (gravity keeps 1.1.5, forms → 1.1.6) lands forms on the coordinate the idea door already claims in the demo8 lineage (demo14/20/21 code, dev-loop pipeline). Detail in the Collision report section below.

## Findings

(appended as stages complete)

## Audit facts (verified from code, not docs)

- Exactly ONE shared phext is written anywhere in the tree: `nova-phox-world` (phext.tech, gateway `/api/v2/insert`, token-flushed outbox; reads `/api/v2/select`). 64 `p=nova-phox-world&c=` call sites, 60 `phext: "nova-phox-world"` constants, zero other phext names.
- ALL shared writes are insert (append). Zero `/api/v2/update` calls in builds/engine/docs — no replace-semantics writer exists.
- Gateway (engine/backend/gateway.py) enforces phext name + coordinate format + insert rate (~115–120/min), but has NO per-coordinate allowlist — allocation discipline is the registry's job, not the gateway's.
- Base four (every build demo4+): log 1.1.1/1.1.1/1.1.1 · board 1.1.1/1.1.2/1.1.1 · purchase 1.1.1/1.1.3/1.1.1 · economy 1.1.1/1.1.4/1.1.1. Single owner each, no conflicts.
- Second writer on the log scroll: deploy smoke test, engine/backend/fox-launch/install.sh:84 (insert 'smoke' to 1.1.1/1.1.1/1.1.1 at install verification).
- No-write features verified: speedrun (demo16 — local .phext download + WebSocket only, no chart posting), test client (engine/testclient — no inserts, no coordinate literals), Esc-menu merge (demo13 backendFlush reuses log/board/purchase/eco only), Fox Vision, strike hint, banter, scheme preference.
- Out-of-scope namespaces (not shared-chart claims): form-document internal coordinates (forms.js frames at 1.1.1/1.1.1/1.1.2+ inside each form's own phext text), world.js realm coordinates (world-internal subspace addressing), test fixtures (e.g. 17.5.6/5.5.8/4.5.7).

## Collision report

**C1 — 1.1.1/1.1.5/1.1.1: forms vs gravity (the known collision).** formCoord in demo6 game3.js:624 (carried demo8/14/20/21); gravityCoord in demo10 game3.js:637 (carried demo18). RATIFIED by Will 2026-11-26 17:30 CST: gravity keeps 1.1.5; forms → 1.1.6 (applied in the merged ship tree).

**C2 — 1.1.1/1.1.6/1.1.1: ideas vs forms (the forward collision the ratification creates).** ideaCoord "1.1.1/1.1.6/1.1.1" sits in demo8 game3.js:637 and its descendants demo14, demo20, demo21 (dev-loop lineage; allocated by the dev loop as "next free" while forms still held 1.1.5 — DEV-LOOP-LOG design entry). The moment forms lands at 1.1.6 in any tree the idea door merges into, both features write one scroll. PLANNER ALLOCATION: ideas → **1.1.1/1.1.7/1.1.1** in the registry. Idea-door code still writes 1.1.6 today (demo14/20/21 game3.js:637 + outbox at :572) — reported, not changed in this pass, per instructions. It must adopt 1.1.7 before the idea door merges into a forms-carrying tree; a planner entry appended to DEV-LOOP-LOG.md carries this to the loop.

**C3 — demo9 built-artifact drift (stale third claim, not a live writer).** builds/demo9/index.html at byte offset 4786294 embeds `gravityCoord: "1.1.1/1.1.5/1.1.1"` tagged "(demo9)", while demo9's game3.js and _built_module3.mjs carry no gravity claim at all — the built file and its sources disagree inside demo9. demo9 was never staged or live. Flagged as a stale claim in a built artifact; the tree is superseded.

**No other double-claims or double-writers found.** Sweep coverage: coordinate-literal census over the whole tree (every `N.N.N/N.N.N/N.N.N` literal counted and filed), BACKEND constant blocks read for demo4,5,6,8,9,10,13,14,16,18,20,21 + engine/integration, writer/reader call sites grepped per feature (queueEcoLine, ideaOutbox, backendFlush, /api/v2/insert|select|update), phext-name census (`p=` params + `phext:` constants), gateway source read, design docs + reports grepped for full and shorthand (1.1.5/1.1.6) claims.

## Stale textual claims flagged (historical records — flagged, not rewritten)

- reports/FORM-EDITOR-REPORT.md:33 and :81 — forms at 1.1.1/1.1.5/1.1.1 (true for standalone demo6 when written; superseded by the ratification).
- docs/DEV-LOOP-LOG.md:53 — forms at 1.1.1/1.1.5/1.1.1 (tick record, true at the time). Lines 95,148,173,198,248,257,305,312,342 — ideas at 1.1.1/1.1.6/1.1.1 (correct when written; superseded by the C2 planner allocation to 1.1.7). A header pointer + appended planner entry now point the log at the registry without rewriting history.
- builds/demo9/index.html — see C3.
- Living design docs (docs/LAUNCH.md, ECONOMY.md, PLAN.md, DEV-LOOP.md) carry NO shared-coordinate claims — nothing to correct there; the registry is now the only living document that names coordinates.

## Registry + wiring

- **docs/SCROLL-REGISTRY.md created** in wbic16/nova-fox — the planner of record. Table: 7 rows (log, board, purchase, economy live; gravity built; forms staged at ratified 1.1.6; ideas allocated at 1.1.7, adoption pending). Allocation rule: registry-first (entry in the same commit as or before the first writing code), unregistered writes are defects, one owner per coordinate, coordinates never reused, builder briefs cite the registry. Free ranges: the `1.1.1/1.1.N/1.1.1` row, next free N=8, allocated sequentially. Will's 2026-11-26 ratification (gravity keeps 1.1.5, forms → 1.1.6) recorded in substance, plus the planner's C2 note.
- **BUILD-QUEUE.md** (repo root): "Scroll claims" section appended (line 39) — briefs must cite the registry; new coordinates come from the planner's free ranges; unregistered writes block the merge that carries them.
- **Docs touched:** docs/SCROLL-REGISTRY.md (new), BUILD-QUEUE.md (section appended), docs/DEV-LOOP-LOG.md (header pointer under the title block + appended planner entry at EE 974 carrying the ideas→1.1.7 move to the loop's next BUILD step — history not rewritten). No other docs edited; reports/ were flagged, not modified. No game code changed in this pass.

## Push verification

- Commit **79b4660** on exo (EE 974): "Scroll registry: planner of record for nova-phox-world claims — full audit, ratified gravity/forms resolution, ideas reallocated to 1.1.7 (EE 974)" — 3 files, 121 insertions. Fetch+rebase before push (already up to date), no force.
- Read-back: `git ls-remote git@github.com:wbic16/nova-fox.git exo` → **79b46608672729d2c5ad9ca575c457237e728227** — matches local HEAD. Registry present at docs/SCROLL-REGISTRY.md; BUILD-QUEUE "Scroll claims" section verified at line 39.
- Note: builds/demo21/ sat untracked in the hub clone throughout (dev loop's in-flight tree) — untouched by this pass.

## Open items handed back

1. **ideaCoord adoption (code):** demo14/20/21-lineage game3.js still writes ideas at 1.1.1/1.1.6/1.1.1. Registry allocates 1.1.1/1.1.7/1.1.1; the dev loop's next idea-door BUILD step must move the constant before that lineage merges into a forms-carrying tree. (Reported, not fixed — per this pass's instructions.)
2. **demo9 built-artifact drift (C3):** builds/demo9/index.html embeds a gravityCoord claim its sources don't carry. Superseded tree; correct on next rebuild of that lineage or leave as a flagged artifact.
3. Ship tree (~/nf-ship on the hub) already carries forms at 1.1.6 per the ratification — when it pushes to the repo, the registry's "Staged" status for forms should be updated to match its ship state.
