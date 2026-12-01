// Diagnostic: boot the p5realms page twice (fresh, then named) and
// print every console message / exception with timestamps.
import { spawn } from "node:child_process";
import { mkdtempSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";

const CHROME = process.env.NF_CHROME;
const PORT = 9431;
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const t0 = Date.now();
const stamp = () => ((Date.now() - t0) / 1000).toFixed(1) + "s";

const profile = mkdtempSync(join(tmpdir(), "novafox-diag-"));
const chrome = spawn(CHROME, [
  "--headless=new", "--no-sandbox", "--disable-dev-shm-usage",
  "--enable-unsafe-swiftshader", "--use-angle=swiftshader",
  "--autoplay-policy=no-user-gesture-required", "--ignore-certificate-errors",
  "--host-resolver-rules=MAP fox.phext.io 127.0.0.5",
  `--remote-debugging-port=${PORT}`, `--user-data-dir=${profile}`, "about:blank",
], { stdio: ["ignore", "ignore", "pipe"] });
chrome.stderr.on("data", () => {});
let wsUrl = null;
for (let i = 0; i < 50 && !wsUrl; i++) {
  try {
    const r = await fetch(`http://127.0.0.1:${PORT}/json/list`);
    const list = await r.json();
    const page = list.find((t) => t.type === "page");
    if (page) wsUrl = page.webSocketDebuggerUrl;
  } catch (e) {}
  await sleep(200);
}
const ws = new WebSocket(wsUrl);
await new Promise((res, rej) => { ws.onopen = res; ws.onerror = rej; });
let msgId = 0;
const pending = new Map();
ws.onmessage = (ev) => {
  const m = JSON.parse(ev.data);
  if (m.id && pending.has(m.id)) {
    const p = pending.get(m.id); pending.delete(m.id);
    if (m.error) p.reject(new Error(m.error.message)); else p.resolve(m.result);
  } else if (m.method === "Runtime.consoleAPICalled") {
    const args = (m.params.args || []).map((a) => a.value ?? a.description ?? "").join(" ");
    console.log(`[${stamp()}] console.${m.params.type}: ${args.slice(0, 300)}`);
  } else if (m.method === "Runtime.exceptionThrown") {
    const d = m.params.exceptionDetails;
    console.log(`[${stamp()}] EXCEPTION: ${(d.exception && d.exception.description || d.text || "").slice(0, 400)}`);
  }
};
function send(method, params = {}) {
  return new Promise((resolve, reject) => {
    const id = ++msgId;
    const timer = setTimeout(() => { pending.delete(id); reject(new Error("timeout " + method)); }, 20000);
    pending.set(id, { resolve: (v) => { clearTimeout(timer); resolve(v); },
                      reject: (e) => { clearTimeout(timer); reject(e); } });
    ws.send(JSON.stringify({ id, method, params }));
  });
}
async function evalJs(expression) {
  const r = await send("Runtime.evaluate", { expression, returnByValue: true, awaitPromise: true });
  if (r.exceptionDetails) throw new Error("page exception: " + (r.exceptionDetails.exception?.description || r.exceptionDetails.text));
  return r.result.value;
}
await send("Runtime.enable");
await send("Page.enable");
await send("Page.navigate", { url: "https://fox.phext.io/index.html" });
for (let i = 0; i < 40; i++) {
  await sleep(500);
  try { if (await evalJs("!!window.NOVA_FOX3")) { console.log(`[${stamp()}] boot1: NOVA_FOX3 present`); break; } } catch (e) { console.log(`[${stamp()}] boot1 poll: ${e.message.slice(0, 120)}`); }
}
await evalJs(`localStorage.setItem('nova-phox-name', '"probe-p5-realms"')`);
console.log(`[${stamp()}] name set; reloading`);
await evalJs("location.reload()");
await sleep(300);
for (let i = 0; i < 40; i++) {
  await sleep(500);
  try {
    const v = await evalJs("!!window.NOVA_FOX3");
    if (v) { console.log(`[${stamp()}] boot2: NOVA_FOX3 present`); break; }
    if (i % 6 === 0) console.log(`[${stamp()}] boot2 poll ${i}: not yet`);
  } catch (e) { console.log(`[${stamp()}] boot2 poll: ${e.message.slice(0, 120)}`); }
}
try { console.log("genState:", JSON.stringify(await evalJs("NOVA_FOX3.realmGenState()"))); } catch (e) { console.log("genState failed:", e.message.slice(0, 200)); }
chrome.kill("SIGKILL");
process.exit(0);
