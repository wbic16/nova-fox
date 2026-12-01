// Micro-verification: the fox-hurt asset through mpHurt, with the
// ward/intro gates waited out (EE 1642). See verify-client.mjs for
// the full session; this isolates one leg the session kept missing.
import { spawn } from "node:child_process";
import { existsSync, mkdtempSync, readFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join, extname } from "node:path";
import { createHash } from "node:crypto";

const CHROME = process.env.NF_CHROME || "/opt/meta-chromium/chrome";
const PORT = Number(process.env.NF_PORT || 9474);
const SERVEDIR = process.env.NF_SERVEDIR || "/tmp/nf146";
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const profile = mkdtempSync(join(tmpdir(), "nf-hurt-"));
const POLICY = "/var/lib/hatch-browser/rootfs-base/usr/share/hatch/chromium/webgl-allowed-domains.txt";
const args = ["--headless=new", "--no-sandbox", "--disable-dev-shm-usage",
  "--enable-unsafe-swiftshader", "--use-angle=swiftshader",
  "--autoplay-policy=no-user-gesture-required", "--mute-audio"];
if (existsSync(POLICY)) {
  args.push(`--hatch-webgl-allowed-domains-file=${POLICY}`,
    `--hatch-webgl-allowed-domains-sha256=${createHash("sha256").update(readFileSync(POLICY)).digest("hex")}`);
}
args.push(`--remote-debugging-port=${PORT}`, `--user-data-dir=${profile}`, "about:blank");
const chrome = spawn(CHROME, args, { stdio: ["ignore", "ignore", "pipe"] });
chrome.stderr.on("data", () => {});
let ws, msgId = 0;
const pending = new Map();
function send(method, params = {}) {
  const id = ++msgId;
  return new Promise((resolve, reject) => { pending.set(id, { resolve, reject }); ws.send(JSON.stringify({ id, method, params })); });
}
async function ev(expr) {
  const r = await send("Runtime.evaluate", { expression: expr, returnByValue: true, awaitPromise: true });
  if (r.exceptionDetails) throw new Error(JSON.stringify(r.exceptionDetails).slice(0, 200));
  return r.result ? r.result.value : undefined;
}
try {
  let target = null;
  for (let i = 0; i < 40 && !target; i++) {
    try { const r = await fetch(`http://127.0.0.1:${PORT}/json/new?about:blank`, { method: "PUT" }); if (r.ok) target = await r.json(); } catch (e) {}
    if (!target) await sleep(500);
  }
  ws = new WebSocket(target.webSocketDebuggerUrl);
  await new Promise((res, rej) => { ws.onopen = res; ws.onerror = rej; });
  ws.onmessage = (m) => {
    const d = JSON.parse(m.data);
    if (d.method === "Fetch.requestPaused") {
      const p = d.params;
      const path = decodeURIComponent(new URL(p.request.url).pathname).replace(/^\/+/, "");
      const MIME = { ".html": "text/html", ".js": "text/javascript", ".json": "application/json", ".ogg": "audio/ogg", ".gz": "application/gzip", ".png": "image/png", ".mp4": "video/mp4", ".wasm": "application/wasm", ".mp3": "audio/mpeg" };
      (async () => {
        try {
          const body = readFileSync(join(SERVEDIR, path));
          await send("Fetch.fulfillRequest", { requestId: p.requestId, responseCode: 200, responseHeaders: [{ name: "Content-Type", value: MIME[extname(path)] || "application/octet-stream" }], body: body.toString("base64") });
        } catch (e) { await send("Fetch.fulfillRequest", { requestId: p.requestId, responseCode: 404, body: "" }); }
      })();
      return;
    }
    if (d.id && pending.has(d.id)) { const p = pending.get(d.id); pending.delete(d.id); if (d.error) p.reject(new Error(d.error.message)); else p.resolve(d.result); }
  };
  await send("Page.enable");
  await send("Runtime.enable");
  await send("Fetch.enable", { patterns: [{ urlPattern: "http://nf146.local/*", requestStage: "Request" }] });
  await send("Page.navigate", { url: "http://nf146.local/index.html" });
  let booted = false;
  for (let i = 0; i < 60 && !booted; i++) { await sleep(500); try { booted = await ev("!!(window.NOVA_FOX3 && window.NOVA_FOX3.charAudioState)"); } catch (e) {} }
  console.log("booted:", booted);
  // Dismiss splash, do a first hop (lifts the ward's first-jump leg).
  await send("Input.dispatchKeyEvent", { type: "keyDown", code: "Space", key: " " });
  await send("Input.dispatchKeyEvent", { type: "keyUp", code: "Space", key: " " });
  await sleep(1500);
  await send("Input.dispatchKeyEvent", { type: "keyDown", code: "Space", key: " " });
  await send("Input.dispatchKeyEvent", { type: "keyUp", code: "Space", key: " " });
  let char = await ev("NOVA_FOX3.charAudioState()");
  for (let i = 0; i < 40 && char.loaded < 18; i++) { await sleep(500); char = await ev("NOVA_FOX3.charAudioState()"); }
  console.log("char loaded:", char.loaded);
  // Stand clear of Arrival's 14-cell ward; let any intro hold expire.
  await ev("NOVA_FOX3.teleportTo(30, 30)");
  await sleep(6000);
  const near = await ev("NOVA_FOX3.monstersNear()");
  console.log("monsters near (30,30):", JSON.stringify(near && near.length));
  const hpBefore = await ev("NOVA_FOX3.mpState().self ? undefined : undefined").catch(() => undefined);
  const hpRet = await ev("NOVA_FOX3.mpHurt(1)");
  await sleep(400);
  const char2 = await ev("NOVA_FOX3.charAudioState()");
  console.log("mpHurt returned hp:", hpRet);
  console.log("fox-hurt count:", (char2.counts || {})["fox-hurt"] || 0, "counts:", JSON.stringify(char2.counts));
  // Second hurt after the 1.2 s invuln breath.
  await sleep(2000);
  const hpRet2 = await ev("NOVA_FOX3.mpHurt(1)");
  await sleep(400);
  const char3 = await ev("NOVA_FOX3.charAudioState()");
  console.log("second mpHurt hp:", hpRet2, "fox-hurt count:", (char3.counts || {})["fox-hurt"] || 0);
} catch (e) {
  console.error("micro-verify error:", e.message);
  process.exit(2);
} finally {
  try { chrome.kill(); } catch (e) {}
}
