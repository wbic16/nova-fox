// Boot diagnostic: does the handle appear, and what exceptions fire?
import { spawn } from "node:child_process";
import { existsSync, mkdtempSync, readFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { createHash } from "node:crypto";
const CHROME = process.env.NF_CHROME || "/opt/meta-chromium/chrome";
const PORT = Number(process.env.NF_PORT || 9441);
const URL = process.env.NF_URL;
const WAIT = Number(process.env.NF_WAIT || 90000);
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const profile = mkdtempSync(join(tmpdir(), "nfdiag-"));
const POLICY = "/var/lib/hatch-browser/rootfs-base/usr/share/hatch/chromium/webgl-allowed-domains.txt";
const args = ["--headless=new", "--no-sandbox", "--disable-dev-shm-usage",
  "--enable-unsafe-swiftshader", "--use-angle=swiftshader",
  "--autoplay-policy=no-user-gesture-required"];
if (existsSync(POLICY)) args.push(`--hatch-webgl-allowed-domains-file=${POLICY}`,
  `--hatch-webgl-allowed-domains-sha256=${createHash("sha256").update(readFileSync(POLICY)).digest("hex")}`);
args.push(`--remote-debugging-port=${PORT}`, `--user-data-dir=${profile}`, "about:blank");
const chrome = spawn(CHROME, args, { stdio: ["ignore", "ignore", "pipe"] });
let cerr = ""; chrome.stderr.on("data", (d) => { cerr += d; });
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
    events.push("EXC: " + (m.params.exceptionDetails.exception?.description || m.params.exceptionDetails.text || "").slice(0, 300));
  else if (m.method === "Runtime.consoleAPICalled" && m.params.type === "error")
    events.push("CONSOLE-ERR: " + m.params.args.map((a) => a.value || a.description || "").join(" ").slice(0, 300));
  else if (m.method === "Log.entryAdded" && m.params.entry.level === "error")
    events.push("LOG-ERR: " + (m.params.entry.text || "").slice(0, 300));
};
function send(method, params = {}) {
  return new Promise((resolve, reject) => { const i = ++id;
    pending.set(i, { resolve, reject }); ws.send(JSON.stringify({ id: i, method, params })); });
}
await send("Runtime.enable"); await send("Page.enable"); await send("Log.enable");
await send("Page.navigate", { url: URL });
const t0 = Date.now(); let booted = -1;
while (Date.now() - t0 < WAIT) {
  try { const r = await send("Runtime.evaluate", { expression: "typeof window.NOVA_FOX3", returnByValue: true });
    if (r.result.value === "object") { booted = Date.now() - t0; break; } } catch (e) {}
  await sleep(500);
}
console.log(`URL ${URL}\nbooted: ${booted} ms`);
console.log("events:", events.length ? events.slice(0, 6).join("\n  ") : "(none)");
console.log("chrome stderr tail:", cerr.slice(-300).replace(/\n/g, " | "));
try { chrome.kill("SIGKILL"); } catch (e) {}
process.exit(0);
