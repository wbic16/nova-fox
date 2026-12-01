#!/bin/bash
set -u
cd /home/wbic16/nf-repo || exit 99
echo "=== fetch ==="; git fetch origin exo 2>&1 | tail -3
echo "HEAD=$(git rev-parse HEAD)"; echo "ORIGIN_EXO=$(git rev-parse origin/exo)"
if [ "$(git rev-parse HEAD)" != "$(git rev-parse origin/exo)" ]; then echo HEAD_MISMATCH_ABORT; exit 5; fi
git add builds/demo39
git status --porcelain | head -30
git commit -m "demo39: Item #3 BUILD (EE 1069) — in-game product roadmap panel (the road ahead)" -m "Fresh copy of demo38 (Item #2 ship tree, HEAD 474eb24; never edited). Read-only roadmap section inside #board directly after #board-note: page3.html gains <h3>The road ahead</h3><div id=\"board-roadmap\"> in the existing #board idiom, no new panel or CSS. Data is BACKEND.ideaRows only (ideas scroll 1.1.1/1.1.7/1.1.1, already fetched) — no new scroll, no writes, no gateway traffic.

ideas.js: new pure roadmapSplit(rows) -> {upcoming, shipped} with named caps ROADMAP_UPCOMING_MAX=12 / ROADMAP_SHIPPED_MAX=8 beside it; upcoming = submitted|picked sorted by submitted ts ascending; shipped = shipped sorted by statusTs descending; unknown status excluded. game3.js: renderRoadmap() in the renderBoard family, called from renderBoard() alongside renderEco()/renderFormPanel(), early-return when #board hidden; rows built text-node-only via ideaRowEl/ideaEmptyEl with .realmrow/.realmname2/.realmstatus classes, IDEA_STATE_LABELS for upcoming states and ideaStateText() for shipped (in the world · EE <n>). Empty states verbatim per EE 1068 design. _built_module3.mjs and index.html updated by lineage splice (build3.py inline transform), NOT a hub rebuild (EE 969 caution); NF_SHIP_EE:974 exactly once, no restamp (restamping is SHIP-stage work).

Unit (hub-side, demo39): 341 passed, 0 failed (336 baseline + 5 new roadmap: checks — split oldest-first/newest-first with EE carried, caps 12/8, unknown status excluded, empty input). node --check clean on ideas.js, game3.js, test3.mjs, cdp_test3.mjs and the built module. cdp_test3.mjs gains roadmap: e2e checks (board opens, #board-roadmap present; stubbed chart with one told idea + one shipped EE 999 fixture shows told idea under suggester name as upcoming and shipped idea with EE 999; empty chart shows the honest empty line) on private CDP port 9439 — e2e NOT run here; TEST stage is Jenkins-only. demo39 index.html sha256 04f31f918e5e12de10b2e1e535e25e1c4cbf29b8b202754bfb1b00bebaa3733b, 5,086,578 bytes. Rulings untouched: Lance dormant/unruled, token (n)/(o) draft behavior, \$6 Gumroad only, coordinates unchanged, #ideas panel unchanged." 2>&1 | tail -3
echo "commit_exit=$?"
git log --oneline -2
echo "=== push ==="; git push origin exo 2>&1 | tail -3; echo "push_exit=$?"
echo "=== after ==="; git rev-parse HEAD; git rev-parse origin/exo; git status --porcelain | head
sha256sum builds/demo39/index.html; stat -c '%s' builds/demo39/index.html
grep -o 'NF_SHIP_EE:[0-9]*' builds/demo39/index.html | sort | uniq -c
