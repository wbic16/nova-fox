// PORT-168LAG (EE 4878): the arrival probe — the instrument behind
// DIAGNOSIS-PORT-168LAG.md's before/after numbers. Drives the REAL
// crossing (key the tune, walk into the standing rift; once the transit
// stands, the fox is set at along = TUNNEL_LEN - 2 on the bore's own
// axis so the next frame's transitStep crosses through the shipped
// crossThroughRift -> doCross) in headless Chrome, and measures
//  (a) frame gaps around the crossing (an in-page rAF recorder): the
//      crossing frame, the worst frame after it, time to settle, and
//  (b) the per-component CPU split of the crossing frame (CDP Profiler,
//      100 us sampling; DRILL names functions to split one level down).
// Env: SEASON=<n> seeds the life's visited list with n realms before
// boot (n panes hang in the Workshop); TUNE/TARGET pick the crossing
// (default 168 -> workshop; the control is TUNE=149 TARGET=ashfall).
// Usage: node probe-168lag.mjs <tree-dir> [runs] [port]
import { spawn } from "node:child_process";
import { mkdtempSync } from "node:fs";
import { tmpdir } from "node:os";
import { join, resolve } from "node:path";
import { pathToFileURL } from "node:url";

const TREE = resolve(process.argv[2]);
const RUNS = Number(process.argv[3] || 3);
const PORT = Number(process.argv[4] || 9617);
const CHROME = process.env.NF_CHROME || "/opt/meta-chromium/chrome"; // the harness default; EE 4878 ran NF_CHROME=<playwright chromium-1248>
const URL = pathToFileURL(join(TREE, "index.html")).href;
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

const profile = mkdtempSync(join(tmpdir(), "nf168-"));
const chrome = spawn(CHROME, ["--headless=new", "--no-sandbox", "--disable-dev-shm-usage",
  "--enable-unsafe-swiftshader", "--use-angle=swiftshader", "--autoplay-policy=no-user-gesture-required",
  `--remote-debugging-port=${PORT}`, `--user-data-dir=${profile}`, "about:blank"], { stdio: "ignore" });

let ws, msgId = 0; const pending = new Map();
function send(method, params = {}) {
  return new Promise((res, rej) => {
    const id = ++msgId;
    const t = setTimeout(() => { pending.delete(id); rej(new Error("timeout " + method)); }, 60000);
    pending.set(id, { res: (v) => { clearTimeout(t); res(v); }, rej: (e) => { clearTimeout(t); rej(e); } });
    ws.send(JSON.stringify({ id, method, params }));
  });
}
async function ev(expression) {
  const r = await send("Runtime.evaluate", { expression, returnByValue: true, awaitPromise: true });
  if (r.exceptionDetails) throw new Error("page: " + (r.exceptionDetails.exception?.description || r.exceptionDetails.text));
  return r.result.value;
}
async function keyDown(k, code) { await send("Input.dispatchKeyEvent", { type: "keyDown", key: k, code, text: k.length === 1 ? k : "" }); }
async function keyUp(k, code) { await send("Input.dispatchKeyEvent", { type: "keyUp", key: k, code }); }
async function key(k, code) { await keyDown(k, code); await sleep(90); await keyUp(k, code); await sleep(130); }
async function waitFor(expr, ms) { const t0 = Date.now(); while (Date.now() - t0 < ms) { if (await ev(expr)) return true; await sleep(200); } return false; }

// Components: inclusive self+children time of the named functions
// inside the crossing window, attributed to the OUTERMOST matching
// frame on each sample's stack below doCross (doCross's direct
// children), and to animate()'s direct children for the rest of the frame.
const DRILL = (process.env.DRILL || 'transitStep,crossThroughRift,identityEnterRealm,renderFrame').split(',');
function splitProfile(prof, t0us, t1us) {
  const byId = new Map(prof.nodes.map((n) => [n.id, n]));
  const parent = new Map();
  for (const n of prof.nodes) for (const c of n.children || []) parent.set(c, n.id);
  const stackOf = (id) => { const s = []; while (id != null) { s.push(byId.get(id)); id = parent.get(id); } return s.reverse(); };
  const cross = new Map(), frame = new Map(); let t = prof.startTime, total = 0, inCross = 0;
  for (let i = 0; i < prof.samples.length; i++) {
    t += prof.timeDeltas[i];
    if (t < t0us || t > t1us) continue;
    const dt = (prof.timeDeltas[i + 1] ?? 0) / 1000;
    const st = stackOf(prof.samples[i]).map((n) => n.callFrame.functionName || "(anon)");
    if (st[st.length - 1] === "(idle)" || st[st.length - 1] === "(program)" && st.length <= 2) continue;
    total += dt;
    const ci = st.indexOf("doCross");
    if (ci >= 0) { inCross += dt; const k = st[ci + 1] || "doCross(self)"; cross.set(k, (cross.get(k) || 0) + dt); }
    const ai = st.indexOf("animate");
    const k2 = ai >= 0 ? (st[ai + 1] || "animate(self)") : st.slice(1, 3).join(">");
    frame.set(k2, (frame.get(k2) || 0) + dt);
  }
  const drill = {};
  for (const name of DRILL) drill[name] = new Map();
  t = prof.startTime;
  for (let i = 0; i < prof.samples.length; i++) {
    t += prof.timeDeltas[i];
    if (t < t0us || t > t1us) continue;
    const dt = (prof.timeDeltas[i + 1] ?? 0) / 1000;
    const st = stackOf(prof.samples[i]).map((n) => n.callFrame.functionName || "(anon)");
    for (const name of DRILL) { const k = st.indexOf(name); if (k >= 0) { const c = st[k + 1] || "(self)"; drill[name].set(c, (drill[name].get(c) || 0) + dt); } }
  }
  const top = (m) => [...m.entries()].sort((a, b) => b[1] - a[1]).slice(0, 14).map(([k, v]) => [k, +v.toFixed(1)]);
  return { busyMs: +total.toFixed(1), doCrossMs: +inCross.toFixed(1), doCrossSplit: top(cross), frameSplit: top(frame), drill: Object.fromEntries(Object.entries(drill).map(([k, m]) => [k, top(m).slice(0, 8)])) };
}

const TUNE = (process.env.TUNE || "168").split(""); const TARGET = process.env.TARGET || "workshop";
const SEASON = Number(process.env.SEASON || 1); // realms in the life's visited list = panes hung at arrival
const REALMS = ["nova", "ashfall", "ni-knight", "logos", "elven", "orchid", "halycon", "delta", "willow", "plain", "trust"];
async function oneRun(run) {
  // a clean, known store per run: the identity's visited list is seeded before any game script runs
  const ident = JSON.stringify({ visitedLife: REALMS.slice(0, SEASON) });
  const { identifier } = await send("Page.addScriptToEvaluateOnNewDocument", { source:
    `if (localStorage.getItem("__nf168run") !== "${process.pid}-${run}") { localStorage.clear();
       localStorage.setItem("nova-phox-identity", ${JSON.stringify(ident)}); localStorage.setItem("__nf168run", "${process.pid}-${run}"); }` });
  await send("Page.navigate", { url: URL });
  if (!await waitFor("!!window.NOVA_FOX3", 30000)) throw new Error("no boot");
  await sleep(1500);
  await ev("window.__splashDismiss && window.__splashDismiss()");
  await sleep(1500);
  await ev("NOVA_FOX3.teleportTo(8, 24)"); await sleep(400);
  await ev("NOVA_FOX3.state.yaw = 0; NOVA_FOX3.state.pitch = 0;");
  for (const d of TUNE) await key(d, "Digit" + d);
  if (!await waitFor("!!NOVA_FOX3.state.rift", 5000)) throw new Error("no rift");
  await sleep(1500); // settle: the rift's own open work is not the arrival
  // frame recorder: one timestamp per animation frame; marks the first
  // frame that SEES the Workshop (the crossing ran in the frame before).
  await ev(`(() => { const R = window.__arr = { f: [], crossIdx: -1, crossWall: 0 };
    const loop = () => { const now = performance.now(); R.f.push(now);
      if (R.crossIdx < 0 && NOVA_FOX3.state.realm === "${TARGET}") { R.crossIdx = R.f.length - 1; }
      if (R.f.length < 20000) requestAnimationFrame(loop); };
    requestAnimationFrame(loop); return true; })()`);
  await send("Profiler.setSamplingInterval", { interval: 100 });
  await send("Profiler.start");
  const tProfStart = await ev("performance.now()");
  await ev(`(() => { const r = NOVA_FOX3.state.rift, p = NOVA_FOX3.state.pos; if (r) NOVA_FOX3.state.yaw = Math.atan2(-(r.x - p.x), -(r.z - p.z)); return 1; })()`);
  await keyDown("ArrowUp", "ArrowUp");
  let ok = false; const tw = Date.now();
  while (!ok && Date.now() - tw < 60000) {
    ok = await ev(`NOVA_FOX3.state.realm === '${TARGET}'`); if (ok) break;
    // bore walk completion: once the transit stands, set the fox at
    // along = TUNNEL_LEN - 2 on the bore's own axis (lat 0) — the next
    // frame's transitStep crosses through the shipped crossThroughRift.
    await ev(`(() => { const st = NOVA_FOX3.state, T = st.transit; if (!T || !T.tunnel || T.crossed) return 0;
      const e = T.tunnel.ends.a.realmId === st.realm ? T.tunnel.ends.a : T.tunnel.ends.b;
      st.pos.x = e.mx + 0.5 + e.dx * 13; st.pos.z = e.mz + 0.5 + e.dz * 13; return 1; })()`);
    await ev(`(() => { const st = NOVA_FOX3.state; if (st.transit) return 0; const r = st.rift, p = st.pos; if (r) st.yaw = Math.atan2(-(r.x - p.x), -(r.z - p.z)); return 1; })()`);
    if (!await ev("!!NOVA_FOX3.state.rift") && !await ev("!!NOVA_FOX3.state.transit")) { await keyUp("ArrowUp", "ArrowUp"); await ev("NOVA_FOX3.teleportTo(8, 24)"); await sleep(300); await ev("NOVA_FOX3.state.yaw = 0"); for (const d of TUNE) await key(d, "Digit" + d); await sleep(800); await keyDown("ArrowUp", "ArrowUp"); }
    await sleep(150);
  }
  await keyUp("ArrowUp", "ArrowUp");
  const tSettle0 = Date.now();
  const settled = TARGET !== "workshop" ? true : await waitFor("(() => { const v = NOVA_FOX3.viewportState(); return (v.pendingBuilds || 0) === 0 && v.panes.length === v.list.length; })()", 60000);
  const settleWallMs = Date.now() - tSettle0;
  await sleep(1500);
  const { profile: prof } = await send("Profiler.stop");
  if (!ok) throw new Error("never crossed");
  const R = await ev("window.__arr");
  const f = R.f, ci = R.crossIdx;
  const gaps = f.slice(1).map((v, i) => v - f[i]);
  const pre = gaps.slice(Math.max(0, ci - 40), ci - 1).sort((a, b) => a - b);
  const median = (a) => a.length ? a[Math.floor(a.length / 2)] : NaN;
  const crossGap = gaps[ci - 1]; // frame that ran doCross -> first frame seeing the Workshop
  const after = gaps.slice(ci, ci + 30);
  const settleIdx = after.findIndex((g, i) => after.slice(i, i + 5).every((x) => x <= 2 * median(pre)));
  // profiler window: the crossing frame (start of gap ci-1 to its end)
  // and, separately, the 2 s after it (where deferred work lands).
  const toUs = (pt) => prof.startTime + (pt - tProfStart) * 1000; // approx: both clocks monotonic, offset measured at start
  const crossSplit = splitProfile(prof, toUs(f[ci - 1]) , toUs(f[ci]));
  const tailSplit = splitProfile(prof, toUs(f[ci]), toUs(f[ci] + 2000));
  // the worst frame after the crossing frame, until the room settled: its own split
  const postGaps = gaps.slice(ci); let wi = 0; postGaps.forEach((g, i) => { if (g > postGaps[wi]) wi = i; });
  const worstSplit = splitProfile(prof, toUs(f[ci + wi]), toUs(f[ci + wi + 1]));
  const tail = gaps.slice(ci); const sorted = [...tail].sort((a, b) => a - b);
  const p95 = sorted[Math.floor(sorted.length * 0.95)];
  const realmOk = await ev("NOVA_FOX3.state.realm");
  const vs = await ev("(() => { const v = NOVA_FOX3.viewportState(); return { list: v.list.length, panes: v.panes.length, live: v.panes.filter((p) => p.live && p.renders >= 1).length, pending: v.pendingBuilds }; })()");
  await send("Page.removeScriptToEvaluateOnNewDocument", { identifier });
  return { run, preMedianMs: +median(pre).toFixed(1), preMaxMs: +Math.max(...pre).toFixed(1),
    crossFrameMs: +crossGap.toFixed(1), next10Ms: after.slice(0, 10).map((g) => +g.toFixed(1)),
    maxAfterMs: +Math.max(...after).toFixed(1), worstPostMs: +postGaps[wi].toFixed(1), worstPostIdx: wi, postP95Ms: +p95.toFixed(1), postFrames: tail.length, settled, settleWallMs, framesToSettle: settleIdx, realm: realmOk, viewports: vs, crossSplit, tailSplit, worstSplit };
}

try {
  let wsu;
  for (let i = 0; i < 50 && !wsu; i++) { try { const l = await (await fetch(`http://127.0.0.1:${PORT}/json/list`)).json(); wsu = l.find((t) => t.type === "page")?.webSocketDebuggerUrl; } catch { } await sleep(200); }
  ws = new WebSocket(wsu);
  await new Promise((r, j) => { ws.onopen = r; ws.onerror = j; });
  ws.onmessage = (e) => { const m = JSON.parse(e.data); if (m.id && pending.has(m.id)) { const p = pending.get(m.id); pending.delete(m.id); m.error ? p.rej(new Error(m.error.message)) : p.res(m.result); } };
  await send("Runtime.enable"); await send("Page.enable"); await send("Profiler.enable");
  await send("Emulation.setDeviceMetricsOverride", { width: 1280, height: 800, deviceScaleFactor: 1, mobile: false });
  const out = [];
  for (let r = 1; r <= RUNS; r++) { let o; const t0 = Date.now(); try { o = await oneRun(r); } catch (e) { o = { run: r, error: e.message }; } o.wallS = Math.round((Date.now() - t0) / 1000); out.push(o); console.error("RUN " + JSON.stringify(o)); }
  console.log(JSON.stringify({ tree: TREE, runs: out }, null, 1));
} finally { chrome.kill("SIGKILL"); }
