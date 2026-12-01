CHROME_BIN=$(find /home/wbic16/.cache/ms-playwright -maxdepth 4 -name chrome -type f 2>/dev/null | sort | tail -n 1)
D=~/nf-env/areas/t3lite/builds/demo57
cp /tmp/writeprobe.html "$D/writeprobe.html"
cd "$D" && (python3 -m http.server 8494 --bind 127.0.0.1 >/tmp/wp-http.log 2>&1 & echo $! > /tmp/wp-http.pid)
sleep 1
cat > /tmp/wp-run.mjs <<'MJS'
import { spawn } from "node:child_process";
import { mkdtempSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const profile = mkdtempSync(join(tmpdir(), "nfwp-"));
const chrome = spawn(process.env.NF_CHROME, ["--headless=new", "--no-sandbox",
  "--disable-dev-shm-usage", `--remote-debugging-port=${process.env.NF_PORT}`,
  `--user-data-dir=${profile}`, "about:blank"], { stdio: ["ignore", "ignore", "pipe"] });
chrome.stderr.on("data", () => {});
async function wsUrl() { for (let i = 0; i < 50; i++) {
  try { const r = await fetch(`http://127.0.0.1:${process.env.NF_PORT}/json/list`);
    const p = (await r.json()).find((t) => t.type === "page");
    if (p) return p.webSocketDebuggerUrl; } catch (e) {} await sleep(200); } throw new Error("no dt"); }
let id = 0; const pending = new Map();
const ws = new WebSocket(await wsUrl());
await new Promise((res, rej) => { ws.onopen = res; ws.onerror = rej; });
ws.onmessage = (ev) => { const m = JSON.parse(ev.data);
  if (m.id && pending.has(m.id)) { const p = pending.get(m.id); pending.delete(m.id);
    m.error ? p.reject(new Error(m.error.message)) : p.resolve(m.result); } };
const send = (method, params = {}) => new Promise((resolve, reject) => {
  const i = ++id; pending.set(i, { resolve, reject });
  ws.send(JSON.stringify({ id: i, method, params })); });
await send("Runtime.enable"); await send("Page.enable");
await send("Page.navigate", { url: "http://127.0.0.1:8494/writeprobe.html" });
for (let i = 0; i < 60; i++) { await sleep(500);
  const r = await send("Runtime.evaluate", { expression: "window.__WP_DONE || null", returnByValue: true });
  if (r.result.value) { console.log(r.result.value); break; } }
try { chrome.kill("SIGKILL"); } catch (e) {}
process.exit(0);
MJS
NF_CHROME="$CHROME_BIN" NF_PORT=9443 timeout 120 node /tmp/wp-run.mjs
kill $(cat /tmp/wp-http.pid) 2>/dev/null; rm -f "$D/writeprobe.html"
