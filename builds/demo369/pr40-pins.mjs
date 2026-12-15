// PORT-PR40 (EE 4877): PIN-PR40-* — the sense-trials enhancement (PR #40,
// codex/fox-sense-trials @ a757014) ported at file level onto exo 448a64f.
// runPr40(dirUrl) reads one tree (game3.js, page3.html, build3.py and the
// sense-trials files beside them) and returns { pins }. On pristine demo368
// every leg pin (1-4) must FAIL by name and the GUARD must PASS.
import { readFileSync, existsSync } from "node:fs";
import { spawnSync } from "node:child_process";
import { fileURLToPath } from "node:url";

const GATED = ["10", "11", "88", "92", "93", "100", "106", "112", "113", "119"];
const FIRES = { 10: "row10PortalFire", 11: "row11PortraitFire", 88: "row88StepFire", 92: "row92SwingFire", 93: "row93StrikeFire",
  100: "row100FoldFire", 106: "row106TouchFire", 112: "row112FallFire", 113: "row113CrossFire", 119: "row119TravelFire" };

export async function runPr40(dirUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const rd = (f) => { const u = new URL(f, dirUrl); return existsSync(u) ? readFileSync(u, "utf8") : null; };
  const g = rd("game3.js") || "", page = rd("page3.html") || "", b3 = rd("build3.py") || "";
  const body = (name) => { const i = g.indexOf("function " + name + "("); if (i < 0) return null; const j = g.indexOf("\n}\n", i); return j > i ? g.slice(i, j) : null; };

  // PIN-PR40-1: the ported module exposes ten gated effects over six channels, every resting scent class encodes.
  let S = null, W = null;
  try { if (rd("sense-trials.mjs")) S = await import(new URL("sense-trials.mjs", dirUrl).href); } catch (err) { S = null; }
  try { W = await import(new URL("world.js", dirUrl).href); } catch (err) { W = null; }
  let enc = false, encNote = "module absent";
  if (S && W && S.foxSenses && typeof S.installFoxSenses === "function") {
    const F = S.foxSenses, ids = Object.keys(F.features).sort();
    const resting = Object.entries(W.SCENT_CLASSES).filter(([, e]) => !e.state).map(([k]) => k);
    const bad = [];
    for (const id of ids) for (const scentClass of resting) {
      const ev = F.encode(id, { scentClass, fill: 0.5 }, null, 0);
      if (!(ev && F.valid(ev.cue))) bad.push(id + "/" + scentClass);
    }
    enc = ids.join() === [...GATED].sort().join() && F.labels.length === 6 && resting.length >= 10 && bad.length === 0;
    encNote = `ids ${ids.join(",")}; labels ${F.labels.length}; resting ${resting.length}; bad ${bad.slice(0, 3).join(",")}`;
  }
  pin("PIN-PR40-1: sense-trials.mjs exports foxSenses (ten gated rows 10/11/88/92/93/100/106/112/113/119, six channel labels) and installFoxSenses; every resting SCENT_CLASSES class encodes a valid six-channel cue on every effect", enc, encNote);

  // PIN-PR40-2: each gated fire hands its frame to the sense signal exactly once, after its own render, typeof-guarded.
  const hooks = [...g.matchAll(/\bsignalFoxSense\((\d+),/g)].map((m) => m[1]).sort();
  const wired = Object.entries(FIRES).map(([id, fn]) => {
    const b = body(fn); if (!b) return fn + ":absent";
    const call = b.indexOf(`if (typeof signalFoxSense === "function") signalFoxSense(${id}, `);
    const render = b.search(/row\d+Render\w*\(/);
    return call > 0 && render > 0 && call > render ? "" : fn + ":unwired";
  }).filter(Boolean);
  pin("PIN-PR40-2: game3.js — each of the ten gated *Fire functions signals its own row once, after its render, typeof-guarded; the hook set equals the gate's feature set",
    wired.length === 0 && hooks.join() === [...GATED].sort().join(), `hooks ${hooks.join(",")}; ${wired.join(",")}`);

  // PIN-PR40-3: the player surface — dialog, HUD dial, beacon and the Esc-menu entry, reachable by keyboard focus order.
  const panel = body("panelControls") || "";
  const surf = page.includes('<dialog id="sense-lab" aria-labelledby="sense-title">') && page.includes('<canvas hidden id="sense-hud"') &&
    page.includes('<div id="sense-beacon" hidden role="status"></div>') &&
    page.includes('<button class="menuitem" id="menu-senses">Sense trials &amp; previews</button>') &&
    panel.includes('"menu-visualbar", "menu-senses", "menu-report"');
  const scaled = (() => { const m = page.match(/<style>\n#sense-hud[\s\S]*?<\/style>/); return !!m && !/font-size:/.test(m[0]) &&
    (m[0].match(/\bfont:[^;}]*/g) || []).filter((d) => /\d+px/.test(d)).every((d) => d.includes("var(--nf-text)")); })();
  pin("PIN-PR40-3: page3.html carries the sense-lab dialog, HUD dial, beacon and the Esc-menu 'Sense trials & previews' entry (in panelControls' focus order); every sense-lab font rides --nf-text",
    surf && scaled, `surface ${surf}; text-scale ${scaled}`);

  // PIN-PR40-4: the producer bundles the module before game3.js, boots signalFoxSense after it, and runs the ported tests.
  const prod = b3.includes('subprocess.run(["node", "--test", str(HERE / "sense-trials.test.mjs")], check=True)') &&
    b3.includes('"\\n".join([sense_module, music_js + read("game3.js"), sense_boot]),') &&
    b3.includes(`sense_boot = f'var signalFoxSense = installFoxSenses(sfx, SCENT_CLASSES, "nova.senses.{sense_version}." + playerName + ".");'`);
  let tests = false, tnote = "test file absent";
  const tf = new URL("sense-trials.test.mjs", dirUrl);
  if (existsSync(tf)) {
    const r = spawnSync(process.execPath, ["--test", fileURLToPath(tf)], { encoding: "utf8", cwd: fileURLToPath(new URL(".", dirUrl)) });
    const p = /ℹ pass (\d+)/.exec(r.stdout), f = /ℹ fail (\d+)/.exec(r.stdout);
    tests = r.status === 0 && p && +p[1] >= 5 && f && +f[1] === 0;
    tnote = `status ${r.status}; pass ${p && p[1]}; fail ${f && f[1]}`;
  }
  pin("PIN-PR40-4: build3.py bundles sense-trials.mjs ahead of game3.js and boots signalFoxSense after it; the ported sense-trials.test.mjs (incl. the sense-gate coverage check) passes",
    prod && tests, `producer ${prod}; ${tnote}`);

  // PIN-PR40-G (GUARD): one inherited stamp; no unguarded signal call; world.js's scent table present.
  const stamps = g.match(/NF_SHIP_EE:\d+/g) || [];
  const unguarded = [...g.matchAll(/^.*\bsignalFoxSense\(\d+,.*$/gm)].filter((m) => !m[0].includes('typeof signalFoxSense === "function"'));
  pin("PIN-PR40-G (GUARD): game3.js carries one NF_SHIP_EE stamp; every signalFoxSense call is typeof-guarded (absent module never throws); world.js SCENT_CLASSES present",
    stamps.length === 1 && unguarded.length === 0 && !!(W && W.SCENT_CLASSES), `stamps ${stamps.join(",")}; unguarded ${unguarded.length}`);
  return { pins };
}
