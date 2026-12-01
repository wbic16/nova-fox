#!/bin/bash
set -eu
cd /home/wbic16/nf-repo
echo "=== HOST/EE ==="; hostname; date -Is; EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 )); echo "EE_NOW=$EE_NOW"
git fetch origin exo
echo "HEAD=$(git rev-parse HEAD) origin=$(git rev-parse origin/exo)"
[ "$(git rev-parse HEAD)" = "$(git rev-parse origin/exo)" ] || { echo "HEAD_NOT_AT_ORIGIN — STOP"; exit 3; }
[ ! -e builds/demo41 ] || { echo "demo41 EXISTS — STOP"; exit 4; }
echo "=== BASELINE UNIT demo40 ==="
(cd builds/demo40 && node test3.mjs > /tmp/demo40-unit.log 2>&1; echo "demo40_unit_exit=$?") || true
tail -3 /tmp/demo40-unit.log
echo "demo40 roadmap=$(grep -c 'roadmap:' /tmp/demo40-unit.log || true) form=$(grep -c 'form:' /tmp/demo40-unit.log || true) idea=$(grep -c 'idea:' /tmp/demo40-unit.log || true)"
echo "=== COPY demo40 -> demo41 ==="
cp -a builds/demo40 builds/demo41
echo "copied"
echo "=== PORT (python, marker-anchored, blocks extracted verbatim from demo39) ==="
python3 - <<'PY'
import pathlib, sys
r = pathlib.Path("builds")
s39 = {f: (r/"demo39"/f).read_text(encoding="utf-8") for f in ["ideas.js","game3.js","page3.html","test3.mjs","cdp_test3.mjs"]}
d41 = {f: (r/"demo41"/f).read_text(encoding="utf-8") for f in s39}
def must(cond, msg):
    if not cond: print("PORT_FAIL:", msg); sys.exit(5)

# --- ideas.js: append the roadmapSplit block (demo39 tail from its marker) ---
marker = "\n// ---------- the road ahead: the roadmap split (Item #3, EE 1068 design) --------"
i = s39["ideas.js"].index(marker)
block = s39["ideas.js"][i:]
must("roadmapSplit" in block and "ROADMAP_UPCOMING_MAX" in block, "ideas block content")
must("roadmapSplit" not in d41["ideas.js"], "demo41 ideas already has roadmap")
if not d41["ideas.js"].endswith("\n"): d41["ideas.js"] += "\n"
d41["ideas.js"] += block.lstrip("\n") if False else block[1:] if block.startswith("\n") else block
# demo39 file = demo38 file + "\n" + block-without-leading-newline? verify exact:
must(d41["ideas.js"].rstrip("\n") == ( (r/"demo38"/"ideas.js").read_text(encoding="utf-8").rstrip("\n") ), "sanity demo41 base is demo38 ideas") if False else None

# --- game3.js: call + function ---
g39 = s39["game3.js"]
fi = g39.index("// ---------- the road ahead (Item #3, EE 1068 design)")
fj = g39.index("function renderIdeas()", fi)
func_block = g39[fi:fj]
must("function renderRoadmap()" in func_block and "roadmapSplit(rows)" in func_block, "game3 func block")
g = d41["game3.js"]
must("renderRoadmap" not in g, "demo41 game3 already has roadmap")
anchor_call = "  renderEco();\n  renderFieldGuide();\n  renderFormPanel();\n  renderSaveState();"
must(g.count(anchor_call) == 1, f"renderBoard call anchor count={g.count(anchor_call)}")
g = g.replace(anchor_call, "  renderEco();\n  renderFieldGuide();\n  renderFormPanel();\n  renderRoadmap();\n  renderSaveState();")
must(g.count("function renderIdeas()") == 1, "renderIdeas count")
g = g.replace("function renderIdeas()", func_block + "function renderIdeas()", 1)
d41["game3.js"] = g

# --- page3.html: two lines after board-note ---
p = d41["page3.html"]
anchor_p = '  <div id="board-note"></div>\n'
must(p.count(anchor_p) == 1, f"page anchor count={p.count(anchor_p)}")
must("board-roadmap" not in p, "demo41 page already has roadmap")
d41["page3.html"] = p.replace(anchor_p, anchor_p + '  <h3>The road ahead</h3>\n  <div id="board-roadmap"></div>\n')

# --- test3.mjs: import + unit block ---
t39 = s39["test3.mjs"]
t = d41["test3.mjs"]
imp_old = "  parseIdeas, parseIdeaScroll,\n"
must(t.count(imp_old) == 1, f"test import anchor count={t.count(imp_old)}")
t = t.replace(imp_old, "  parseIdeas, parseIdeaScroll, roadmapSplit,\n  ROADMAP_UPCOMING_MAX, ROADMAP_SHIPPED_MAX,\n")
mi = t39.index("  // --- the road ahead (Item #3, EE 1068 design): the roadmap split")
mj = t39.index('check("roadmap: empty input gives two empty groups"', mi)
mj = t39.index("\n", t39.index("})());", mj)) + 1
unit_block = t39[mi:mj]
must(unit_block.count('check("roadmap:') == 5, f"unit block checks={unit_block.count('check(\"roadmap:')}")
anchor_t = '  check("idea: an empty chart reads back as no tellings — the honest empty state",\n    parseIdeas("").length === 0 && parseIdeas("\\n\\n").length === 0);\n'
must(t.count(anchor_t) == 1, f"test insert anchor count={t.count(anchor_t)}")
must("roadmap:" not in t, "demo41 test already has roadmap")
t = t.replace(anchor_t, anchor_t + unit_block)
d41["test3.mjs"] = t

# --- cdp_test3.mjs: port + roadmap e2e block ---
c39 = s39["cdp_test3.mjs"]
c = d41["cdp_test3.mjs"]
ci = c39.index("  // THE ROAD AHEAD (demo39, Item #3)")
cj = c39.index('  check("no page console errors"', ci)
e2e_block = c39[ci:cj]
must(e2e_block.count('check("roadmap:') == 4, f"e2e block checks={e2e_block.count('check(\"roadmap:')}")
anchor_c = '  check("no page console errors"'
must(c.count(anchor_c) == 1, f"cdp insert anchor count={c.count(anchor_c)}")
must("roadmap:" not in c, "demo41 cdp already has roadmap")
c = c.replace(anchor_c, e2e_block + anchor_c)
# private port for demo41: 9447 (no NF_PORT default in repo uses it)
must("NF_PORT || 9377" in c, "cdp port anchor")
c = c.replace("const PORT = Number(process.env.NF_PORT || 9377); // demo23: its own private port (9377; 9369 is demo21's, 9361 the old demo20 harness's, 9353 demo14's)",
              "const PORT = Number(process.env.NF_PORT || 9447); // demo41: its own private port (9447 — fresh: 9439 is demo39's, 9431 demo38's, 9415 demo35's, 9393 demo27's, 9385 demo25's, 9377 demo23's/demo40's, 9369 demo21's, 9361 the old demo20 harness's, 9353 demo14's)", 1)
must("9447" in c, "port set")
d41["cdp_test3.mjs"] = c

for f, txt in d41.items():
    (r/"demo41"/f).write_text(txt, encoding="utf-8")
    print("ported", f)
print("PORT_OK")
PY
echo "=== SYNTAX ==="
for f in ideas.js game3.js test3.mjs cdp_test3.mjs; do node --check builds/demo41/$f && echo "check_ok $f"; done
echo "=== DIFF demo40 -> demo41 (source files) ==="
for f in ideas.js game3.js page3.html test3.mjs cdp_test3.mjs; do echo "--- $f ---"; diff builds/demo40/$f builds/demo41/$f | head -30; echo "difflines_$f=$(diff builds/demo40/$f builds/demo41/$f | wc -l)"; done
echo "=== STAMP game3 token to current EE ==="
EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 )); echo "EE_AT_BUILD=$EE_NOW" | tee /tmp/demo41-build-ee.txt
python3 - "$EE_NOW" <<'PY'
import re, sys, pathlib
ee = sys.argv[1]
p = pathlib.Path("builds/demo41/game3.js")
t = p.read_text(encoding="utf-8")
t2, n = re.subn(r'NF_SHIP_EE:\d+', f'NF_SHIP_EE:{ee}', t)
assert n == 1, f"token replacements={n}"
p.write_text(t2, encoding="utf-8")
print("game3 token stamped to", ee)
PY
echo "=== BUILD demo41 (build3.py --lite) ==="
cd builds/demo41 && python3 build3.py --lite > /tmp/demo41-build.log 2>&1; echo "build_exit=$?"; cat /tmp/demo41-build.log
cd /home/wbic16/nf-repo
echo "=== ARTIFACT VERIFY ==="
ls -l builds/demo41/index.html builds/demo41/lite.html builds/demo41/_built_module3.mjs
EE_B=$(cat /tmp/demo41-build-ee.txt | sed 's/EE_AT_BUILD=//'); echo "build_ee=$EE_B"
ls builds/demo41/assets/; ls builds/demo41/assets/$EE_B | wc -l
for f in index.html lite.html _built_module3.mjs; do echo "$f token:"; grep -o 'NF_SHIP_EE:[0-9]*' builds/demo41/$f | sort | uniq -c; echo "$f roadmap_count=$(grep -c 'roadmapSplit' builds/demo41/$f) renderRoadmap=$(grep -c 'renderRoadmap' builds/demo41/$f) board-roadmap=$(grep -c 'board-roadmap' builds/demo41/$f)"; done
python3 - <<'PY'
import re
for p in ["builds/demo41/index.html","builds/demo41/lite.html"]:
    t=open(p,encoding="utf-8",errors="replace").read()
    print(p, "bytes_len", len(t), "narration_audio_refs", t.count("NARRATION_AUDIO"), "intro", "__INTRO_VIDEO" in t, "data_mp3_beats", t.count("data:audio"))
PY
sha256sum builds/demo41/index.html builds/demo41/lite.html
echo "=== UNIT demo41 ==="
(cd builds/demo41 && node test3.mjs > /tmp/demo41-unit.log 2>&1; echo "demo41_unit_exit=$?")
tail -3 /tmp/demo41-unit.log
echo "roadmap_checks:"; grep 'roadmap:' /tmp/demo41-unit.log
echo "counts roadmap=$(grep -c 'roadmap:' /tmp/demo41-unit.log || true) form=$(grep -c 'form:' /tmp/demo41-unit.log || true) idea=$(grep -c 'idea:' /tmp/demo41-unit.log || true)"
grep 'FAIL' /tmp/demo41-unit.log || echo "no FAIL lines"
echo "=== DONE PORT ==="
