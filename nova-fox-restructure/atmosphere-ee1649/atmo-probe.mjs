// Atmosphere probe: boot a tree's index.html over CDP, dismiss the
// splash via the real Begin path, sample probes + frame deltas, shoot.
import { spawn } from "node:child_process";
import { mkdtempSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { pathToFileURL } from "node:url";
const TREE = process.argv[2], TAG = process.argv[3], PORT = Number(process.argv[4] || 9471);
const profile = mkdtempSync(join(tmpdir(), "atmo-"));
const chrome = spawn("/home/wbic16/.cache/ms-playwright/chromium-1255/chrome-linux64/chrome", ["--headless=new", "--disable-gpu-sandbox", "--use-angle=swiftshader",
  "--no-sandbox", `--remote-debugging-port=${PORT}`, `--user-data-dir=${profile}`, "about:blank"], { stdio: "ignore" });
const sleep = (ms) => new Promise(r => setTimeout(r, ms));
async function cdp(method, params = {}, sid) {
  const r = await fetch(`http://127.0.0.1:${PORT}/json/new?about:blank`, { method: "PUT" }).catch(() => null);
  return r;
}
let ws, seq = 0; const pending = new Map();
function send(method, params = {}) {
  const id = ++seq; ws.send(JSON.stringify({ id, method, params }));
  return new Promise(res => pending.set(id, res));
}
async function main() {
  for (let i = 0; i < 40; i++) { try { const r = await fetch(`http://127.0.0.1:${PORT}/json/version`); if (r.ok) break; } catch {} await sleep(500); }
  const targets = await (await fetch(`http://127.0.0.1:${PORT}/json/list`)).json();
  const page = targets.find(t => t.type === "page");
  ws = new WebSocket(page.webSocketDebuggerUrl);
  ws.onmessage = (m) => { const d = JSON.parse(m.data); if (d.id && pending.has(d.id)) { pending.get(d.id)(d.result); pending.delete(d.id); } };
  await new Promise(r => ws.onopen = r);
  await send("Page.enable"); await send("Runtime.enable");
  const ev = async (expr) => { const r = await send("Runtime.evaluate", { expression: expr, returnByValue: true, awaitPromise: true }); return r?.result?.value; };
  await send("Page.navigate", { url: pathToFileURL(join(TREE, "index.html")).href });
  for (let i = 0; i < 60; i++) { if (await ev("!!window.NOVA_FOX3")) break; await sleep(1000); }
  await ev("window.__splashDismiss && window.__splashDismiss()");
  await sleep(800);
  // click Begin via real input path
  const box = await ev(`(() => { const b = [...document.querySelectorAll('button, [id*=begin], [class*=begin]')].find(e => /begin/i.test(e.textContent || '')); if (!b) return null; const r = b.getBoundingClientRect(); return { x: r.x + r.width / 2, y: r.y + r.height / 2 }; })()`);
  if (box) { await send("Input.dispatchMouseEvent", { type: "mousePressed", x: box.x, y: box.y, button: "left", clickCount: 1 }); await send("Input.dispatchMouseEvent", { type: "mouseReleased", x: box.x, y: box.y, button: "left", clickCount: 1 }); }
  await sleep(2500);
  await ev(`(() => { const b = [...document.querySelectorAll('button')].find(e => /explore on my own/i.test(e.textContent || '')); if (b) b.click(); return !!b; })()`);
  await sleep(5000);
  const state = await ev("window.NOVA_FOX3 ? { realm: NOVA_FOX3.state.realm, pos: NOVA_FOX3.state.pos } : null");
  const atmo = await ev("window.NOVA_FOX3 && NOVA_FOX3.atmoState ? NOVA_FOX3.atmoState() : null");
  const wind = await ev("window.NOVA_FOX3 && NOVA_FOX3.windState ? NOVA_FOX3.windState() : null");
  const shot = await send("Page.captureScreenshot", { format: "png" });
  const frames = await Promise.race([ev(`new Promise(res => { const ts = []; let last = performance.now(); function f(t) { ts.push(t - last); last = t; if (ts.length < 240) requestAnimationFrame(f); else res({ median: ts.sort((a,b)=>a-b)[120], p95: ts[Math.floor(ts.length*0.95)], n: ts.length }); } requestAnimationFrame(f); })`), sleep(20000).then(() => ({ timeout: true }))]);
  if (shot?.data) writeFileSync(`/tmp/atmo-${TAG}.png`, Buffer.from(shot.data, "base64"));
  console.log(JSON.stringify({ tag: TAG, state, atmo, wind, frames }, null, 1));
  ws.close(); chrome.kill();
  process.exit(0);
}
main().catch(e => { console.error(e); chrome.kill(); process.exit(1); });
