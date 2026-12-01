// Diagnostic (P-2 fix verification): where does a fresh profile's
// pack come from, and does it survive a relaunch of the same
// profile? Boots the p2fix stand-in tree exactly like probe-p2.mjs
// (same seeding), prints digState + the raw LS economy at each
// stage. No carving, no keys — enterWorld's own click is the only
// input, and the pack is read before and after it.
import { spawn } from "node:child_process";
import { existsSync, mkdtempSync, readFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { createHash } from "node:crypto";

const CHROME = process.env.NF_CHROME || "/opt/meta-chromium/chrome";
const PORT = Number(process.env.NF_PORT || 9427);
const URL = process.env.NF_URL || "https://fox.phext.io/index.html";
const TOKEN = process.env.NF_TOKEN_FILE
  ? readFileSync(process.env.NF_TOKEN_FILE, "utf8").trim() : "";
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

async function launch(profile) {
  const POLICY = process.env.NF_POLICY ||
    "/var/lib/hatch-browser/rootfs-base/usr/share/hatch/chromium/webgl-allowed-domains.txt";
  const policyExists = existsSync(POLICY);
  const policySha = policyExists
    ? createHash("sha256").update(readFileSync(POLICY)).digest("hex") : null;
  const args = [
    "--headless=new", "--no-sandbox", "--disable-dev-shm-usage",
    "--enable-unsafe-swiftshader", "--use-angle=swiftshader",
    "--autoplay-policy=no-user-gesture-required",
    "--ignore-certificate-errors",
    "--host-resolver-rules=MAP fox.phext.io 127.0.0.7",
  ];
  if (policyExists) {
    args.push(`--hatch-webgl-allowed-domains-file=${POLICY}`,
      `--hatch-webgl-allowed-domains-sha256=${policySha}`);
  }
  args.push(`--remote-debugging-port=${PORT}`, `--user-data-dir=${profile}`, "about:blank");
  const chrome = spawn(CHROME, args, { stdio: ["ignore", "ignore", "pipe"] });
  chrome.stderr.on("data", () => {});
  let ws;
  for (let i = 0; i < 50; i++) {
    try {
      const r = await fetch(`http://127.0.0.1:${PORT}/json/list`);
      const list = await r.json();
      const page = list.find((t) => t.type === "page");
      if (page) { ws = page.webSocketDebuggerUrl; break; }
    } catch (e) { /* not up */ }
    await sleep(200);
  }
  const sock = new WebSocket(ws);
  await new Promise((res, rej) => { sock.onopen = res; sock.onerror = rej; });
  let id = 0; const pending = new Map();
  sock.onmessage = (ev) => {
    const m = JSON.parse(ev.data);
    if (m.id && pending.has(m.id)) {
      const p = pending.get(m.id); pending.delete(m.id);
      if (m.error) p.reject(new Error(m.error.message)); else p.resolve(m.result);
    }
  };
  const send = (method, params = {}) => new Promise((resolve, reject) => {
    const mid = ++id;
    pending.set(mid, { resolve, reject });
    sock.send(JSON.stringify({ id: mid, method, params }));
  });
  const evalJs = async (expr) => {
    const r = await send("Runtime.evaluate", { expression: expr, returnByValue: true, awaitPromise: true });
    if (r.exceptionDetails) throw new Error("page exception: " + (r.exceptionDetails.exception?.description || ""));
    return r.result.value;
  };
  return { chrome, send, evalJs };
}

const snap = async (F, label) => {
  try {
    const m = await F.evalJs("NOVA_FOX3.digState().materials");
    const raw = await F.evalJs("(localStorage.getItem('nova-phox-economy') || '').slice(0, 200)");
    const st = await F.evalJs("(() => { const s = NOVA_FOX3.state; return s.realm + '@' + s.pos.x.toFixed(1) + ',' + s.pos.y.toFixed(1) + ',' + s.pos.z.toFixed(1); })()");
    console.log(`SNAP ${label}: pack=${JSON.stringify(m)} state=${st} ls=${raw ? "present" : "absent"}`);
  } catch (e) { console.log(`SNAP ${label}: <${e.message}>`); }
};

const profile = mkdtempSync(join(tmpdir(), "novafox-diag-"));
console.log("profile:", profile);
let F = await launch(profile);
await F.send("Runtime.enable"); await F.send("Page.enable");
await F.send("Page.navigate", { url: URL });
for (let i = 0; i < 60; i++) { await sleep(250); try { if (await F.evalJs("!!window.NOVA_FOX3")) break; } catch (e) {} }
await snap(F, "first boot, before seeding");
await F.evalJs(`localStorage.setItem('nova-phox-token', ${JSON.stringify(JSON.stringify(TOKEN))})`);
await F.evalJs(`localStorage.setItem('nova-phox-name', ${JSON.stringify(JSON.stringify("probe-p2-dig"))})`);
await F.evalJs("localStorage.setItem('nf.scheme', 'wasd')");
await F.evalJs("location.reload()");
for (let i = 0; i < 60; i++) { await sleep(250); try { if (await F.evalJs("!!window.NOVA_FOX3")) break; } catch (e) {} }
await snap(F, "after reload, before enterWorld");
await sleep(800);
await F.evalJs("document.getElementById('splash-btn').click()");
await sleep(300);
await snap(F, "after splash click, before the center mouse click");
await F.send("Input.dispatchMouseEvent", { type: "mousePressed", x: 640, y: 360, button: "left", clickCount: 1 });
await F.send("Input.dispatchMouseEvent", { type: "mouseReleased", x: 640, y: 360, button: "left", clickCount: 1 });
await sleep(1000);
await snap(F, "after enterWorld center click +1s");
await sleep(20000);
await snap(F, "+20s idle");
await sleep(40000);
await snap(F, "+60s idle");
// graceful close: CDP Browser.close lets Chrome flush storage.
try { await F.send("Browser.close"); } catch (e) { /* closing */ }
await sleep(3000);
try { F.chrome.kill("SIGKILL"); } catch (e) { /* already gone */ }
await sleep(1000);
console.log("--- relaunch same profile ---");
F = await launch(profile);
await F.send("Runtime.enable"); await F.send("Page.enable");
await F.send("Page.navigate", { url: URL });
for (let i = 0; i < 60; i++) { await sleep(250); try { if (await F.evalJs("!!window.NOVA_FOX3")) break; } catch (e) {} }
await snap(F, "relaunched profile, at boot");
await sleep(15000);
await snap(F, "relaunched +15s");
try { await F.send("Browser.close"); } catch (e) { /* closing */ }
await sleep(2000);
try { F.chrome.kill("SIGKILL"); } catch (e) { /* already gone */ }
console.log("diag done");
process.exit(0);
