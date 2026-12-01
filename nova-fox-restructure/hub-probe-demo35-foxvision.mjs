// EE 1041 diagnostic probe (not the suite): why does the
// fox-vision cross-back walk fail in demo35 build #13?
// Replicates the entry state: fox in Ashfall, gravity flipped
// at scroll (0,0) by the touch section, then the EE 1041
// arrival-pad stance + tune + pulse walk.
import { spawn } from "node:child_process";
import { mkdtempSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";

const CHROME = process.env.NF_CHROME;
const PORT = 9421;
const URL = "file:///home/wbic16/nf-repo/builds/demo35/index.html";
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
const snap = async (label) => {
  const s = await evalJs(`(() => { const p = NOVA_FOX3.state.pos; return { realm: NOVA_FOX3.state.realm, x: +p.x.toFixed(1), y: +p.y.toFixed(2), z: +p.z.toFixed(1), gravDir: NOVA_FOX3.state.gravDir, onGround: NOVA_FOX3.state.onGround, surf88: NOVA_FOX3.surfaceY(8, 8), surf85: NOVA_FOX3.surfaceY(8, 5) }; })()`);
  console.log(label, JSON.stringify(s));
  return s;
};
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
  await sleep(500);
  await snap("boot nova:");
  // Put the fox in Ashfall at the arrival pad, as a crossing deposits him.
  await evalJs("NOVA_FOX3.state.realm = 'ashfall'");
  await evalJs("NOVA_FOX3.teleportTo(8, 8)");
  await sleep(1500);
  await snap("ashfall pad, gravity down:");
  // The touch section's flip at this scroll.
  await evalJs("NOVA_FOX3.flipGravityHere()");
  await sleep(300);
  await snap("just flipped:");
  for (let i = 0; i < 6; i++) { await sleep(1500); await snap(`flip settle ${i}:`); }
  // The EE 1041 stance, exactly as the harness takes it.
  await evalJs("NOVA_FOX3.teleportTo(120, 120)");
  await sleep(400);
  const fvToday = new Date().toISOString().slice(0, 10);
  await evalJs(`NOVA_FOX3.gravityReadback("grav|ashfall|1|another-fox|${fvToday}|${Date.now() + 60000}")`);
  for (let i = 0; i < 40; i++) { if (await evalJs("NOVA_FOX3.state.gravDir") === 1) break; await sleep(500); }
  await snap("after readback restore:");
  await evalJs("NOVA_FOX3.teleportTo(120, 120)");
  await sleep(400);
  await snap("after fold teleport (120,120):");
  await evalJs("NOVA_FOX3.teleportTo(8, 8)");
  await evalJs("NOVA_FOX3.state.yaw = 0; NOVA_FOX3.state.pitch = 0;");
  for (let i = 0; i < 6; i++) { await sleep(1500); await snap(`stance settle ${i}:`); }
  await evalJs("NOVA_FOX3.playNote(1)"); await sleep(300);
  await evalJs("NOVA_FOX3.playNote(4)"); await sleep(300);
  await evalJs("NOVA_FOX3.playNote(9)"); await sleep(800);
  console.log("portal:", JSON.stringify(await evalJs("NOVA_FOX3.portalState()")));
  console.log("rift:", JSON.stringify(await evalJs("(() => { const r = NOVA_FOX3.state.rift; return r ? { x: r.x, z: r.z, feetY: r.feetY, armed: r.armed } : null; })()")));
  // Pulse walk toward the ring, harness-style, sampling.
  for (let i = 0; i < 24; i++) {
    const faced = await evalJs(`(() => { const r = NOVA_FOX3.state.rift, p = NOVA_FOX3.state.pos; if (r) NOVA_FOX3.state.yaw = Math.atan2(-(r.x - p.x), -(r.z - p.z)); return !!r; })()`);
    if (!faced) { console.log("no rift at pulse", i); break; }
    await keyDown("w", "KeyW"); await sleep(500); await keyUp("w", "KeyW");
    const s = await snap(`pulse ${i}:`);
    if (s.realm === "nova") { console.log("CROSSED HOME"); break; }
  }
  console.log("portal end:", JSON.stringify(await evalJs("NOVA_FOX3.portalState()")));
} catch (e) {
  console.log("PROBE ERROR:", e.message);
} finally {
  try { ws && ws.close(); } catch (e) {}
  chrome.kill("SIGKILL");
}
