CHROME_BIN=$(find /home/wbic16/.cache/ms-playwright -maxdepth 4 -name chrome -type f 2>/dev/null | sort | tail -n 1)
D=~/nf-env/areas/t3lite/builds/demo57
cp /tmp/selfwrite.html "$D/selfwrite.html"
cd "$D" && (python3 -m http.server 8495 --bind 127.0.0.1 >/tmp/sw-http.log 2>&1 & echo $! > /tmp/sw-http.pid)
sleep 1
cat > /tmp/sw-run.mjs <<'MJS'
import { spawn } from "node:child_process";
import { mkdtempSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const profile = mkdtempSync(join(tmpdir(), "nfsw-"));
const chrome = spawn(process.env.NF_CHROME, ["--headless=new", "--no-sandbox",
  "--disable-dev-shm-usage", "--enable-unsafe-swiftshader", "--use-angle=swiftshader",
  `--remote-debugging-port=${process.env.NF_PORT}`, `--user-data-dir=${profile}`, "about:blank"],
  { stdio: ["ignore", "ignore", "pipe"] });
chrome.stderr.on("data", () => {});
async function wsUrl() { for (let i = 0; i < 50; i++) {
  try { const r = await fetch(`http://127.0.0.1:${process.env.NF_PORT}/json/list`);
    const p = (await r.json()).find((t) => t.type === "page");
    if (p) return p.webSocketDebuggerUrl; } catch (e) {} await sleep(200); } throw new Error("no dt"); }
let id = 0; const pending = new Map(); const exc = [];
const ws = new WebSocket(await wsUrl());
await new Promise((res, rej) => { ws.onopen = res; ws.onerror = rej; });
ws.onmessage = (ev) => { const m = JSON.parse(ev.data);
  if (m.id && pending.has(m.id)) { const p = pending.get(m.id); pending.delete(m.id);
    m.error ? p.reject(new Error(m.error.message)) : p.resolve(m.result); }
  else if (m.method === "Runtime.exceptionThrown")
    exc.push((m.params.exceptionDetails.exception?.description || "").slice(0, 200)); };
const send = (method, params = {}) => new Promise((resolve, reject) => {
  const i = ++id; pending.set(i, { resolve, reject });
  ws.send(JSON.stringify({ id: i, method, params })); });
await send("Runtime.enable"); await send("Page.enable");
await send("Page.navigate", { url: process.env.NF_URL });
for (let i = 0; i < 40; i++) { await sleep(500);
  try { const r = await send("Runtime.evaluate", { expression:
    "({err: window.__SW_ERR || null, game: typeof window.NOVA_FOX3, out: (document.getElementById('out')||{}).textContent || null})",
    returnByValue: true });
    const v = r.result.value;
    if (v && (v.err || v.game === "object")) { console.log(JSON.stringify(v)); break; }
    if (i === 39) console.log("final:", JSON.stringify(v)); } catch (e) {} }
console.log("exceptions:", exc.join(" || ") || "(none)");
try { chrome.kill("SIGKILL"); } catch (e) {}
process.exit(0);
MJS
echo "=== mode=plain ==="
NF_CHROME="$CHROME_BIN" NF_PORT=9444 NF_URL="http://127.0.0.1:8495/selfwrite.html?mode=plain" timeout 90 node /tmp/sw-run.mjs
echo "=== mode=delay ==="
NF_CHROME="$CHROME_BIN" NF_PORT=9444 NF_URL="http://127.0.0.1:8495/selfwrite.html?mode=delay" timeout 90 node /tmp/sw-run.mjs
kill $(cat /tmp/sw-http.pid) 2>/dev/null; rm -f "$D/selfwrite.html"
