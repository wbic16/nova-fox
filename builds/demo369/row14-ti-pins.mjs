// ROW-14-TI (EE 4061, ported from EE 3272) — pre-registered pins PIN-R14-1..4 (DIAGNOSIS-ROW-14-TI-ee3272.md).
// House style: state assertions on the tree's own game3.js, build3.py and
// built output, no browser. PIN-R14-5 is the test3.mjs section that runs
// these in-tree. row14Pins(treeUrl, baseUrl) runs every pin on the tree at
// treeUrl; baseUrl is the pristine tree the guard compares against. Run
// against pristine demo368 the same logic is the fail-on-baseline evidence:
// demo368 FAILS PIN-R14-1..3 (the registry source, no time carrier) and
// HOLDS PIN-R14-4 (the guard). The expectations below are written here,
// never read from the tree under test (a tree cannot grade itself).
import { readFileSync, existsSync } from "node:fs";
import { gunzipSync } from "node:zlib";
import { createHash } from "node:crypto";

// The Lite package's part list as build3.py has carried it since BA-2 (the fix's own literal).
export const PART_LIST = ["three", "wasm-core", "narration", "intro", "world",
  "economy", "identity", "persistence", "solver", "forms", "speedrun", "banter",
  "scheme", "glass", "ideas", "collectibles", "questgivers", "xfactor", "gdial",
  "feedback", "shiplog", "mp", "fkeys", "textscale", "music", "game", "telemetry"];
const BANNED = ["harness", "probe", "instrumentation", "telemetry", "snapshot", "#24", "modularization", "micro-optimization", "part_names"];
const SEAM_MS = 20000; // the standing poll's shipped period
const EPOCH0 = 1795327200, EPOCH_S = 420;
const epochAt = (ms) => Math.floor((ms / 1000 - EPOCH0) / EPOCH_S) + 1; // the ship-stamp formula (game3.js header)
const sha = (t) => createHash("sha256").update(t).digest("hex");

const BUILD3_LITERAL = `    PART_NAMES = ["three", "wasm-core", "narration", "intro", "world",
                  "economy", "identity", "persistence", "solver", "forms", "speedrun", "banter",
                  "scheme", "glass", "ideas", "collectibles", "questgivers", "xfactor", "gdial",
                  "feedback", "shiplog", "mp", "fkeys", "textscale", "music", "game", "telemetry"]
`;
// build3.py with the EE 4061 NF-PART-TABLE blocks lifted and the PART_NAMES
// literal put back at its Lite-branch site: byte-identical to the pre-item
// producer when the hoist and the write are the only change.
// Preserve the original KF-10 and BA2-4 hashes. Undo only the two exact
// sense-trial edits before reconstructing the historical producer.
const senseSetup = [
  "subprocess.run([\"node\", \"--test\", str(HERE / \"sense-trials.test.mjs\")], check=True)",
  "sense_source = read(\"sense-trials.mjs\")",
  "sense_version = hashlib.sha256(sense_source.encode()).hexdigest()[:16]",
  "sense_module = re.sub(r\"^export \", \"\", sense_source, flags=re.M)",
  "sense_boot = f'var signalFoxSense = installFoxSenses(sfx, SCENT_CLASSES, \"nova.senses.{sense_version}.\" + playerName + \".\");'",
  "",
  "",
].join("\n");
// PORT-PR40 (EE 4877): the sense-trials page edits — the dialog's <style>, the dialog/HUD/beacon
// markup and the Esc-menu button — exactly these three insertions, stripped before the page compare.
const sensePage = [
  "<style>\n#sense-hud { position:fixed; pointer-events:none; left:4vw; top:36%; width:clamp(88px,10vw,140px); z-index:95 }\n#sense-lab { box-sizing:border-box; width:min(94vw,500px); max-height:92dvh; overflow:auto; padding:18px; border:1px solid #647f98; border-radius:18px; background:#0a1726; color:#f1f6ff; font:calc(15px * var(--nf-text))/1.4 system-ui; }\n#sense-lab::backdrop { background:#020915dc }\n#sense-lab button,#sense-lab select { margin:3px 0; background:#192d43; border:1px solid #52718e; border-radius:8px; color:inherit; padding:8px; font:inherit; cursor:pointer }\n#sense-lab button:disabled { opacity:.5 }\n#sense-lab #sense-start,#sense-lab #sense-check { background:#94ead8; color:#071722 }\n#sense-lab label { display:flex; align-items:center; justify-content:space-between; gap:6px; flex-wrap:wrap }\n#sense-sample { width:124px; display:block; margin:auto }\n#sense-message,#sense-status { color:#94ead8; margin:6px 0 }\n#sense-lab h2 { margin:0; font:600 calc(22px * var(--nf-text)) system-ui }\n#sense-close { float:right }\n#sense-preview-panel { margin:8px 0; border-block:1px solid #395367; padding:8px 0; font:calc(14px * var(--nf-text)) system-ui }\n#sense-preview { width:20px; height:20px; accent-color:#94ead8 }\n#sense-preview-state,#sense-copy-state { color:#94ead8 }\n#sense-report { width:100%; min-height:110px; background:#07111d; color:inherit; padding:8px }\n#sense-beacon { position:fixed; pointer-events:none; z-index:96; left:4vw; top:29%; max-width:80vw; background:#07111ded; color:#94ead8; border-radius:8px; padding:6px 10px; font:calc(14px * var(--nf-text)) system-ui }\n</style>\n",
  "<canvas hidden id=\"sense-hud\" width=\"300\" height=\"300\" aria-hidden=\"true\"></canvas>\n<div id=\"sense-beacon\" hidden role=\"status\"></div>\n<dialog id=\"sense-lab\" aria-labelledby=\"sense-title\">\n  <button id=\"sense-close\">Close</button>\n  <h2 id=\"sense-title\">Sense trials</h2>\n  <select aria-label=\"Feature\" id=\"sense-feature\"></select>\n  <section id=\"sense-preview-panel\">\n    <label>Preview this unreleased effect for this session <input type=\"checkbox\" autocomplete=\"off\" id=\"sense-preview\"></label>\n    <div id=\"sense-preview-state\" role=\"status\"></div>\n    <form id=\"sense-response\" hidden>\n      <div id=\"sense-live-fields\"></div>\n      <button>Record observation</button>\n      <button type=\"button\" id=\"sense-discard\">Discard</button>\n    </form>\n    <div id=\"sense-sharing\" hidden>\n      <p>Last 20 observations, stored in memory until reload. Copy and paste into feedback to share.</p>\n      <textarea aria-label=\"Preview report\" readonly id=\"sense-report\"></textarea>\n      <button id=\"sense-copy\">Copy report</button>\n      <button id=\"sense-feedback\">Open feedback \u2197</button>\n      <button id=\"sense-erase\">Clear report</button>\n      <div id=\"sense-copy-state\" role=\"status\"></div>\n    </div>\n  </section>\n  <section id=\"sense-training\">\n  <div id=\"sense-status\" role=\"status\"></div>\n  Recognize each signal in 4 of the last 5 trials to unlock this effect. Headphones help.\n  <details><summary>Read the dial</summary>\n    The diamond counts events clockwise. Listen for a low thud, dry tap or bright ping, then two notes tracking change.\n    Read scent from the colored ring and amount from the fill. The outer sweep lasts 0.8, 1.5 or 2.4 seconds depending on the gap between events.\n    Choose any signals below to practice them. Leave others blank for a surprise. Blind trials randomize all six. Scores stay in this browser.\n  </details>\n  <canvas id=\"sense-sample\" width=\"300\" height=\"300\"></canvas>\n  <button id=\"sense-practice\">Practice</button>\n  <button id=\"sense-start\">Blind trial</button>\n  <button id=\"sense-replay\">Replay</button>\n  <div id=\"sense-message\" role=\"status\"></div>\n  <form id=\"sense-form\"><div id=\"sense-fields\"></div><button id=\"sense-check\">Check all six</button></form>\n  <label>Show in play <input type=\"checkbox\" id=\"sense-enabled\"></label>\n  <button id=\"sense-reset\">Reset this effect</button>\n  </section>\n</dialog>\n\n",
  "    <button class=\"menuitem\" id=\"menu-senses\">Sense trials &amp; previews</button>\n",
];
const stripSensePage = (s) => sensePage.reduce((t, x) => t.replace(x, ""), s);
// FIX-LOAD (EE 5330, F-GAME-145) named re-pin: the Lite producer links the
// Penny font beside the package and writes the loader's <head> preloads.
// Exactly its marked FIX-LOAD blocks and the one shell line are undone here,
// so every hash guard measured through this function still sees the
// pre-item producer when those are the only change.
export function undoFixLoad(b) {
  return b
    .replace(/# FIX-LOAD-BEGIN \(EE 5330, F-GAME-145\)[\s\S]*?# FIX-LOAD-END\n\n\n/, "")
    .replace(/ {4}# FIX-LOAD-BEGIN \(EE 5330\): the linked font ships beside the package\.\n[\s\S]*? {4}# FIX-LOAD-END\n/, "")
    .replace(/ {4}# FIX-LOAD-BEGIN \(EE 5330\): the package request starts from <head>,\n[\s\S]*? {4}# FIX-LOAD-END\n/, "")
    .replace('    shell_text = stamp(link_font(read("page3.html")))  # FIX-LOAD: font rides beside the package\n',
             '    shell_text = stamp(embed_font(read("page3.html")))\n');
}
export function restorePartTable(b) {
  b = undoFixLoad(b);
  b = b.replace(senseSetup, "")
       .replace("    \"\\n\".join([sense_module, music_js + read(\"game3.js\"), sense_boot]),", '    music_js + read("game3.js"),');
  if (!b.includes("# NF-PART-TABLE-BEGIN")) return b;
  let t = b.replace(/# NF-PART-TABLE-BEGIN[\s\S]*?# NF-PART-TABLE-END\n\n/, "");
  t = t.replace(/# NF-PART-TABLE-WRITE-BEGIN[\s\S]*?# NF-PART-TABLE-WRITE-END\n/, "");
  const at = "    module_coords = []\n";
  return t.split(at).length === 2 ? t.replace(at, BUILD3_LITERAL + at) : t;
}

function funcBody(src, name) {
  const i = src.indexOf("function " + name + "(");
  if (i < 0) return "";
  const j = src.indexOf("\n}\n", i);
  return j < 0 ? "" : src.slice(i, j + 2);
}
function slice(src, from, to) {
  const i = src.indexOf(from);
  if (i < 0) return null;
  const j = src.indexOf(to, i + from.length);
  return j < 0 ? null : src.slice(i, j);
}
function recipeOf(game) {
  const q = slice(game, "// Q6-BEGIN", "// Q6-END");
  if (!q) return null;
  try { return new Function(q + "; return { surfaceRecipe };")().surfaceRecipe; } catch (e) { return null; }
}
// The wiring's facts + renewal functions, run against stubs (the real recipe).
function wiringHarness(game, recipe, table) {
  const facts = funcBody(game, "ba2PartsFacts"), renew = funcBody(game, "ba2PartsRenew");
  if (!facts || !renew || !recipe) return null;
  const code = "var ba2PartsSeam, ba2PartsSeamAt; const SHIP_EE = '3153'; const NF_PART_TABLE = TABLE;\n" +
    "const els = { menu: { style: { display: 'none' } }, 'world-lines': { style: { display: 'none' } } }; const $ = (id) => els[id] || null;\n" +
    "const sounds = [], renders = []; const sfx = { impactSound: (...a) => sounds.push(a) };\n" +
    "function ba2RenderWorld() { renders.push(surfaceRecipe('parts', ba2PartsFacts(NOW.t))); }\n" +
    facts + "\n" + renew + "\n" +
    "return { facts: ba2PartsFacts, renew: ba2PartsRenew, open: (on) => { els.menu.style.display = on ? 'block' : 'none'; els['world-lines'].style.display = on ? 'block' : 'none'; }, sounds, renders };";
  try { return new Function("TABLE", "surfaceRecipe", "epochEE", "NOW", code)(table, recipe, epochAt, NOW_REF); } catch (e) { return null; }
}
const NOW_REF = { t: 0 };

export async function row14Pins(treeUrl, baseUrl) {
  const rd = (u, f) => { try { return readFileSync(new URL(f, u), "utf8"); } catch (e) { return ""; } };
  const game = rd(treeUrl, "game3.js"), built = rd(treeUrl, "_built_module3.mjs"), b3 = rd(treeUrl, "build3.py");
  const ee = (game.match(/NF_SHIP_EE:(\d+)/) || [])[1] || "";
  const recipe = recipeOf(game);
  const notes = {}, pins = [];
  const pin = (id, fn) => { let ok = false; try { ok = !!fn(); } catch (e) { ok = false; notes[id] = (notes[id] ? notes[id] + "; " : "") + "threw " + e.message; } pins.push({ id, ok }); };

  // PIN-R14-1: the surface presents the fix itself — the package's own part table, from the game's own data.
  pin("PIN-R14-1", () => {
    const m = built.match(/const NF_PART_TABLE = (\[[^\]]*\]);/);
    const tbl = m ? JSON.parse(m[1]) : null;
    if (!tbl || JSON.stringify(tbl) !== JSON.stringify(PART_LIST)) { notes["PIN-R14-1"] = "built table " + (m ? m[1].slice(0, 60) : "absent"); return false; }
    const man = JSON.parse(rd(treeUrl, `assets/${ee}/manifest.json`) || "null");
    const named = man && man.package && man.package.moduleNames ? Object.values(man.package.moduleNames).filter((n) => n !== "join") : [];
    if (JSON.stringify(named) !== JSON.stringify(tbl)) { notes["PIN-R14-1"] = "manifest moduleNames differ"; return false; }
    let lite = "";
    try { lite = gunzipSync(readFileSync(new URL(`assets/${ee}/nova-fox.phext.gz`, treeUrl))).toString("utf8"); } catch (e) { lite = ""; }
    const lm = [...lite.matchAll(/const NF_PART_TABLE = (\[[^\]]*\]);/g)];
    if (lm.length !== 1 || JSON.stringify(JSON.parse(lm[0][1])) !== JSON.stringify(PART_LIST)) { notes["PIN-R14-1"] = "Lite package lacks the table"; return false; }
    if (!/const NF_PART_TABLE = \/\*__NF_PART_TABLE__\*\/null;/.test(game)) return false; // the unbuilt source carries the mark, honest-empty
    const pf = funcBody(game, "ba2PartsFacts");
    if (!pf.includes("NF_PART_TABLE") || /NF_VARIANT_HOST/.test(pf)) { notes["PIN-R14-1"] = "facts not sourced from the part table"; return false; }
    if (!recipe) return false;
    const d = recipe("parts", { buildEE: 3153, nowEE: 3153, parts: PART_LIST.slice(), seam: 0 });
    const partRows = d.rows.slice(1);
    const inOrder = partRows.length === PART_LIST.length && partRows.every((r, i) => r.part === PART_LIST[i] && r.glyph === "FILL");
    const worded = d.lines.slice(1, 1 + PART_LIST.length).every((l) => l.length > 8 && !/no words for/.test(l));
    const clean = [d.title, ...d.lines].every((x) => !BANNED.some((w) => String(x).toLowerCase().includes(w)));
    const empty = recipe("parts", { buildEE: 3153, nowEE: 3153, parts: null }).lines.includes("This build carries no list of its parts this page can read.");
    const odd = recipe("parts", { buildEE: 3153, nowEE: 3153, parts: ["world", 7] });
    const oddOk = odd.rows[2].glyph === "SPLIT" && odd.lines[2] === "A part whose name could not be read." && odd.readable === 1;
    notes["PIN-R14-1"] = `rows ${partRows.length}, ordered ${inOrder}, worded ${worded}, clean ${clean}, empty ${empty}, unreadable ${oddOk}`;
    return inOrder && worded && clean && empty && oddOk && d.readable === PART_LIST.length;
  });

  // PIN-R14-2: Ti on the live epoch clock — the reading, the age class and the NOTCH change as epochs turn.
  pin("PIN-R14-2", () => {
    if (!recipe) return false;
    const at = (k) => recipe("parts", { buildEE: 3153, nowEE: 3153 + k, parts: PART_LIST.slice(), seam: 0 });
    const s = [0, 1, 7, 600, 1200].map(at);
    const head = s.map((d) => d.lines[0]);
    const distinct = new Set(head).size === 5 && head[1].includes("EE 3154") && head[1].includes("1 epoch on") && head[2].includes("7 epochs on") && head[4].includes("EE 4353");
    const glyphs = s.map((d) => d.rows[0].glyph).join(","), classes = s.map((d) => d.rows[0].scent).join(",");
    const partsFollow = s.every((d) => d.rows.slice(1).every((r) => r.scent === d.rows[0].scent && r.age === d.rows[0].age));
    const shape = glyphs === "FILL,NOTCH,NOTCH,NOTCH,NOTCH" && classes === "S-COLD,S-GROWTH,S-GROWTH,S-EARTH,S-STONE";
    // the facts read the live clock at each call: two readings 420 s apart differ by one epoch
    const h = wiringHarness(game, recipe, PART_LIST.slice());
    const t0 = (EPOCH0 + (3160 - 1) * EPOCH_S) * 1000 + 1000;
    const live = !!h && h.facts(t0).nowEE === 3160 && h.facts(t0 + EPOCH_S * 1000).nowEE === 3161 && h.facts(t0).buildEE === "3153";
    const mark = /NOTCH: "[^"]+"/.test(funcBody(game, "ba2AppendSection"));
    notes["PIN-R14-2"] = `glyphs ${glyphs}; classes ${classes}; distinct ${distinct}; live ${live}; notch mark ${mark}`;
    return distinct && shape && partsFollow && live && mark;
  });

  // PIN-R14-3: Ti on the 20 s seam — the renewal mark walks one part per tick, the phase bar fills between ticks, a tick sounds when open.
  pin("PIN-R14-3", () => {
    if (!recipe) return false;
    const h = wiringHarness(game, recipe, PART_LIST.slice());
    if (!h) return false;
    const base = (EPOCH0 + 3160 * EPOCH_S) * 1000;
    NOW_REF.t = base;
    const f0 = recipe("parts", h.facts(base));
    const waits = f0.marker === null && f0.lines.includes("The first renewal has not come — the mark waits for it.");
    const idx = [];
    for (let k = 1; k <= PART_LIST.length + 2; k++) { NOW_REF.t = base + k * SEAM_MS; h.renew(NOW_REF.t); idx.push(recipe("parts", h.facts(NOW_REF.t)).marker.index); }
    const walks = idx.slice(0, PART_LIST.length).every((v, i) => v === i + 1) && idx[PART_LIST.length] === 1 && idx[PART_LIST.length + 1] === 2;
    const closedQuiet = h.sounds.length === 0 && h.renders.length === 0;
    const tAt = base + (PART_LIST.length + 2) * SEAM_MS;
    const fr = [0, 5000, 10000, 19999].map((dt) => recipe("parts", h.facts(tAt + dt)).marker.frac);
    const fills = fr[0] === 0 && fr[1] > 0.2 && fr[1] < 0.3 && fr[2] === 0.5 && fr[3] > 0.99 && fr[3] < 1;
    const dOne = recipe("parts", h.facts(tAt));
    const marked = dOne.lines.filter((l) => l.startsWith("▸ ")).length === 1 && dOne.lines[dOne.marker.index].startsWith("▸ ") &&
      dOne.lines.some((l) => l.includes(`Renewed ${PART_LIST.length + 2} times`));
    h.open(true); NOW_REF.t = tAt + SEAM_MS; h.renew(NOW_REF.t);
    const openTick = h.sounds.length === 1 && h.sounds[0].join(",") === "M6,A4,0.25" && h.renders.length === 1 && h.renders[0].marker.index === 1 + ((PART_LIST.length + 2) % PART_LIST.length) && h.renders[0].marker.frac === 0;
    const seamLine = /setInterval\(\(\) => \{ ba1PollProving\(\); ba2PartsRenew\(\); backendProbe\(\)[^\n]*\}, 20000\);/.test(game);
    const poll = /setInterval\(ba2PollWorld, 250\)/.test(game) && funcBody(game, "ba2RenderWorld").includes("ba2PartsFacts()");
    notes["PIN-R14-3"] = `waits ${waits}; walk ${idx.slice(0, 4).join(",")}..${idx.slice(-3).join(",")}; quiet-closed ${closedQuiet}; frac ${fr.map((x) => x.toFixed(2)).join(",")}; open tick ${openTick}; seam ${seamLine}; poll ${poll}`;
    return waits && walks && closedQuiet && fills && marked && openTick && seamLine && poll;
  });

  // PIN-R14-4 (GUARD): nothing else moved — the producer is the pre-item build3.py with the hoist and the
  // write as its only change; the modules recipe, the module table, the slope record and the page are untouched;
  // the section renderer gains only the NOTCH mark and the part's name as data; the stamp is inherited, once.
  // EE 4025 named re-pin (ROW-60-SMTA): the modules recipe gains row 60's own rows field and
  // ba2AppendSection gains row 60's one modules-section call — normalized in normQ6 / strip
  // above, exactly those two changes and nothing else.
  pin("PIN-R14-4", () => {
    const bb = rd(baseUrl, "build3.py"), gb = rd(baseUrl, "game3.js");
    if (!bb || !gb) { notes["PIN-R14-4"] = "baseline absent"; return false; }
    const prod = restorePartTable(b3) === bb;
    const same = (a, z) => { const x = slice(game, a, z), y = slice(gb, a, z); return x !== null && x === y; };
    // EE 4061 port restatement (same adaptation class as Row 12's PIN-R12TI-6): demo369's Q6 block differs from
    // demo368's by the shipped Row 31 deathrecord hardcoreShape lines (EE 3451-3452) — normalized on both sides;
    // page3.html and the stamp differ only by each tree's own EE number — normalized likewise.
    // The parts-section call row14RenderSection is lifted out of this renderer compare. PIN-R14G-3 runs that draw. The rest of the renderer is compared.
    const normQ6 = (s) => s === null ? null : s
      .replace('  const rows = mods.map((m) => ({ scent: "S-GLIMMER", verb: m.present ? "place" : "break", glyph: m.present ? BA2_VERB_GLYPH.place : BA2_VERB_GLYPH.break, present: !!m.present, module: typeof m.name === "string" ? m.name : null })); // ROW60 (EE 4025): each piece\'s own row — the resolved class name (Sm) and its shape-state mark (Ta)\n', '')
      .replace('    lines, rows, marker, accent: "S-GLIMMER", musicTint: null, shapeFamily: "FIGURE",', '    lines, marker, accent: "S-GLIMMER", musicTint: null, shapeFamily: "FIGURE",')
      .replace('      const hs31 = f && f.hardcoreShape ? f.hardcoreShape : null;\n      if (hs31 && hs31.verb === "SPLIT") lines.push("The golden frame stands split across its top — the burn took the chosen home.");\n      else if (hs31) lines.push("The golden frame stands whole across its top — the rescue burned nothing.");\n      return { kind: "surface", family: "deathrecord", surface: "viewports", title: "Where the fox has fallen", lines,\n        ...(hs31 ? { shapeFamily: hs31.family, shapeVerb: hs31.verb, silhouetteKey: hs31.silhouetteKey } : {}) };', '      return { kind: "surface", family: "deathrecord", surface: "viewports", title: "Where the fox has fallen", lines };');
    const q6same = (() => { const x = slice(game, "function ba2ModulesRecipe(f) {", "// Q6-END"), y = slice(gb, "function ba2ModulesRecipe(f) {", "// Q6-END"); return x !== null && normQ6(x) === normQ6(y); })();
    const regions = q6same && same("// Row 60: the standing module table.", "// BA2-WIRE-END") &&
      same("// BA2-WIRE-END", "function ba2AppendSection(") && same("function ba2RenderWorld() {", "// ---------- BA-3 (EE 3007) wiring");
    const strip = (t) => t.replace(', NOTCH: "◪" }; // Ta: the shape-state mark (data attribute carries the verb name); NOTCH (EE 4061, row 14): the build behind the live epoch', " }; // Ta: the shape-state mark (data attribute carries the verb name)")
      .replace('  if (desc.section === "modules") row60RenderSection(sec, desc); // ROW60 (EE 4025): the modules section\'s own Sm+Ta glyph, drawn at render\n', "")
      .replace('  if (desc.section === "parts") row14RenderSection(sec, desc); // ROW14: the parts section\'s own class glyph, shape fill and seam phase\n', "")
      .replace("      if (row.part) d.dataset.part = row.part; // row 14 (EE 4061): the package's own name for the part\n", "");
    const sect = strip(funcBody(game, "ba2AppendSection")) === funcBody(gb, "ba2AppendSection");
    const normPage = (s) => stripSensePage(s).replace(/Nova Fox \(EE\d+\)/, "Nova Fox (EE)"); // PORT-PR40: sense-trials page edits normalized
    const page = normPage(rd(treeUrl, "page3.html")) === normPage(rd(baseUrl, "page3.html"));
    const stamp = (game.match(/NF_SHIP_EE:\d+/g) || []).length === 1 && (gb.match(/NF_SHIP_EE:\d+/g) || []).length === 1;
    notes["PIN-R14-4"] = `producer ${prod}; regions ${regions}; renderer ${sect}; page ${page}; stamp ${stamp}`;
    return prod && regions && sect && page && stamp;
  });

  return { pins, notes, failed: pins.filter((p) => !p.ok).map((p) => p.id), sha };
}

if (process.argv[1] && import.meta.url.endsWith(process.argv[1].split("/").pop())) {
  const here = new URL("./", import.meta.url), base = new URL("../demo368/", import.meta.url);
  const R = await row14Pins(here, existsSync(new URL("game3.js", base)) ? base : here);
  for (const p of R.pins) console.log(p.ok ? "  ok " : "FAIL ", p.id, R.notes[p.id] || "");
}
