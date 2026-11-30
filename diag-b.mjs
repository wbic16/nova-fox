// Diagnostic 3: what does a FRESH profile render at the trench columns?
import { spawn } from "node:child_process";
import { existsSync, mkdtempSync, readFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { createHash } from "node:crypto";

const CHROME = "/home/wbic16/.cache/ms-playwright/chromium-1255/chrome-linux64/chrome";
const PORT = 9418;
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const profile = mkdtempSync(join(tmpdir(), "novafox-diagB-"));
const POLICY = "/var/lib/hatch-browser/rootfs-base/usr/share/hatch/chromium/webgl-allowed-domains.txt";
const args = ["--headless=new", "--no-sandbox", "--disable-dev-shm-usage",
  "--enable-unsafe-swiftshader", "--use-angle=swiftshader",
  "--autoplay-policy=no-user-gesture-required", "--ignore-certificate-errors",
  "--host-resolver-rules=MAP fox.phext.io 127.0.0.1"];
if (existsSync(POLICY)) {
  args.push(`--hatch-webgl-allowed-domains-file=${POLICY}`,
    `--hatch-webgl-allowed-domains-sha256=${createHash("sha256").update(readFileSync(POLICY)).digest("hex")}`);
}
args.push(`--remote-debugging-port=${PORT}`, `--user-data-dir=${profile}`, "about:blank");
const chrome = spawn(CHROME, args, { stdio: ["ignore", "ignore", "pipe"] });
chrome.stderr.on("data", () => {});
let ws, msgId = 0;
const pending = new Map();
async function wsUrl() {
  for (let i = 0; i < 50; i++) {
    try {
      const r = await fetch(`http://127.0.0.1:${PORT}/json/list`);
      const page = (await r.json()).find((t) => t.type === "page");
      if (page) return page.webSocketDebuggerUrl;
    } catch (e) {}
    await sleep(200);
  }
  throw new Error("no devtools");
}
ws = new WebSocket(await wsUrl());
await new Promise((res, rej) => { ws.onopen = res; ws.onerror = rej; });
ws.onmessage = (ev) => {
  const m = JSON.parse(ev.data);
  if (m.id && pending.has(m.id)) {
    const p = pending.get(m.id);
    pending.delete(m.id);
    if (m.error) p.reject(new Error(m.error.message));
    else p.resolve(m.result);
  }
};
function send(method, params = {}) {
  return new Promise((resolve, reject) => {
    const id = ++msgId;
    pending.set(id, { resolve, reject });
    ws.send(JSON.stringify({ id, method, params }));
  });
}
async function evalJs(expression) {
  const r = await send("Runtime.evaluate", { expression, returnByValue: true, awaitPromise: true });
  if (r.exceptionDetails) throw new Error(r.exceptionDetails.exception?.description || "page exception");
  return r.result.value;
}
await send("Runtime.enable");
await send("Page.enable");
await send("Page.navigate", { url: "https://fox.phext.io/index.html" });
for (let i = 0; i < 60; i++) {
  await sleep(250);
  try { if (await evalJs("!!window.NOVA_FOX3")) break; } catch (e) {}
}
await sleep(2500);
console.log("profile:", profile);
console.log("geoState:", await evalJs("JSON.stringify(NOVA_FOX3.geoState())"));
console.log("eco outbox LS:", await evalJs("localStorage.getItem('nova-phox-eco-outbox')"));
console.log("all LS keys:", await evalJs("Object.keys(localStorage).join(',')"));
await sleep(25000);
console.log("geoState after 25s:", await evalJs("JSON.stringify(NOVA_FOX3.geoState())"));
for (const x of [29, 30, 31, 35]) {
  const col = await evalJs(`(() => { const F = window.NOVA_FOX3; const out = [];
    for (let y = 12; y <= 19; y++) out.push(y + ':' + F.geoBlockAt('ashfall', ${x}, y, 30));
    return out.join(' '); })()`);
  console.log(`ashfall x=${x} z=30 blocks:`, col);
}
chrome.kill("SIGKILL");
process.exit(0);
