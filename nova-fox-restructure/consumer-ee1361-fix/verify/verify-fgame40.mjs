// F-GAME-40 independent verification — played path.
// Serves nothing itself; loads the copied awsbox staging slot over HTTP
// in headless Chromium (same CDP pattern as builds/demo73/lite_e2e.mjs)
// and records: package fetch success, world arrival, cover art render,
// full-version link resolution. Env: NF_PORT, NF_URL, NF_OUT (dir).
import { spawn } from "node:child_process";
import { existsSync, mkdtempSync, readFileSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { createHash } from "node:crypto";

const CHROME = process.env.NF_CHROME || "/opt/meta-chromium/chrome";
const PORT = Number(process.env.NF_PORT || 9471);
const URL_ = process.env.NF_URL;
const OUT = process.env.NF_OUT || ".";
if (!URL_) { console.error("NF_URL required"); process.exit(2); }
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const results = {};
const log = [];
const say = (s) => { log.push(s); console.log(s); };

const profile = mkdtempSync(join(tmpdir(), "nf40-verify-"));
const POLICY = "/var/lib/hatch-browser/rootfs-base/usr/share/hatch/chromium/webgl-allowed-domains.txt";
const chromeArgs = [
  "--headless=new", "--no-sandbox", "--disable-dev-shm-usage",
  "--enable-unsafe-swiftshader", "--use-angle=swiftshader",
  "--autoplay-policy=no-user-gesture-required",
];
if (existsSync(POLICY)) {
  chromeArgs.push(
    `--hatch-webgl-allowed-domains-file=${POLICY}`,
    `--hatch-webgl-allowed-domains-sha256=${createHash("sha256").update(readFileSync(POLICY)).digest("hex")}`,
  );
}
chromeArgs.push(`--remote-debugging-port=${PORT}`, `--user-data-dir=${profile}`, "about:blank");
const chrome = spawn(CHROME, chromeArgs, { stdio: ["ignore", "ignore", "pipe"] });
let chromeErr = "";
chrome.stderr.on("data", (d) => { chromeErr += d; });

async function wsUrl() {
  for (let i = 0; i < 60; i++) {
    try {
      const r = await fetch(`http://127.0.0.1:${PORT}/json/list`);
      const list = await r.json();
      const page = list.find((t) => t.type === "page");
      if (page) return page.webSocketDebuggerUrl;
    } catch (e) {}
    await sleep(200);
  }
  throw new Error("devtools endpoint never came up");
}

let msgId = 0;
const pending = new Map();
const consoleMsgs = [];
const network = [];
let ws;
function send(method, params = {}) {
  return new Promise((resolve, reject) => {
    const id = ++msgId;
    const timer = setTimeout(() => { pending.delete(id); reject(new Error(`CDP timeout: ${method}`)); }, 30000);
    pending.set(id, { label: method,
      resolve: (v) => { clearTimeout(timer); resolve(v); },
      reject: (e) => { clearTimeout(timer); reject(e); } });
    try { ws.send(JSON.stringify({ id, method, params })); }
    catch (e) { clearTimeout(timer); pending.delete(id); reject(e); }
  });
}
async function evalJs(expression) {
  const r = await send("Runtime.evaluate", { expression, returnByValue: true, awaitPromise: true });
  if (!r || !r.result) throw new Error("evaluate: no result");
  if (r.exceptionDetails) throw new Error("page exception: " + (r.exceptionDetails.exception?.description || r.exceptionDetails.text));
  return r.result.value;
}
async function shot(name) {
  const r = await send("Page.captureScreenshot", { format: "png" });
  writeFileSync(join(OUT, name), Buffer.from(r.data, "base64"));
  say(`screenshot saved: ${name}`);
}

try {
  ws = new WebSocket(await wsUrl());
  await new Promise((res, rej) => { ws.onopen = res; ws.onerror = rej; });
  ws.onclose = () => { for (const p of pending.values()) p.reject(new Error("CDP closed: " + p.label)); pending.clear(); };
  ws.onmessage = (ev) => {
    const m = JSON.parse(ev.data);
    if (m.id && pending.has(m.id)) {
      const p = pending.get(m.id); pending.delete(m.id);
      if (m.error) p.reject(new Error(`CDP error ${p.label}: ` + (m.error.message || "")));
      else p.resolve(m.result);
    } else if (m.method === "Runtime.consoleAPICalled") {
      consoleMsgs.push({ type: m.params.type, text: (m.params.args || []).map(a => a.value ?? a.description ?? "").join(" ") });
    } else if (m.method === "Runtime.exceptionThrown") {
      consoleMsgs.push({ type: "exception", text: m.params.exceptionDetails.exception?.description || m.params.exceptionDetails.text || "" });
    } else if (m.method === "Log.entryAdded") {
      consoleMsgs.push({ type: "log:" + m.params.entry.level, text: m.params.entry.text + " " + (m.params.entry.url || "") });
    } else if (m.method === "Network.responseReceived") {
      network.push({ url: m.params.response.url, status: m.params.response.status });
    } else if (m.method === "Network.loadingFailed") {
      network.push({ url: "(failed) " + (m.params.type || ""), status: "FAILED:" + (m.params.errorText || "") });
    }
  };
  await send("Runtime.enable");
  await send("Page.enable");
  await send("Network.enable");
  await send("Log.enable");
  await send("Emulation.setDeviceMetricsOverride", { width: 1280, height: 800, deviceScaleFactor: 1, mobile: false });

  say("navigating: " + URL_);
  await send("Page.navigate", { url: URL_ });

  // Early title-screen screenshot (cover art state) — poll for the img.
  let coverEarly = null;
  for (let i = 0; i < 40; i++) {
    try {
      coverEarly = await evalJs(`(() => { const im = document.querySelector('img[alt="Nova Fox cover art"]') || document.getElementById('nf-cover-poster');
        return im ? { found: true, complete: im.complete, naturalWidth: im.naturalWidth, naturalHeight: im.naturalHeight, src: im.getAttribute('src') } : { found: false }; })()`);
      if (coverEarly && coverEarly.found && coverEarly.complete) break;
    } catch (e) {}
    await sleep(250);
  }
  say("cover early: " + JSON.stringify(coverEarly));
  await shot("01-title-screen.png");

  // Poll for world arrival: window.NOVA_FOX3 (the game's own boot flag,
  // same signal lite_e2e.mjs waitBoot uses) up to 90s.
  let bootMs = -1; const t0 = Date.now();
  while (Date.now() - t0 < 90000) {
    try { if (await evalJs("!!window.NOVA_FOX3")) { bootMs = Date.now() - t0; break; } } catch (e) {}
    await sleep(500);
  }
  say("bootMs (window.NOVA_FOX3): " + bootMs);
  results.bootMs = bootMs;
  await sleep(3000); // let the world settle/render a few frames
  await shot("02-world.png");

  const state = await evalJs(`(() => {
    const bodyText = document.body ? document.body.innerText : "";
    const im = document.querySelector('img[alt="Nova Fox cover art"]') || document.getElementById('nf-cover-poster');
    const full = document.getElementById('nf-load-full');
    const canvases = [...document.querySelectorAll('canvas')].map(c => ({ w: c.width, h: c.height }));
    return {
      title: document.title,
      hasWorldDidNotArrive: bodyText.includes("the world did not arrive"),
      hasPackageFetchFailed: bodyText.includes("package fetch failed"),
      bodyTextSample: bodyText.slice(0, 600),
      cover: im ? { found: true, complete: im.complete, naturalWidth: im.naturalWidth, naturalHeight: im.naturalHeight,
                    renderedW: im.getBoundingClientRect().width, renderedH: im.getBoundingClientRect().height,
                    visible: im.getBoundingClientRect().width > 0 && getComputedStyle(im).display !== 'none' } : { found: false },
      fullLink: full ? { hrefAttr: full.getAttribute('href'), hrefResolved: full.href, text: full.innerText } : null,
      canvases,
      hasGame: !!window.NOVA_FOX3,
    };
  })()`);
  say("final state: " + JSON.stringify(state, null, 1));
  Object.assign(results, { state });

  results.console = consoleMsgs;
  results.network = network;
  const pkg = network.filter(n => n.url.includes("nova-fox.phext.gz"));
  say("package requests: " + JSON.stringify(pkg));
  results.packageRequests = pkg;
  const coverReq = network.filter(n => n.url.includes("cover.jpg"));
  say("cover requests: " + JSON.stringify(coverReq));
  results.coverRequests = coverReq;
} catch (e) {
  say("VERIFIER ERROR: " + (e.stack || e));
  results.error = String(e);
} finally {
  writeFileSync(join(OUT, "verify-result.json"), JSON.stringify(results, null, 1));
  writeFileSync(join(OUT, "verify-log.txt"), log.join("\n") + "\n--- chrome stderr tail ---\n" + chromeErr.slice(-2000));
  try { chrome.kill(); } catch (e) {}
}
