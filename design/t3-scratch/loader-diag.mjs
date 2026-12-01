import { spawn } from "node:child_process";
import { existsSync, mkdtempSync, readFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { createHash } from "node:crypto";
const CHROME = process.env.NF_CHROME;
const PORT = Number(process.env.NF_PORT || 9442);
const URL = process.env.NF_URL;
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const profile = mkdtempSync(join(tmpdir(), "nfldiag-"));
const POLICY = "/var/lib/hatch-browser/rootfs-base/usr/share/hatch/chromium/webgl-allowed-domains.txt";
const args = ["--headless=new", "--no-sandbox", "--disable-dev-shm-usage",
  "--enable-unsafe-swiftshader", "--use-angle=swiftshader",
  "--autoplay-policy=no-user-gesture-required"];
if (existsSync(POLICY)) args.push(`--hatch-webgl-allowed-domains-file=${POLICY}`,
  `--hatch-webgl-allowed-domains-sha256=${createHash("sha256").update(readFileSync(POLICY)).digest("hex")}`);
args.push(`--remote-debugging-port=${PORT}`, `--user-data-dir=${profile}`, "about:blank");
const chrome = spawn(CHROME, args, { stdio: ["ignore", "ignore", "pipe"] });
chrome.stderr.on("data", () => {});
async function wsUrl() {
  for (let i = 0; i < 50; i++) {
    try { const r = await fetch(`http://127.0.0.1:${PORT}/json/list`);
      const p = (await r.json()).find((t) => t.type === "page");
      if (p) return p.webSocketDebuggerUrl; } catch (e) {}
    await sleep(200);
  } throw new Error("no devtools");
}
let id = 0; const pending = new Map(); const events = [];
const ws = new WebSocket(await wsUrl());
await new Promise((res, rej) => { ws.onopen = res; ws.onerror = rej; });
ws.onmessage = (ev) => {
  const m = JSON.parse(ev.data);
  if (m.id && pending.has(m.id)) { const p = pending.get(m.id); pending.delete(m.id);
    m.error ? p.reject(new Error(m.error.message)) : p.resolve(m.result); }
  else if (m.method === "Runtime.exceptionThrown")
    events.push("EXC: " + (m.params.exceptionDetails.exception?.description || "").slice(0, 400));
};
function send(method, params = {}) {
  return new Promise((resolve, reject) => { const i = ++id;
    pending.set(i, { resolve, reject }); ws.send(JSON.stringify({ id: i, method, params })); });
}
const ev = async (expr) => (await send("Runtime.evaluate", { expression: expr, returnByValue: true })).result.value;
await send("Runtime.enable"); await send("Page.enable");
await send("Page.navigate", { url: URL });
for (let i = 0; i < 40; i++) {
  await sleep(500);
  try {
    const s = await ev(`(() => { const L = window.__NF_LOADER;
      const e = document.getElementById('nf-load-err-msg');
      return { phase: L && L.phase, fetched: L && L.fetched, opened: L && L.opened,
               scrolls: L && L.scrolls, err: e ? e.textContent : null,
               game: typeof window.NOVA_FOX3 }; })()`);
    console.log(JSON.stringify(s));
    if (s && (s.phase === "error" || s.game === "object")) break;
  } catch (e) { console.log("eval err (doc replaced?)", String(e).slice(0, 80)); break; }
}
console.log("events:", events.join("\n  ") || "(none)");
try { chrome.kill("SIGKILL"); } catch (e) {}
process.exit(0);
