// FIX-LOAD (EE 5330): PIN-FL-* — Will's playtest of the live EE 5114 build,
// 2026-12-16: "Takes too long to load" (F-GAME-145) and "Needs immersion
// during load, too" (F-GAME-146). runFixLoad(dirUrl) reads one tree's
// loader3.html, its built lite.html, build3.py, game3.js and its built
// Lite package, and returns { pins }. On pristine demo368 every leg pin
// (1-3) must FAIL by name and the GUARD must PASS.
//
// The load budget (PIN-FL-2) is DERIVED from the EE 5330 measurements
// (DIAGNOSIS-FIX-LOAD-ee5330.md): the package fell 1,206,953 -> 728,663 B
// gz once the Penny font rode beside it; the loader's own work from
// first byte of package to hand-off measured 92-94 ms on this tree.
// Budget: package <= 800,000 B gz (~10% over the measured size) and
// loader hand-off <= 500 ms of loader work + requested waits on the
// local package (5x the measured work; the EE 5114 loader requested a
// 5,000 ms wait on top of it).
import { readFileSync, existsSync, readdirSync } from "node:fs";
import { spawnSync } from "node:child_process";
import { fileURLToPath } from "node:url";

export const FIXLOAD_BUDGET = { packageGzBytes: 800000, handoffMs: 500 };

// Runs the built lite.html loader script against the tree's own package
// in a child Node (stub DOM + stub AudioContext). Timers fire at once
// but every requested delay is recorded: a wait the loader asks for
// before its hand-off counts against the budget as if it had been slept.
const SIM = String.raw`
import { readFileSync, openAsBlob } from "node:fs";
const [treeDir, gesture] = process.argv.slice(-2);
const html = readFileSync(treeDir + "/lite.html", "utf8");
const js = html.match(/<script>\n([\s\S]*)<\/script>/)[1];
const cfg = JSON.parse(js.match(/const LOADER = (\{.*?\});/)[1]);
const els = new Map();
const mk = (id) => ({ id, style: { setProperty() {} }, classList: { l: new Set(), add(c) { this.l.add(c); } }, textContent: "", href: "",
  children: [], appendChild(c) { this.children.push(c); return c; }, addEventListener() {} });
const dawn = []; let written = null, t0 = 0, handoff = null, waited = 0, waitedBeforeHandoff = 0;
globalThis.document = { getElementById: (id) => { if (!els.has(id)) els.set(id, mk(id)); return els.get(id); },
  createElement: () => mk("i"), documentElement: { style: { setProperty: (k, v) => { if (k === "--nf-dawn") dawn.push(+v); } } },
  open() {}, write(p) { written = p; handoff = performance.now() - t0; waitedBeforeHandoff = waited; }, close() {} };
const fns = new Map(), listeners = new Set(), intervals = new Set();
globalThis.window = globalThis;
globalThis.addEventListener = (ev, fn) => { listeners.add(ev); fns.set(ev, fn); };
globalThis.removeEventListener = (ev) => { listeners.delete(ev); };
const _si = setInterval, _ci = clearInterval, _st = setTimeout;
globalThis.setInterval = (f, ms) => { const h = _si(f, ms); intervals.add(h); return h; };
globalThis.clearInterval = (h) => { intervals.delete(h); _ci(h); };
globalThis.setTimeout = (f, ms) => { if (written === null) waited += Number(ms) || 0; return _st(f, 0); };
globalThis.requestAnimationFrame = () => { throw new Error("loader must not run a frame loop"); };
const audio = { made: 0, closed: 0, oscillators: 0 };
class P { constructor() { this.value = 0; } setTargetAtTime() {} setValueAtTime() {} exponentialRampToValueAtTime() {} }
globalThis.AudioContext = class { constructor() { audio.made++; this.currentTime = 0; this.destination = {}; }
  createGain() { return { gain: new P(), connect() {} }; } createBiquadFilter() { return { frequency: new P(), connect() {} }; }
  createOscillator() { audio.oscillators++; return { frequency: new P(), connect() {}, start() {}, stop() {} }; }
  close() { audio.closed++; return Promise.resolve(); } };
globalThis.fetch = async () => new Response(await openAsBlob(treeDir + "/" + cfg.packageUrl));
URL.createObjectURL = () => "blob:nf";
globalThis.location = { reload() {} };
t0 = performance.now();
new Function(js)();
let soundAfterGesture = null;
if (gesture === "gesture" && fns.has("pointerdown")) { fns.get("pointerdown")(); soundAfterGesture = window.__NF_LOADER.sound || null; }
await new Promise((r) => _st(r, 1200));
const S = window.__NF_LOADER;
const stars = els.has("nf-stars") ? els.get("nf-stars").children : [];
console.log(JSON.stringify({ handoffMs: handoff, waitedBeforeHandoff, phase: S.phase, arrival: S.arrival ?? null,
  dawnMonotone: dawn.every((v, i) => i === 0 || v >= dawn[i - 1]), dawnLast: dawn.length ? dawn[dawn.length - 1] : null, dawnSteps: dawn.length,
  stars: [[...stars].filter((c) => c.classList.l.has("lit")).length, stars.length, cfg.scrollCount],
  wrote: !!written && written.includes('src="blob:nf"'), liveIntervals: intervals.size, liveListeners: [...listeners],
  audio, soundAfterGesture, soundAtEnd: S.sound ?? null,
  shellFont: written ? (written.includes("data:font/woff2") ? "embedded" : (written.match(/url\("(assets\/[^"]*Penny-v1\.woff2)"\)/) || [])[1] || "none") : null }));
`;

function simulate(dir, gesture) {
  const r = spawnSync(process.execPath, ["--input-type=module", "-e", SIM, "--", dir, gesture ? "gesture" : "none"], { encoding: "utf8", timeout: 60000 });
  try { return JSON.parse(r.stdout.trim().split("\n").pop()); } catch { return { error: (r.stderr || r.stdout || "").slice(0, 200) }; }
}

export async function runFixLoad(dirUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const dir = fileURLToPath(dirUrl).replace(/\/$/, "");
  const rd = (f) => { const u = new URL(f, dirUrl); return existsSync(u) ? readFileSync(u, "utf8") : ""; };
  const src = rd("loader3.html"), lite = rd("lite.html"), b3 = rd("build3.py"), game = rd("game3.js");
  const cfgM = lite.match(/const LOADER = (\{.*?\});/);
  const cfg = cfgM ? JSON.parse(cfgM[1]) : null;
  const pkgPath = cfg ? new URL(cfg.packageUrl, dirUrl) : null;

  // PIN-FL-1: the loader structure — no blocking hold; the package request
  // leads from <head> at high priority; the font is preloaded beside it at
  // low priority; the poster yields; settle() ends every loader timer,
  // listener and sound before the hand-off and on failure.
  const head = lite.slice(0, lite.indexOf("</head>"));
  const pre = cfg && head.includes(`<link rel="preload" href="${cfg.packageUrl}" as="fetch" crossorigin="anonymous" fetchpriority="high">`) &&
    /<link rel="preload" href="assets\/[^"]+\/Penny-v1\.woff2" as="font" type="font\/woff2" crossorigin="anonymous" fetchpriority="low">/.test(head);
  const noHold = !src.includes("LOADER_MIN_VISIBLE_MS") && !lite.includes("LOADER_MIN_VISIBLE_MS") && !/await new Promise\(\(r\) => setTimeout/.test(lite);
  const settle = /function settle\(\) \{\n  clearInterval\(trailTimer\);\n  for \(const ev of LISTEN_EVENTS\) window\.removeEventListener\(ev, listen\);\n  loadSound\.end\(\);\n\}/.test(src) &&
    /settle\(\);\n  document\.open\(\);/.test(src) && /function fail\(err\) \{\n  settle\(\);/.test(src) && src.includes("const trailTimer = setInterval(");
  const prio = src.includes('fetch(LOADER.packageUrl, { priority: "high" })') && src.includes('src="assets/cover.jpg" fetchpriority="low"') &&
    src.includes("<!--__LOADER_PRELOAD__-->") && !lite.includes("<!--__LOADER_PRELOAD__-->");
  pin("PIN-FL-1: the Lite loader structure — no blocking hold; <head> preloads the package (high) and the Penny font (low); the poster yields; settle() stops the trail timer, the listen handlers and the load sound before hand-off and on failure",
    noHold && pre && settle && prio, `noHold ${noHold}; preload ${!!pre}; settle ${settle}; priority ${prio}`);

  // PIN-FL-2: the load budget (DERIVED, see header) — package bytes, the
  // font beside it, and the loader's own hand-off time on the real package.
  const gzBytes = pkgPath && existsSync(pkgPath) ? readFileSync(pkgPath).length : null;
  const fontLinked = b3.includes('shell_text = stamp(link_font(read("page3.html")))') && b3.includes("def link_font(text):");
  const fontBeside = cfg ? existsSync(new URL(`assets/${cfg.ee}/Penny-v1.woff2`, dirUrl)) : false;
  const sim = gzBytes ? simulate(dir, false) : { error: "package absent" };
  const handoff = sim.handoffMs != null ? sim.handoffMs + (sim.waitedBeforeHandoff || 0) : null;
  pin(`PIN-FL-2: the load budget (DERIVED EE 5330): package <= ${FIXLOAD_BUDGET.packageGzBytes} B gz with the Penny font beside it, not inside it; loader hand-off <= ${FIXLOAD_BUDGET.handoffMs} ms of work + requested waits on the tree's own package`,
    gzBytes !== null && gzBytes <= FIXLOAD_BUDGET.packageGzBytes && fontLinked && fontBeside && sim.shellFont && sim.shellFont !== "embedded" &&
      handoff !== null && handoff <= FIXLOAD_BUDGET.handoffMs && sim.wrote === true,
    `gz ${gzBytes}; font linked ${fontLinked}; beside ${fontBeside}; shell font ${sim.shellFont}; hand-off ${handoff == null ? sim.error : Math.round(sim.handoffMs) + " ms + waits " + sim.waitedBeforeHandoff + " ms"}`);

  // PIN-FL-3: immersion during load (F-GAME-146) — the world arrives on real
  // progress: the light (--nf-dawn) only rises and reaches 1, one star per
  // package scroll lights, sound starts on the player's first act and closes
  // at the hand-off, and nothing of the loader runs on (no frame loop, no
  // live interval or listener after hand-off).
  const g = gzBytes ? simulate(dir, true) : { error: "package absent" };
  const arrives = sim.dawnMonotone === true && sim.dawnLast === 1 && sim.dawnSteps > 3 && sim.stars && sim.stars[0] === sim.stars[2] && sim.stars[1] === sim.stars[2];
  const quiet = sim.liveIntervals === 0 && Array.isArray(sim.liveListeners) && sim.liveListeners.length === 0 && sim.audio && sim.audio.made === 0;
  const sound = g.soundAfterGesture === "on" && g.audio && g.audio.made === 1 && g.audio.closed === 1 && g.audio.oscillators >= 2 && g.soundAtEnd === "closed" &&
    g.liveIntervals === 0 && g.liveListeners.length === 0;
  const driven = /const span = ARRIVAL_SPANS\[phase\];\n  if \(span\) arrive\(/.test(src) && (src.match(/\barrive\(/g) || []).length === 2;
  pin("PIN-FL-3: immersion during load (F-GAME-146) — light and stars arrive only from real progress (monotone, reaching full, one star per scroll); sound starts on the player's first act and closes at hand-off; no frame loop, interval or listener outlives the load",
    arrives && quiet && sound && driven,
    `arrives ${arrives} (steps ${sim.dawnSteps}, stars ${JSON.stringify(sim.stars)}); silent-without-act ${quiet}; sound ${sound} (${JSON.stringify(g.audio)}); driven ${driven}`);

  // PIN-FL-G (GUARD): one inherited stamp in the loader; Full still embeds the
  // font (F-GAME-68); the F-GAME-5 >=5000 ms bar floor stands in the game's
  // own bars; the cover poster is still the loader's lead visual.
  const stamps = lite.match(/NF_SHIP_EE:\d+/g) || [];
  const full = rd("index.html");
  const floor = game.includes("const BOOT_MIN_VISIBLE_MS = 5000") && game.includes("5000 - (Date.now() - shownAt)");
  const poster = /<img id="nf-cover-poster" src="assets\/cover\.jpg"/.test(lite);
  pin("PIN-FL-G (GUARD): lite.html carries one NF_SHIP_EE stamp; index.html (Full) still embeds Penny v1; the game's own bars keep the F-GAME-5 5000 ms floor; the cover poster leads the loader",
    stamps.length === 1 && full.includes("data:font/woff2;base64,") && floor && poster,
    `stamps ${stamps.join(",")}; full font ${full.includes("data:font/woff2;base64,")}; floor ${floor}; poster ${poster}`);
  return { pins };
}
