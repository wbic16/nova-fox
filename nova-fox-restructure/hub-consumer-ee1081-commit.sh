#!/bin/bash
set -eu
cd /home/wbic16/nf-repo
echo "=== BLOCK FIDELITY CHECK ==="
python3 - <<'PY'
import pathlib
r = pathlib.Path("builds")
g39 = (r/"demo39"/"game3.js").read_text(encoding="utf-8")
g41 = (r/"demo41"/"game3.js").read_text(encoding="utf-8")
fi = g39.index("// ---------- the road ahead (Item #3, EE 1068 design)")
fj = g39.index("function renderIdeas()", fi)
block39 = g39[fi:fj]
print("block39_in_demo41_game3:", block39 in g41)
i41 = g41.index("// ---------- the road ahead (Item #3, EE 1068 design)")
print("demo41 context before block:", repr(g41[i41-80:i41]))
print("demo41 context after block:", repr(g41[i41+len(block39):i41+len(block39)+40]))
i39 = (r/"demo39"/"ideas.js").read_text(encoding="utf-8")
i41t = (r/"demo41"/"ideas.js").read_text(encoding="utf-8")
mi = i39.index("// ---------- the road ahead: the roadmap split")
print("ideas tail identical:", i41t.endswith(i39[mi:]) or i39[mi:] in i41t)
c39 = (r/"demo39"/"cdp_test3.mjs").read_text(encoding="utf-8")
c41 = (r/"demo41"/"cdp_test3.mjs").read_text(encoding="utf-8")
ci = c39.index("  // THE ROAD AHEAD (demo39, Item #3)")
cj = c39.index('  check("no page console errors"', ci)
print("cdp block in demo41:", c39[ci:cj] in c41)
print("renderBoard call site:", "renderFormPanel();\n  renderRoadmap();\n  renderSaveState();" in g41)
PY
node --check builds/demo41/game3.js && echo "game3 syntax ok"
echo "=== FETCH + COMMIT ==="
git fetch origin exo
echo "HEAD=$(git rev-parse HEAD) origin=$(git rev-parse origin/exo)"
[ "$(git rev-parse HEAD)" = "$(git rev-parse origin/exo)" ] || { echo "HEAD MOVED — STOP before commit"; exit 3; }
git status --porcelain | head -20
git add builds/demo41
echo "staged files: $(git diff --cached --name-only | wc -l)"
git diff --cached --name-only | grep -v '^builds/demo41/' && echo "NON-DEMO41 STAGED — STOP" && exit 4 || true
git -c user.name="Emise (consumer)" -c user.email="emise@phext.io" commit -m "demo41: consumer merge of MR-1 — Item #3 roadmap panel (demo39 delta) ported onto demo40 gate-2 lineage (EE 1081)" > /tmp/demo41-commit.log 2>&1; echo "commit_exit=$?"
tail -3 /tmp/demo41-commit.log
echo "NEW_HEAD=$(git rev-parse HEAD)"
git push origin exo 2>&1 | tail -5; echo "push_exit=${PIPESTATUS[0]}"
git fetch origin exo; echo "origin_after=$(git rev-parse origin/exo)"
[ "$(git rev-parse HEAD)" = "$(git rev-parse origin/exo)" ] && echo "PUSH_VERIFIED: yes" || echo "PUSH_VERIFIED: NO"
echo "=== DONE COMMIT ==="
