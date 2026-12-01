#!/usr/bin/env python3
"""Port the telling door (Item #1) from demo21 into demo23 (EE 974 lineage).

demo23 = cp -a of builds/demo20 (EE 974 merged build) + demo21's ideas.js.
Every edit is marker-anchored with count assertions; any mismatch aborts
before the file is written. ideaCoord is set to the registry allocation
1.1.1/1.1.7/1.1.1; demo20's gravityCoord 1.1.5 / formCoord 1.1.6 are NOT
touched, and demo21's stale formCoord 1.1.5 is NOT carried.
"""
import pathlib, sys

ROOT = pathlib.Path("/home/wbic16/nf-repo/builds")
T = ROOT / "demo23"
S = ROOT / "demo21"

def read(p): return p.read_text(encoding="utf-8")
def write(p, s): p.write_text(s, encoding="utf-8")

def rep(text, old, new, count=1, label=""):
    assert text.count(old) == count, f"REP count {text.count(old)} != {count} [{label}]: {old[:100]!r}"
    return text.replace(old, new)

def span(text, start, end, label=""):
    i = text.index(start)
    j = text.index(end, i)
    assert i >= 0 and j > i, f"SPAN fail [{label}]"
    return text[i:j]

g21 = read(S / "game3.js")
p21 = read(S / "page3.html")
t21 = read(S / "test3.mjs")
c21 = read(S / "cdp_test3.mjs")

# ================= game3.js =================
g = read(T / "game3.js")
assert 'ideaCoord' not in g and 'tellingDoor' not in g, "demo23 game3 already has door code"

# S1: idea outbox block (demo21: between ecoNote and the gift-key comment)
s1 = span(g21, "// Idea lines bound for the shared chart queue here",
          "// Random bytes for gift keys", "S1").rstrip() + "\n"
g = rep(g, "// Random bytes for gift keys: the browser's crypto, nothing else.",
        s1 + "\n// Random bytes for gift keys: the browser's crypto, nothing else.", 1, "A1")

# A2: BACKEND ideaCoord (registry allocation 1.1.7) after the formCoord line
import re
m = re.search(r'^  formCoord: "1\.1\.1/1\.1\.6/1\.1\.1",.*$', g, re.M)
assert m, "formCoord line not found"
g = g[:m.end()] + '\n  ideaCoord: "1.1.1/1.1.7/1.1.1", // the ideas scroll: tellings at the door (demo8; coordinate allocated 1.1.7 by the scroll registry, EE 974 — forms keep 1.1.6)' + g[m.end():]
# A3: BACKEND ideaRows after the formRows line
m = re.search(r'^  formRows: null,.*$', g, re.M)
assert m, "formRows line not found"
g = g[:m.end()] + '\n  ideaRows: [], // ideas actually read back, resolved to their current state' + g[m.end():]

# A4: idea flush inside backendFlush, before the read-back comment
flush = span(g21, "  // Flush the idea queue under the same discipline again:",
             "  // Read the written record and the economy ledger back", "flush").rstrip() + "\n"
g = rep(g, "  // Read the written record and the economy ledger back — only",
        flush + "\n  // Read the written record and the economy ledger back — only", 1, "A4")

# A5: idea read-back after the forms read-back try block
form_try = """    try {
      const r = await fetch(
        `${BACKEND.base}/api/v2/select?p=${BACKEND.phext}&c=${BACKEND.formCoord}`,
        { method: "GET", signal: AbortSignal.timeout(5000) });
      if (r.ok) BACKEND.formRows = parseFormChart(await r.text());
    } catch (e) { /* the forms keep their last honest state */ }"""
idea_try = span(g21, """    try {
      const r = await fetch(
        `${BACKEND.base}/api/v2/select?p=${BACKEND.phext}&c=${BACKEND.ideaCoord}`""",
             "    } catch (e) { /* the tellings keep their last honest state */ }", "idea_try")
idea_try += "    } catch (e) { /* the tellings keep their last honest state */ }"
g = rep(g, form_try, form_try + "\n" + idea_try, 1, "A5")

# A6: build the door at init
g = rep(g, "  buildIntroScreen();\n", "  buildIntroScreen();\n  buildTellingDoor();\n", 1, "A6")

# S2: door scenery + doorStep, before onResize
s2 = span(g21, "// ---------- the telling door (demo8, EE 953 design)",
          "\nfunction onResize()", "S2").rstrip() + "\n"
g = rep(g, "function onResize() {", s2 + "\nfunction onResize() {", 1, "A7")

# S3: panel glue, before the player-forms section header
s3 = span(g21, "// ---------- the telling door's panel (demo8)",
          "\n// ---------- player forms: the phext a fox wears (demo6)", "S3").rstrip() + "\n"
g = rep(g, "// ---------- player forms: the phext a fox wears (demo6)",
        s3 + "\n// ---------- player forms: the phext a fox wears (demo6)", 1, "A8")

# A9: save copy carries the idea outbox
g = rep(g, "    form: formState,\n",
        "    form: formState,\n"
        "    // demo8: tellings still waiting on this machine ride too —\n"
        "    // a waiting idea is part of the player's record, like a mark.\n"
        "    ideaOutbox: [...ideaOutbox],\n", 1, "A9")
# A10: load copy restores it
g = rep(g, '      LS.set("nova-phox-form", loadFormState(data.form || null));\n',
        '      LS.set("nova-phox-form", loadFormState(data.form || null));\n'
        '      LS.set("nova-phox-idea-outbox", Array.isArray(data.ideaOutbox) ? data.ideaOutbox : []);\n', 1, "A10")

# A11: click / tap on the aimed door opens the panel (both call sites)
g = rep(g, "      if (introScreenAimed()) { openIntroViewer(); return; }\n",
        "      if (introScreenAimed()) { openIntroViewer(); return; }\n"
        "      if (tellingDoorAimed()) { toggleIdeas(true); return; }\n", 2, "A11")

# A12: typing guard at the top of keydown
guard = """  // Typing in the telling door's fields is typing: no game verb
  // fires from inside them (a title with an "i" in it must not
  // shut the door it is being written at).
  if (e.target && (e.target.id === "idea-title" || e.target.id === "idea-body")) {
    if (e.code === "Escape") e.target.blur();
    return;
  }
"""
g = rep(g, '  if (state.splash) { dismissSplash(); return; } // any key steps the panel aside (#15)\n',
        guard + '  if (state.splash) { dismissSplash(); return; } // any key steps the panel aside (#15)\n', 1, "A12")
# A13: KeyI opens the door, before the letter-note row
g = rep(g, "  const li = LETTER_KEYS.indexOf(e.code);\n",
        "  // The telling door (demo8): I opens it from anywhere. (The\n"
        "  // letter row's note 8 keeps its number-row key, Digit8.)\n"
        '  if (e.code === "KeyI") { toggleIdeas(); return; }\n'
        "  const li = LETTER_KEYS.indexOf(e.code);\n", 1, "A13")
# A14: Escape closes the panel too
g = rep(g, '    case "Escape": if (state.introOpen) closeIntroViewer(); break;',
        '    case "Escape":\n'
        '      if (state.introOpen) closeIntroViewer();\n'
        '      if ($("ideas").style.display === "block") toggleIdeas(false);\n'
        '      break;', 1, "A14")
# A15: animate() polls the door
g = rep(g, '  if (introScreen) introScreen.visible = state.realm === "nova";\n',
        '  if (introScreen) introScreen.visible = state.realm === "nova";\n  doorStep();\n', 1, "A15")
# A16: NOVA_FOX3 handles
handles = span(g21, "  // demo8 handles: the telling door — queue, read-back, the door.",
               "  teleportTo(x, z) {", "handles").rstrip() + "\n"
g = rep(g, "  screenPos: () => (introScreen ? introScreen.position : null),\n",
        "  screenPos: () => (introScreen ? introScreen.position : null),\n" + handles, 1, "A16")

assert g.count('ideaCoord: "1.1.1/1.1.7/1.1.1"') == 1
assert '1.1.1/1.1.6/1.1.1", // the ideas scroll' not in g
write(T / "game3.js", g)
print("game3.js ported:", len(g), "bytes")

# ================= page3.html =================
p = read(T / "page3.html")
assert 'id="ideas"' not in p and 'doorline' not in p
css = span(p21, "  /* The telling door's panel (demo8): the board panel's own",
           "  #splash {", "css").rstrip() + "\n"
p = rep(p, "  #splash {", css + "\n  #splash {", 1, "P1")
p = rep(p, '<div class="overlay" id="wardline"></div>\n',
        '<div class="overlay" id="wardline"></div>\n<div class="overlay" id="doorline"></div>\n', 1, "P2")
p = rep(p, "<b>B</b> the board · <b>M</b> the map of realms",
        "<b>B</b> the board · <b>I</b> the telling door · <b>M</b> the map of realms", 1, "P3")
board_sec = span(p21, "  <h3>Leave an idea</h3>", "  <h3>Saving your game</h3>", "board").rstrip() + "\n"
p = rep(p, "  <h3>Saving your game</h3>", board_sec + "  <h3>Saving your game</h3>", 1, "P4")
panel = span(p21, '<div class="overlay hudpanel" id="ideas">',
             '<div class="overlay hudpanel" id="realms">', "panel").rstrip() + "\n"
p = rep(p, '<div class="overlay hudpanel" id="realms">',
        panel + "\n" + '<div class="overlay hudpanel" id="realms">', 1, "P5")
write(T / "page3.html", p)
print("page3.html ported:", len(p), "bytes")

# ================= build3.py =================
b = read(T / "build3.py")
b = rep(b, '''    "// ===== player forms: the phext a fox wears (source: forms.js) =====",
    re.sub(r"^export ", "", read("forms.js"), flags=re.M),
''',
        '''    "// ===== player forms: the phext a fox wears (source: forms.js) =====",
    re.sub(r"^export ", "", read("forms.js"), flags=re.M),
    "// ===== player ideas: the telling door's chart lines (source: ideas.js) =====",
    re.sub(r"^export ", "", read("ideas.js"), flags=re.M),
''', 1, "B1")
write(T / "build3.py", b)
print("build3.py ported")

# ================= test3.mjs =================
t = read(T / "test3.mjs")
imp = span(t21, 'import {\n  IDEA_TITLE_MAX, IDEA_BODY_MAX, IDEA_LIMITS,', '} from "./ideas.js";', "timp")
imp += '} from "./ideas.js";'
t = rep(t, '} from "./forms.js";\n', '} from "./forms.js";\n' + imp + "\n", 1, "T1")
sec = span(t21, "// --- player ideas (demo8): the telling door's chart lines",
           "\nconsole.log(", "tsec").rstrip() + "\n"
t = rep(t, "\nconsole.log(", "\n" + sec + "\nconsole.log(", 1, "T2")
write(T / "test3.mjs", t)
print("test3.mjs ported:", len(t), "bytes")

# ================= cdp_test3.mjs =================
c = read(T / "cdp_test3.mjs")
# C1 imports
c = rep(c, 'import { mkdtempSync, readFileSync } from "node:fs";\nimport { tmpdir } from "node:os";\nimport { join } from "node:path";',
        'import { existsSync, mkdtempSync, readFileSync } from "node:fs";\nimport { tmpdir } from "node:os";\nimport { dirname, join } from "node:path";\nimport { fileURLToPath, pathToFileURL } from "node:url";', 1, "C1")
# C2 chrome/port/url — hub-portable, demo23 private port 9377
c = rep(c, '''const CHROME = "/opt/meta-chromium/chrome";
// demo12 runs its harness on its own port: every tree's suite
// defaults to 9335, and parallel builds' Chromes collide there —
// one suite ends up driving (or killing) another's browser.
const PORT = 9352;
const URL = "file:///home/hatch/workspace/nova-fox/demo20/index.html";''',
        '''const CHROME = process.env.NF_CHROME || "/opt/meta-chromium/chrome";
const PORT = Number(process.env.NF_PORT || 9377); // demo23: its own private port (9377; 9369 is demo21's, 9361 the old demo20 harness's, 9353 demo14's) — sibling trees' harnesses share 9335 and navigate each other's pages; a shared port is the root cause of the CDP unsettled-await abort — see send() below
const URL = process.env.NF_URL || pathToFileURL(join(dirname(fileURLToPath(import.meta.url)), "index.html")).href;''', 1, "C2")
# C3 policy + spawn: demo21's exists-guarded version
c3new = span(c21, "const POLICY = process.env.NF_POLICY ||", 'let chromeErr = "";', "C3").rstrip() + "\n"
c3old = span(c, "const POLICY =", 'let chromeErr = "";', "C3old").rstrip() + "\n"
c = rep(c, c3old, c3new, 1, "C3")
# C4 send(): hardened version from demo21
send_new = span(c21, "function send(method, params = {}) {", "async function evalJs", "send").rstrip() + "\n"
send_old = span(c, "function send(method, params = {}) {", "async function evalJs", "sendold").rstrip() + "\n"
c = rep(c, send_old, send_new, 1, "C4")
# C5 evalJs: guarded version from demo21
ej_new = span(c21, "async function evalJs(expression) {", "async function keyDown", "ej").rstrip() + "\n"
ej_old = span(c, "async function evalJs(expression) {", "async function keyDown", "ejold").rstrip() + "\n"
c = rep(c, ej_old, ej_new, 1, "C5")
# C6 onclose + onmessage from demo21
om_new = span(c21, "  ws.onclose = () => {", '  await send("Runtime.enable");', "om").rstrip() + "\n"
om_old = span(c, "  ws.onmessage = (ev) => {", '  await send("Runtime.enable");', "omold").rstrip() + "\n"
c = rep(c, om_old, om_new, 1, "C6")
# C7 viewport pin before navigation (round-B)
c = rep(c, '  await send("Page.enable");\n  await send("Page.navigate", { url: URL });',
        '''  await send("Page.enable");
  await send("Emulation.setDeviceMetricsOverride", {
    width: 1280, height: 800, deviceScaleFactor: 1, mobile: false,
  });
  await send("Page.navigate", { url: URL });''', 1, "C7")
# C8 rift walk hold 6s -> 12s (round-B)
c = rep(c, "async function walkThroughRift(ms = 6000)", "async function walkThroughRift(ms = 12000)", 1, "C8")
# C9 mouse triangle: pointer-lock exit + mid-edge start (round-B)
c = rep(c, "  const triVerts = [[300, 420], [460, 220], [620, 420], [300, 420]];",
        '''  await evalJs("if (document.exitPointerLock) document.exitPointerLock()");
  await waitFor("document.pointerLockElement === null", 4000,
    "pointer lock released for the draw");
  // Vertices in draw order, STARTING MID-EDGE (the base's midpoint):
  // a stroke that starts exactly on a vertex can lose that vertex's
  // corner to classifyStroke's closing seam (demo21 round-B, EE 976).
  const triVerts = [[460, 420], [620, 420], [460, 220], [300, 420], [460, 420]];''', 1, "C9")
# C10 form-animation polling (round-B)
c = rep(c, '''  const formFrameA = await evalJs("NOVA_FOX3.formWorld().frame");
  await sleep(750);
  check("form: the worn form animates in-world, stepping its coordinates",
    (await evalJs("NOVA_FOX3.formWorld().spriteInScene")) === true &&
    (await evalJs("NOVA_FOX3.formWorld().frame")) !== formFrameA,''',
        '''  const formFrameA = await evalJs("NOVA_FOX3.formWorld().frame");
  check("form: the worn form animates in-world, stepping its coordinates",
    (await evalJs("NOVA_FOX3.formWorld().spriteInScene")) === true &&
    (await waitFor("NOVA_FOX3.formWorld().frame !== " + formFrameA,
      10000, "form frame steps")),''', 1, "C10")
# C11 idea-door section from demo21, coordinates re-pinned to 1.1.7
isec = span(c21, "  // THE TELLING DOOR (demo8, Item #1",
            '\n  check("no page console errors"', "isec").rstrip() + "\n"
n116 = isec.count("1.1.1/1.1.6/1.1.1")
assert n116 >= 6, f"idea section 1.1.6 pins: {n116}"
isec = isec.replace("1.1.1/1.1.6/1.1.1", "1.1.1/1.1.7/1.1.1")
assert "1.1.1/1.1.6/1.1.1" not in isec
c = rep(c, '  check("no page console errors", consoleErrors.length === 0,',
        isec + '\n  check("no page console errors", consoleErrors.length === 0,', 1, "C11")
write(T / "cdp_test3.mjs", c)
print("cdp_test3.mjs ported:", len(c), "bytes; idea-section 1.1.6->1.1.7 pins replaced:", n116)
print("ALL PORTS OK")
