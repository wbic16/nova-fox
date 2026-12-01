// EE 1051 diagnostic probe (not the suite): why does the console
// rift-straight probe miss dead-center on hub SwiftShader?
// Replicates the harness console stance (measureTerrain flat),
// runs rift-straight via the game's own console, and samples the
// fox's trajectory from inside the page at 25 ms: pos, vel, yaw,
// ground under the fox, distance/dy to the ring, armed state.
// Also prints heightAt profiles along the walk line for the
// straight stance and for the two known slope stances.
import { spawn } from "node:child_process";
import { mkdtempSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";

const CHROME = process.env.NF_CHROME;
const PORT = 9425;
const URL = "file:///home/wbic16/nf-repo/builds/demo36/index.html";
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const profile = mkdtempSync(join(tmpdir(), "nfprobe-"));
const chrome = spawn(CHROME, [
  "--headless=new", "--no-sandbox", "--disable-dev-shm-usage",
  "--enable-unsafe-swiftshader", "--use-angle=swiftshader",
  "--autoplay-policy=no-user-gesture-required",
  `--remote-debugging-port=${PORT}`, `--user-data-dir=${profile}`, "about:blank",
], { stdio: ["ignore", "ignore", "pipe"] });
let msgId = 0; const pending = new Map(); let ws;
function send(method, params = {}) {
  return new Promise((resolve, reject) => {
    const id = ++msgId;
    const timer = setTimeout(() => { pending.delete(id); reject(new Error("timeout " + method)); }, 30000);
    pending.set(id, { resolve: (v) => { clearTimeout(timer); resolve(v); }, reject: (e) => { clearTimeout(timer); reject(e); } });
    ws.send(JSON.stringify({ id, method, params }));
  });
}
async function evalJs(expression) {
  const r = await send("Runtime.evaluate", { expression, returnByValue: true, awaitPromise: true });
  if (!r || !r.result) throw new Error("no result: " + expression.slice(0, 60));
  if (r.exceptionDetails) throw new Error("page exception: " + (r.exceptionDetails.exception?.description || r.exceptionDetails.text));
  return r.result.value;
}
const MEASURE = `(() => {
  const S = NOVA_FOX3, st = S.state;
  const g = (x, z) => S.surfaceY(x, z) - 1;
  const cx = Math.floor(st.pos.x), cz = Math.floor(st.pos.z);
  let flat = null, steep = null;
  for (let x = cx - 48; x <= cx + 48 && !(flat && steep); x++) {
    for (let z = cz - 48; z <= cz + 48 && !(flat && steep); z++) {
      const g0 = g(x, z);
      let maxRise = -Infinity;
      for (let i = 0; i < 36; i++) {
        const yaw = i / 36 * Math.PI * 2;
        const gr = g(Math.floor(x + 0.5 - Math.sin(yaw) * 3.4), Math.floor(z + 0.5 - Math.cos(yaw) * 3.4));
        if (gr - g0 > maxRise) maxRise = gr - g0;
        if (!steep || !steep.mono) {
          let prev = g0, mono = true;
          for (const s of [0.85, 1.7, 2.55, 3.4]) {
            const gs = g(Math.floor(x + 0.5 - Math.sin(yaw) * s), Math.floor(z + 0.5 - Math.cos(yaw) * s));
            if (gs < prev - 0.01) { mono = false; break; }
            prev = gs;
          }
          if (mono && prev - g0 >= 2.6) steep = { x, z, rise: prev - g0, yaw, mono: true };
        }
        if (!flat && maxRise <= 1) {
          let level = true;
          for (const s of [0.85, 1.7, 2.55, 3.4]) {
            const gs = g(Math.floor(x + 0.5 - Math.sin(yaw) * s), Math.floor(z + 0.5 - Math.cos(yaw) * s));
            if (Math.abs(gs - g0) > 0.5) { level = false; break; }
          }
          if (level) flat = { x, z, yaw };
        }
      }
      if (!steep && maxRise >= 2.6) steep = { x, z, rise: maxRise, mono: false };
    }
  }
  return { flat, steep };
})()`;
try {
  for (let i = 0; i < 50; i++) {
    try { const r = await fetch(`http://127.0.0.1:${PORT}/json/list`); const l = await r.json(); if (l.find(t => t.type === "page")) { ws = new WebSocket(l.find(t => t.type === "page").webSocketDebuggerUrl); break; } } catch (e) {}
    await sleep(200);
  }
  await new Promise((res, rej) => { ws.onopen = res; ws.onerror = rej; });
  ws.onmessage = (ev) => { const m = JSON.parse(ev.data); if (m.id && pending.has(m.id)) { const p = pending.get(m.id); pending.delete(m.id); m.error ? p.reject(new Error(m.error.message)) : p.resolve(m.result); } };
  await send("Runtime.enable"); await send("Page.enable");
  await send("Emulation.setDeviceMetricsOverride", { width: 1280, height: 800, deviceScaleFactor: 1, mobile: false });
  await send("Page.navigate", { url: URL });
  for (let i = 0; i < 60; i++) { await sleep(250); try { if (await evalJs("!!window.NOVA_FOX3")) break; } catch (e) {} }
  await evalJs("document.getElementById('splash-btn').click()");
  await sleep(800);
  console.log("boot:", JSON.stringify(await evalJs("({realm: NOVA_FOX3.state.realm, x: NOVA_FOX3.state.pos.x, z: NOVA_FOX3.state.pos.z})")));

  // --- slope stance profiles (nova): the two stance families ---
  for (const st of [{ x: -115, z: -103, yaw: Math.PI / 2, tag: "#13/#14 slope stance" },
                    { x: -111, z: -115, yaw: 0.8726646259971648, tag: "#15/#16 slope stance" }]) {
    await evalJs(`NOVA_FOX3.teleportTo(${st.x}, ${st.z})`);
    await sleep(300);
    const prof = await evalJs(`(() => {
      const S = NOVA_FOX3, st = S.state;
      const out = [];
      for (let s = 0; s <= 3.61; s += 0.425) {
        const px = st.pos.x - Math.sin(${st.yaw}) * s, pz = st.pos.z - Math.cos(${st.yaw}) * s;
        out.push({ s: +s.toFixed(2), bx: Math.floor(px), bz: Math.floor(pz), g: S.surfaceY(Math.floor(px), Math.floor(pz)) - 1 });
      }
      return out;
    })()`);
    console.log("PROFILE", st.tag, JSON.stringify(prof));
  }

  // --- straight legs from a few starting areas ---
  for (const start of [[8, 8], [-40, -40], [60, -80]]) {
    await evalJs(`NOVA_FOX3.teleportTo(120, 120)`); // fold any rift
    await sleep(300);
    if ((await evalJs("NOVA_FOX3.state.realm")) !== "nova") {
      await evalJs(`NOVA_FOX3.teleportTo(${start[0]}, ${start[1]})`);
      console.log("note: realm not nova at", start, await evalJs("NOVA_FOX3.state.realm"));
    }
    await evalJs(`NOVA_FOX3.teleportTo(${start[0]}, ${start[1]})`);
    await sleep(600);
    const terrain = await evalJs(MEASURE);
    console.log("TERRAIN from", JSON.stringify(start), JSON.stringify(terrain));
    if (!terrain.flat) continue;
    const f = terrain.flat;
    // height profile along the flat walk line
    await evalJs(`NOVA_FOX3.teleportTo(${f.x}, ${f.z})`);
    await evalJs(`NOVA_FOX3.state.yaw = ${f.yaw}`);
    await sleep(500);
    const prof = await evalJs(`(() => {
      const S = NOVA_FOX3, st = S.state;
      const out = [];
      for (let s = 0; s <= 6.01; s += 0.5) {
        const px = st.pos.x - Math.sin(st.yaw) * s, pz = st.pos.z - Math.cos(st.yaw) * s;
        out.push({ s, bx: Math.floor(px), bz: Math.floor(pz), g: S.surfaceY(Math.floor(px), Math.floor(pz)) - 1 });
      }
      return { pos: { x: st.pos.x, z: st.pos.z }, prof: out };
    })()`);
    console.log("FLAT PROFILE", JSON.stringify(prof));
    // install trajectory sampler, then run the probe un-awaited
    await evalJs(`(() => {
      window.__traj = [];
      const S = NOVA_FOX3;
      window.__trajTimer = setInterval(() => {
        const st = S.state, r = st.rift;
        const rec = { t: performance.now(), x: +st.pos.x.toFixed(2), y: +st.pos.y.toFixed(2), z: +st.pos.z.toFixed(2),
          vx: +st.vel.x.toFixed(2), vz: +st.vel.z.toFixed(2), yaw: +st.yaw.toFixed(3), onGround: st.onGround,
          ground: S.surfaceY(Math.floor(st.pos.x), Math.floor(st.pos.z)) - 1, realm: st.realm };
        if (r) { rec.ring = { x: r.x, z: r.z, feetY: r.feetY }; rec.d = +Math.hypot(st.pos.x - r.x, st.pos.z - r.z).toFixed(3); rec.dy = +((st.pos.y - 1.01) - r.feetY).toFixed(2); rec.armed = r.armed; }
        window.__traj.push(rec);
      }, 25);
      return true;
    })()`);
    const before = (await evalJs("NOVA_FOX3.nfConsole.text()")).length;
    await send("Runtime.evaluate", { expression: `window.__pp = NOVA_FOX3.nfConsole.run("rift-straight"); true`, returnByValue: true, awaitPromise: false });
    for (let i = 0; i < 80; i++) { await sleep(500); if (!(await evalJs("NOVA_FOX3.nfConsole.busy()"))) break; }
    await sleep(300);
    await evalJs("clearInterval(window.__trajTimer)");
    const out = (await evalJs("NOVA_FOX3.nfConsole.text()")).slice(before);
    console.log("STRAIGHT OUT:", out.trim().split("\n").slice(-3).join(" | "));
    const traj = await evalJs("window.__traj");
    console.log("TRAJ n=", traj.length);
    // print every 4th sample plus the min-d sample
    let minI = 0; traj.forEach((r, i) => { if (r.d !== undefined && (traj[minI].d === undefined || r.d < traj[minI].d)) minI = i; });
    traj.forEach((r, i) => { if (i % 4 === 0 || i === minI) console.log("  traj", i, JSON.stringify(r)); });
    console.log("  MIN-D sample idx", minI, JSON.stringify(traj[minI]));
    await evalJs(`NOVA_FOX3.teleportTo(120, 120)`);
    await sleep(300);
    const realmNow = await evalJs("NOVA_FOX3.state.realm");
    if (realmNow !== "nova") { console.log("ending realm:", realmNow); break; }
  }
  console.log("PROBE DONE");
} catch (e) {
  console.log("PROBE ERROR:", e.message);
} finally {
  try { ws && ws.close(); } catch (e) {}
  chrome.kill("SIGKILL");
}
