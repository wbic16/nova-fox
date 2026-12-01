// diag-ward: reproduce the probe's ward-dash leg standalone and
// watch the dash actually fire: poll dash state + positions at
// 60 ms through the pass. Question: does KeyJ engage the dash
// while W is held, and does the swept strike land?
import { spawn } from "node:child_process";
import http from "node:http";

const CHROME = process.env.NF_CHROME;
const PORT = 9431;
const URL = "file:///home/wbic16/nf-env/areas/demo35/engine/integration/index.html";
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
function getJson(p) {
  return new Promise((res, rej) => http.get({ host: "127.0.0.1", port: PORT, path: p },
    (r) => { let d = ""; r.on("data", (c) => d += c); r.on("end", () => res(JSON.parse(d))); }).on("error", rej));
}
const proc = spawn(CHROME, ["--headless=new", "--no-sandbox", "--disable-dev-shm-usage",
  "--enable-unsafe-swiftshader", "--use-angle=swiftshader",
  "--autoplay-policy=no-user-gesture-required",
  "--disable-background-timer-throttling", "--disable-backgrounding-occluded-windows",
  "--disable-renderer-backgrounding", "--disable-features=CalculateNativeWinOcclusion",
  `--remote-debugging-port=${PORT}`, "--window-size=960,600", "about:blank"],
  { stdio: "ignore" });
let ws, msgId = 0; const pending = new Map();
function send(method, params = {}) {
  const id = ++msgId;
  return new Promise((res) => { pending.set(id, res); ws.send(JSON.stringify({ id, method, params })); });
}
async function ev(expr) {
  const r = await send("Runtime.evaluate", { expression: expr, returnByValue: true, awaitPromise: true });
  if (r.result?.exceptionDetails) throw new Error(JSON.stringify(r.result.exceptionDetails).slice(0, 300));
  return r.result?.result?.value;
}
async function key(type, key, code) {
  const vk = { KeyW: 87, KeyJ: 74, KeyF: 70, KeyZ: 90 }[code] || 0;
  await send("Input.dispatchKeyEvent", { type, key, code, windowsVirtualKeyCode: vk, nativeVirtualKeyCode: vk });
}
try {
  let targets = null;
  for (let i = 0; i < 40 && !targets; i++) { try { targets = await getJson("/json/list"); } catch { await sleep(400); } }
  const page = targets.find((t) => t.type === "page");
  ws = new WebSocket(page.webSocketDebuggerUrl);
  await new Promise((r) => ws.addEventListener("open", r, { once: true }));
  ws.addEventListener("message", (e) => { const m = JSON.parse(e.data); if (m.id && pending.has(m.id)) { pending.get(m.id)(m); pending.delete(m.id); } });
  await send("Page.enable"); await send("Runtime.enable");
  await send("Page.navigate", { url: URL });
  for (let i = 0; i < 60; i++) { if (await ev("!!window.NOVA_FOX3").catch(() => false)) break; await sleep(500); }
  await ev("localStorage.setItem('nova-phox-bindings', JSON.stringify({ jump: 'Space', strike: 'KeyF' }))");
  await send("Page.reload", {});
  for (let i = 0; i < 60; i++) { if (await ev("!!window.NOVA_FOX3").catch(() => false)) break; await sleep(500); }
  await sleep(1500);
  // spawn area: pick up the sword the way the probe does
  await ev("NOVA_FOX3.state.pos.set(43, 15.2, 33)"); await sleep(700);
  await ev(`(() => { const F = window.NOVA_FOX3;
    const gx = Math.floor(F.state.pos.x / 2) + 4, gz = Math.floor(F.state.pos.z / 2);
    window.__wm = F.sub.spawnMonster(F.state.realm, gx, gz, "wisp");
    F.giveCharm('ward');
    return { gx, gz }; })()`).then((c) => console.log("wisp cell:", JSON.stringify(c)));
  await sleep(600);
  const cell = { gx: await ev("__wm.gx"), gy: await ev("__wm.gy") };
  console.log("wisp at cell", JSON.stringify(cell), "hp", await ev("__wm.hp"),
    "ward", await ev("NOVA_FOX3.combatState().wardCharge"));
  await ev(`NOVA_FOX3.state.pos.x = ${cell.gx} * 2 + 1.5 - 6.5; NOVA_FOX3.state.pos.z = ${cell.gy} * 2 + 1.5`);
  await sleep(500);
  await ev(`NOVA_FOX3.state.yaw = Math.atan2(-(${cell.gx} * 2 + 1.5 - NOVA_FOX3.state.pos.x), -(${cell.gy} * 2 + 1.5 - NOVA_FOX3.state.pos.z))`);
  await key("keyDown", "w", "KeyW");
  let liveC = null;
  for (let i = 0; i < 40; i++) {
    liveC = { x: await ev("__wm.gx * 2 + 1.5"), z: await ev("__wm.gy * 2 + 1.5") };
    const p = await ev("NOVA_FOX3.foxPos()");
    if (Math.hypot(liveC.x - p.x, liveC.z - p.z) <= 4.2) break;
    await sleep(150);
  }
  await ev(`NOVA_FOX3.state.yaw = Math.atan2(-(${liveC.x} - NOVA_FOX3.state.pos.x), -(${liveC.z} - NOVA_FOX3.state.pos.z))`);
  const startPos = await ev("NOVA_FOX3.foxPos()");
  console.log("dashing from", JSON.stringify(startPos), "toward", JSON.stringify(liveC));
  await key("keyDown", "j", "KeyJ"); await sleep(60); await key("keyUp", "j", "KeyJ");
  for (let i = 0; i < 16; i++) {
    const s = await ev(`(() => { const F = window.NOVA_FOX3; const c = F.combatState();
      return { x: +F.state.pos.x.toFixed(2), dashLeft: Math.round(c.dashCdLeft), hp: __wm.hp,
        ward: c.wardCharge, until: Math.round(F.state.dashUntil - performance.now()) }; })()`);
    console.log(`  t+${i * 60}ms`, JSON.stringify(s));
    if (s.hp < 2) break;
    await sleep(60);
  }
  await key("keyUp", "w", "KeyW");
  console.log("final: wisp hp", await ev("__wm.hp"), "ward", await ev("NOVA_FOX3.combatState().wardCharge"));
} finally { try { proc.kill(); } catch {} }
