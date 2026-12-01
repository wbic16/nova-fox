#!/usr/bin/env python3
"""EE 1069 BUILD Item #3: patch demo39 ideas.js + game3.js + page3.html
+ test3.mjs + cdp_test3.mjs hub-side. Exact-string replacements;
every anchor must occur exactly once."""
import pathlib
root = pathlib.Path("/home/wbic16/nf-repo/builds/demo39")

# ---------- ideas.js: roadmapSplit ----------
p = root / "ideas.js"
src = p.read_text(encoding="utf-8")
anchor = "export const parseIdeaScroll = parseIdeas;\n"
assert src.count(anchor) == 1, "ideas anchor"
addition = anchor + r'''
// ---------- the road ahead: the roadmap split (Item #3, EE 1068 design) --------
// The board's roadmap is a read-only view of this same chart:
// what is on the way (told or taken up, oldest told first — the
// pipeline's own order) and what is already in the world (newest
// ship first, carrying its EE via the resolved row). Pure like
// the rest of this module: no DOM, no storage, no clock. Rows
// with an unknown status are excluded — never rendered as
// shipped, never guessed at.
export const ROADMAP_UPCOMING_MAX = 12;
export const ROADMAP_SHIPPED_MAX = 8;
export function roadmapSplit(rows) {
  const list = Array.isArray(rows) ? rows : [];
  const upcoming = list
    .filter((r) => r && (r.status === "submitted" || r.status === "picked"))
    .sort((a, b) => (+a.ts || 0) - (+b.ts || 0))
    .slice(0, ROADMAP_UPCOMING_MAX);
  const shipped = list
    .filter((r) => r && r.status === "shipped")
    .sort((a, b) => (+b.statusTs || 0) - (+a.statusTs || 0))
    .slice(0, ROADMAP_SHIPPED_MAX);
  return { upcoming, shipped };
}
'''
src = src.replace(anchor, addition, 1)
p.write_text(src, encoding="utf-8")
print("ideas.js patched")

# ---------- page3.html: board-roadmap section ----------
p = root / "page3.html"
src = p.read_text(encoding="utf-8")
anchor = '  <div id="board-note"></div>\n'
assert src.count(anchor) == 1, "page anchor"
src = src.replace(anchor, anchor + '  <h3>The road ahead</h3>\n  <div id="board-roadmap"></div>\n', 1)
p.write_text(src, encoding="utf-8")
print("page3.html patched")

# ---------- game3.js: renderRoadmap + call ----------
p = root / "game3.js"
src = p.read_text(encoding="utf-8")
old_call = "  $(\"board-note\").textContent = globalNote;\n  renderEco();\n  renderFormPanel();\n"
assert src.count(old_call) == 1, "renderBoard call anchor"
src = src.replace(old_call, "  $(\"board-note\").textContent = globalNote;\n  renderEco();\n  renderFormPanel();\n  renderRoadmap();\n", 1)
anchor2 = "function renderIdeas() {"
assert src.count(anchor2) == 1, "renderIdeas anchor"
roadmap_fn = r'''// ---------- the road ahead (Item #3, EE 1068 design) ---------------------------
// A read-only section inside the board, under Place of the day:
// the whole road from the one ideas chart — who told what, what
// is on the way, and what already landed with its EE on it.
// Data is BACKEND.ideaRows only (already read back by the
// flush); this renderer adds no writes and no chart traffic.
// Player text rides text nodes only, via ideaRowEl — a telling
// is data, never markup.
function renderRoadmap() {
  const board = document.getElementById("board");
  if (!board || board.style.display === "none") return;
  const el = document.getElementById("board-roadmap");
  if (!el) return;
  el.replaceChildren();
  const rows = Array.isArray(BACKEND.ideaRows) ? BACKEND.ideaRows : [];
  if (!rows.length) {
    el.append(ideaEmptyEl("No ideas told yet — the telling door by Arrival is listening."));
    return;
  }
  const { upcoming, shipped } = roadmapSplit(rows);
  const group = (label) => {
    const row = document.createElement("div");
    row.className = "realmrow";
    const st = document.createElement("span");
    st.className = "realmstatus";
    st.textContent = label;
    row.append(st);
    el.append(row);
  };
  group("On the way");
  for (const idea of upcoming) {
    el.append(ideaRowEl(idea.name, idea.title,
      IDEA_STATE_LABELS[idea.status] || "told",
      idea.name === playerName));
  }
  group("In the world");
  if (!shipped.length) {
    el.append(ideaEmptyEl("Nothing has landed yet — the road is still being told."));
  }
  for (const idea of shipped) {
    el.append(ideaRowEl(idea.name, idea.title, ideaStateText(idea),
      idea.name === playerName));
  }
}
'''
src = src.replace(anchor2, roadmap_fn + anchor2, 1)
p.write_text(src, encoding="utf-8")
print("game3.js patched")

# ---------- test3.mjs: import + roadmap checks ----------
p = root / "test3.mjs"
t = p.read_text(encoding="utf-8")
old_imp = "  parseIdeas, parseIdeaScroll,\n"
assert t.count(old_imp) == 1, "test import anchor"
t = t.replace(old_imp, "  parseIdeas, parseIdeaScroll, roadmapSplit,\n  ROADMAP_UPCOMING_MAX, ROADMAP_SHIPPED_MAX,\n", 1)
anchor3 = '''  check("idea: an empty chart reads back as no tellings — the honest empty state",
    parseIdeas("").length === 0 && parseIdeas("\\n\\n").length === 0);
}'''
assert t.count(anchor3) == 1, "test tail anchor"
new_checks = '''  check("idea: an empty chart reads back as no tellings — the honest empty state",
    parseIdeas("").length === 0 && parseIdeas("\\n\\n").length === 0);
  // --- the road ahead (Item #3, EE 1068 design): the roadmap split ------------
  const rmRow = (id, status, ts, statusTs, shipEE = null) =>
    ({ id, name: "fox-" + id, ts, title: "idea " + id, body: "b",
       status, statusTs, shipEE });
  check("roadmap: submitted and picked land in upcoming, oldest told first",
    (() => { const s = roadmapSplit([
        rmRow("b", "picked", 200, 300), rmRow("a", "submitted", 100, 100),
        rmRow("c", "submitted", 300, 300)]);
      return s.upcoming.map((r) => r.id).join(",") === "a,b,c" &&
        s.shipped.length === 0; })());
  check("roadmap: shipped lands in shipped, newest ship first, EE carried",
    (() => { const s = roadmapSplit([
        rmRow("x", "shipped", 100, 500, 901), rmRow("y", "shipped", 90, 700, 902)]);
      return s.shipped.map((r) => r.id).join(",") === "y,x" &&
        s.shipped[0].shipEE === 902 && s.upcoming.length === 0; })());
  check("roadmap: caps hold — 12 upcoming, 8 shipped",
    (() => { const many = [];
        for (let i = 0; i < 15; i++) many.push(rmRow("u" + i, "submitted", i, i));
        for (let i = 0; i < 11; i++) many.push(rmRow("s" + i, "shipped", 100 + i, 100 + i, 900 + i));
        const s = roadmapSplit(many);
        return ROADMAP_UPCOMING_MAX === 12 && ROADMAP_SHIPPED_MAX === 8 &&
          s.upcoming.length === 12 && s.shipped.length === 8 &&
          s.upcoming[0].id === "u0" && s.shipped[0].id === "s10"; })());
  check("roadmap: an unknown status is excluded from both groups",
    (() => { const s = roadmapSplit([
        rmRow("z", "vanished", 1, 1), rmRow("a", "submitted", 2, 2)]);
      return s.upcoming.length === 1 && s.shipped.length === 0; })());
  check("roadmap: empty input gives two empty groups",
    (() => { const s = roadmapSplit([]);
      return s.upcoming.length === 0 && s.shipped.length === 0; })());
}'''
t = t.replace(anchor3, new_checks, 1)
p.write_text(t, encoding="utf-8")
print("test3.mjs patched")

# ---------- cdp_test3.mjs: port 9439 + roadmap checks ----------
p = root / "cdp_test3.mjs"
c = p.read_text(encoding="utf-8")
old_port = 'const PORT = Number(process.env.NF_PORT || 9431); // demo38:'
assert c.count(old_port) == 1, "cdp port anchor"
c = c.replace(old_port, 'const PORT = Number(process.env.NF_PORT || 9439); // demo39: its own private port (9439 — fresh: 9431 is demo38\'s, 9423 demo36/demo37\'s, 9416 demo16\'s, 9415 demo35\'s, 9407 demo33\'s, 9393 demo27\'s, 9385 demo25\'s, 9377 demo23\'s/demo26\'s, 9369 demo21\'s, 9361 demo20\'s, 9353 demo14\'s; no port from any existing tree is reused) // demo38:', 1)
anchor4 = '''  check("no page console errors", consoleErrors.length === 0,'''
assert c.count(anchor4) == 1, "cdp tail anchor"
b64_title = __import__("base64").b64encode("a lantern road".encode()).decode()
b64_body = __import__("base64").b64encode("so night paths glow".encode()).decode()
roadmap_e2e = '''  // THE ROAD AHEAD (demo39, Item #3): the board carries a
  // read-only roadmap section fed by the same stubbed ideas
  // chart the door section above drove — one shipped telling
  // already stands on it (EE 999); a second fox's told idea is
  // appended to the stub chart here, and the section must show
  // it as upcoming under its suggester's name.
  await evalJs(`(() => {
    window.__ideaScroll += "IDEA|v1|road2|Wren|1700000000000|''' + b64_title + '''|''' + b64_body + '''\\\\n";
    return true;
  })()`);
  for (let i = 0; i < 10; i++) {
    await evalJs("NOVA_FOX3.backendFlush()");
    if ((await evalJs("NOVA_FOX3.ideaState().rows.length")) === 2) break;
    await sleep(1000);
  }
  await evalJs(`(() => { const b = document.getElementById('board');
    if (b.style.display !== 'block') document.getElementById('btn-board').click(); })()`);
  await sleep(300);
  check("roadmap: the board opens (B) and the road ahead stands in it",
    (await evalJs("document.getElementById('board').style.display")) === "block" &&
    await evalJs("!!document.getElementById('board-roadmap')") === true);
  check("roadmap: the told idea shows as upcoming under its suggester's name",
    (await evalJs("document.getElementById('board-roadmap').textContent")).includes("Wren") &&
    (await evalJs("document.getElementById('board-roadmap').textContent")).includes("a lantern road") &&
    (await evalJs("document.getElementById('board-roadmap').textContent")).includes("On the way"));
  check("roadmap: the shipped idea shows in the world with its EE",
    (await evalJs("document.getElementById('board-roadmap').textContent")).includes("a bridge of bells") &&
    (await evalJs("document.getElementById('board-roadmap').textContent")).includes("EE 999"));
  await evalJs(`(() => { window.__ideaScroll = ""; return true; })()`);
  for (let i = 0; i < 10; i++) {
    await evalJs("NOVA_FOX3.backendFlush()");
    if ((await evalJs("NOVA_FOX3.ideaState().rows.length")) === 0) break;
    await sleep(1000);
  }
  await evalJs(`(() => { const b = document.getElementById('board');
    document.getElementById('btn-board').click();
    if (b.style.display !== 'block') document.getElementById('btn-board').click(); })()`);
  await sleep(300);
  check("roadmap: an empty chart shows the honest empty line",
    (await evalJs("document.getElementById('board-roadmap').textContent"))
      .includes("No ideas told yet — the telling door by Arrival is listening."));

'''
c = c.replace(anchor4, roadmap_e2e + anchor4, 1)
p.write_text(c, encoding="utf-8")
print("cdp_test3.mjs patched")
print("PATCH_OK")
