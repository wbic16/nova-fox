// EE 1051 diagnostic probe 2 (not the suite): prove the console-open
// key swallow. (a) Cross to Ashfall via the in-game rift-straight
// probe (works: probe adds KeyW in-page). (b) With the console OPEN,
// try harness-style CDP W pulses toward the standing ring for ~12 s:
// expect no movement / no cross-back. (c) CLOSE the console, repeat
// the same CDP pulses: expect cross-back to Nova. (d) From Nova,
// take a climbable steep stance (mono, every sampled step <= 1) and
// run rift-slope: expect PASS crossed. (e) Print the step profile
// of the harness's current steep pick for contrast.
import { spawn } from "node:child_process";
import { mkdtempSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";

const CHROME = process.env.NF_CHROME;
const PORT = 9426;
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
async function keyDown(k, code) { await send("Input.dispatchKeyEvent", { type: "keyDown", key: k, code: code || "", text: k.length === 1 ? k : "" }); }
async function keyUp(k, code) { await send("Input.dispatchKeyEvent", { type: "keyUp", key: k, code: code || "" }); }
const pos = async () => evalJs("({ realm: NOVA_FOX3.state.realm, x: +NOVA_FOX3.state.pos.x.toFixed(1), z: +NOVA_FOX3.state.pos.z.toFixed(1), rift: !!NOVA_FOX3.state.rift })");
async function pulseWalk(capMs) {
  const t0 = Date.now();
  while (Date.now() - t0 < capMs) {
    await evalJs(`(() => { const r = NOVA_FOX3.state.rift, p = NOVA_FOX3.state.pos; if (r) NOVA_FOX3.state.yaw = Math.atan2(-(r.x - p.x), -(r.z - p.z)); return !!r; })()`);
    await keyDown("w", "KeyW"); await sleep(500); await keyUp("w", "KeyW");
    await sleep(120);
  }
}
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
  // (a) open console (handle), run rift-straight from Arrival flat ground
  await evalJs("NOVA_FOX3.nfConsole.open()");
  const before = (await evalJs("NOVA_FOX3.nfConsole.text()")).length;
  await evalJs(`window.__p1 = NOVA_FOX3.nfConsole.run("rift-straight"); true`);
  for (let i = 0; i < 60; i++) { await sleep(500); if (!(await evalJs("NOVA_FOX3.nfConsole.busy()"))) break; }
  console.log("A straight out:", (await evalJs("NOVA_FOX3.nfConsole.text()")).slice(before).trim().split("\n").slice(-1)[0]);
  console.log("A pos:", JSON.stringify(await pos()));
  // (b) console still OPEN: CDP pulse walk toward standing ring
  const b0 = await pos();
  await pulseWalk(12000);
  const b1 = await pos();
  console.log("B console-open CDP walk: from", JSON.stringify(b0), "to", JSON.stringify(b1),
    "moved=", Math.hypot(b1.x - b0.x, b1.z - b0.z).toFixed(2));
  // (c) CLOSE console, same CDP pulse walk
  await evalJs("NOVA_FOX3.nfConsole.close()");
  await sleep(300);
  const c0 = await pos();
  await pulseWalk(20000);
  const c1 = await pos();
  console.log("C console-closed CDP walk: from", JSON.stringify(c0), "to", JSON.stringify(c1), "realm:", c1.realm);
  // (d) climbable steep stance in nova + rift-slope
  if (c1.realm === "nova") {
    const steep = await evalJs(`(() => {
      const S = NOVA_FOX3, st = S.state;
      const g = (x, z) => S.surfaceY(x, z) - 1;
      const cx = Math.floor(st.pos.x), cz = Math.floor(st.pos.z);
      let wall = null;
      for (let x = cx - 48; x <= cx + 48; x++) {
        for (let z = cz - 48; z <= cz + 48; z++) {
          const g0 = g(x, z);
          for (let i = 0; i < 36; i++) {
            const yaw = i / 36 * Math.PI * 2;
            let prev = g0, mono = true, climb = true; const prof = [g0];
            for (const s of [0.85, 1.7, 2.55, 3.4]) {
              const gs = g(Math.floor(x + 0.5 - Math.sin(yaw) * s), Math.floor(z + 0.5 - Math.cos(yaw) * s));
              if (gs < prev - 0.01) mono = false;
              if (gs - prev > 1.01) climb = false;
              prof.push(gs); prev = gs;
            }
            if (mono && prev - g0 >= 2.6) {
              if (climb) return { x, z, yaw, rise: prev - g0, prof, climb: true };
              if (!wall) wall = { x, z, yaw, rise: prev - g0, prof, climb: false };
            }
          }
        }
      }
      return { wallOnly: wall };
    })()`);
    console.log("D steep search:", JSON.stringify(steep));
    if (steep && steep.climb) {
      await evalJs(`NOVA_FOX3.teleportTo(${steep.x}, ${steep.z})`);
      await evalJs(`NOVA_FOX3.state.yaw = ${steep.yaw}`);
      await sleep(600);
      await evalJs("NOVA_FOX3.nfConsole.open()");
      const b2 = (await evalJs("NOVA_FOX3.nfConsole.text()")).length;
      await evalJs(`window.__p2 = NOVA_FOX3.nfConsole.run("rift-slope"); true`);
      for (let i = 0; i < 60; i++) { await sleep(500); if (!(await evalJs("NOVA_FOX3.nfConsole.busy()"))) break; }
      console.log("D slope out:", (await evalJs("NOVA_FOX3.nfConsole.text()")).slice(b2).trim().split("\n").slice(-2).join(" | "));
      console.log("D pos:", JSON.stringify(await pos()));
    }
  }
  console.log("PROBE2 DONE");
} catch (e) {
  console.log("PROBE2 ERROR:", e.message);
} finally {
  try { ws && ws.close(); } catch (e) {}
  chrome.kill("SIGKILL");
}
