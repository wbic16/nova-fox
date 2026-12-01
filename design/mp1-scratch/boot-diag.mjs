// MP-1 boot diagnostic: one client against the stand-in, verbose.
import { spawn, execFileSync } from "node:child_process";
import { existsSync, mkdtempSync, readFileSync, statSync } from "node:fs";
import { createServer as createHttps } from "node:https";
import { createServer as createHttp } from "node:http";
import { connect as netConnect } from "node:net";
import { tmpdir } from "node:os";
import { dirname, extname, join, normalize } from "node:path";
import { fileURLToPath } from "node:url";
import { createHash } from "node:crypto";

const CHROME = process.env.NF_CHROME;
const PORT = Number(process.env.NF_PORT || 9438);
const TREE = process.env.NF_TREE || dirname(fileURLToPath(import.meta.url));
const GW_PORT = Number(process.env.NF_GW_PORT || 18962);
const STANDIN = process.env.NF_STANDIN_IP || "127.0.0.21";
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

const certDir = mkdtempSync(join(tmpdir(), "mp1-cert-"));
execFileSync("openssl", ["req", "-x509", "-newkey", "rsa:2048", "-nodes",
  "-keyout", join(certDir, "key.pem"), "-out", join(certDir, "cert.pem"),
  "-days", "2", "-subj", "/CN=fox.phext.io",
  "-addext", "subjectAltName=DNS:fox.phext.io,DNS:phext.tech"], { stdio: "ignore" });
const MIME = { ".html": "text/html", ".js": "text/javascript", ".mjs": "text/javascript",
  ".json": "application/json", ".gz": "application/gzip", ".png": "image/png",
  ".mp3": "audio/mpeg", ".mp4": "video/mp4", ".wasm": "application/wasm" };
const standin = createHttps(
  { key: readFileSync(join(certDir, "key.pem")), cert: readFileSync(join(certDir, "cert.pem")) },
  (req, res) => {
    const host = (req.headers.host || "").split(":")[0];
    console.log("  standin req:", host, req.url.slice(0, 80));
    if (host === "phext.tech") {
      const up = createHttp.request(
        { host: "127.0.0.1", port: GW_PORT, path: req.url, method: req.method,
          headers: { ...req.headers, host: `127.0.0.1:${GW_PORT}` } },
        (ur) => { res.writeHead(ur.statusCode, ur.headers); ur.pipe(res); });
      up.on("error", (e) => { console.log("  proxy err:", e.message); res.writeHead(502); res.end(); });
      req.pipe(up);
      return;
    }
    let path = normalize(decodeURIComponent(new URL(req.url, "http://x").pathname)).replace(/^(\.\.[/\\])+/, "");
    if (path === "/" || path === "\\") path = "/index.html";
    const file = join(TREE, path);
    if (!existsSync(file) || !statSync(file).isFile()) { res.writeHead(404); res.end(); return; }
    const data = readFileSync(file);
    res.writeHead(200, { "Content-Type": MIME[extname(file)] || "application/octet-stream", "Content-Length": data.length });
    res.end(data);
  });
standin.on("upgrade", (req, socket, head) => {
  console.log("  standin upgrade:", req.headers.host, req.url);
  const back = netConnect({ host: "127.0.0.1", port: GW_PORT, localAddress: STANDIN }, () => {
    back.write(`${req.method} ${req.url} HTTP/${req.httpVersion}\r\n`);
    for (let i = 0; i < req.rawHeaders.length; i += 2) back.write(`${req.rawHeaders[i]}: ${req.rawHeaders[i + 1]}\r\n`);
    back.write("\r\n");
    if (head && head.length) back.write(head);
    back.pipe(socket); socket.pipe(back);
  });
  back.on("error", () => socket.destroy());
  socket.on("error", () => back.destroy());
});
if (!process.env.NF_STANDIN_EXTERNAL) { await new Promise((r) => standin.listen(443, STANDIN, r)); }
console.log("stand-in up on", STANDIN, process.env.NF_STANDIN_EXTERNAL ? "(external)" : "");

const PLAIN = !!process.env.NF_PLAIN;
if (PLAIN) {
  const { createServer } = await import("node:http");
  createServer((req, res) => {
    let p = normalize(decodeURIComponent(new URL(req.url, "http://x").pathname)).replace(/^(\.\.[/\\])+/, "");
    if (p === "/") p = "/index.html";
    const f = join(TREE, p);
    if (!existsSync(f) || !statSync(f).isFile()) { res.writeHead(404); res.end(); return; }
    const d = readFileSync(f);
    res.writeHead(200, { "Content-Type": MIME[extname(f)] || "application/octet-stream", "Content-Length": d.length });
    res.end(d);
  }).listen(8497, "127.0.0.1");
  console.log("plain stand-in on 127.0.0.1:8497");
}
const profile = mkdtempSync(join(tmpdir(), "mp1-diag-"));
const args = ["--headless=new", "--no-sandbox", "--disable-dev-shm-usage",
  "--enable-unsafe-swiftshader", "--use-angle=swiftshader",
  "--autoplay-policy=no-user-gesture-required", "--ignore-certificate-errors",
  ...(PLAIN ? [] : [`--host-resolver-rules=MAP fox.phext.io ${STANDIN}, MAP phext.tech ${STANDIN}`])];
if (process.env.NF_PLAIN === "3") args.push(`--host-resolver-rules=MAP fox.phext.io ${STANDIN}, MAP phext.tech ${STANDIN}`);
const POLICY = "/var/lib/hatch-browser/rootfs-base/usr/share/hatch/chromium/webgl-allowed-domains.txt";
if (existsSync(POLICY)) {
  args.push(`--hatch-webgl-allowed-domains-file=${POLICY}`,
    `--hatch-webgl-allowed-domains-sha256=${createHash("sha256").update(readFileSync(POLICY)).digest("hex")}`);
}
args.push(`--remote-debugging-port=${PORT}`, `--user-data-dir=${profile}`, "about:blank");
const chrome = spawn(CHROME, args, { stdio: ["ignore", "ignore", "pipe"] });
chrome.stderr.on("data", (d) => process.stdout.write("[chrome] " + d.toString().slice(0, 300)));
let wsUrl = null;
for (let i = 0; i < 50 && !wsUrl; i++) {
  try {
    const list = await (await fetch(`http://127.0.0.1:${PORT}/json/list`)).json();
    const page = list.find((t) => t.type === "page");
    if (page) wsUrl = page.webSocketDebuggerUrl;
  } catch (e) {}
  if (!wsUrl) await sleep(200);
}
console.log("cdp:", wsUrl);
const ws = new WebSocket(wsUrl);
await new Promise((res, rej) => { ws.onopen = res; ws.onerror = rej; });
let mid = 0; const pending = new Map();
ws.onmessage = (e) => {
  const m = JSON.parse(e.data);
  if (m.id && pending.has(m.id)) { pending.get(m.id)(m.result); pending.delete(m.id); }
  if (m.method === "Runtime.exceptionThrown") console.log("PAGE EXCEPTION:", JSON.stringify(m.params?.exceptionDetails?.exception?.description || m.params?.exceptionDetails?.text).slice(0, 400));
  if (m.method === "Runtime.consoleAPICalled") console.log("console:", m.params.type, (m.params.args || []).map((a) => String(a.value ?? a.description ?? "")).join(" ").slice(0, 300));
  if (m.method === "Network.loadingFailed") console.log("NET FAIL:", m.params.errorText, m.params.type);
  if (m.method === "Log.entryAdded") console.log("LOG:", m.params.entry.level, m.params.entry.text.slice(0, 300));
};
const send = (method, params = {}) => new Promise((resolve) => {
  const id = ++mid; pending.set(id, resolve);
  ws.send(JSON.stringify({ id, method, params }));
});
await send("Runtime.enable");
await send("Page.enable");
await send("Network.enable");
await send("Log.enable");
const toks = JSON.parse(readFileSync("/home/wbic16/mp1-gw/test-tokens.json", "utf8"));
await send("Page.addScriptToEvaluateOnNewDocument", {
  source: `localStorage.setItem("nova-phox-token", ${JSON.stringify(JSON.stringify(toks.a))});
           localStorage.setItem("nova-phox-name", "TESTFOX-A-MP1");
           localStorage.setItem("nf.scheme", "wasd");`,
});
console.log("navigating...");
await send("Page.navigate", { url: process.env.NF_PLAIN === "2" ? "https://127.0.0.1/" : (PLAIN ? "http://127.0.0.1:8497/" : "https://fox.phext.io/") });
for (let i = 0; i < 24; i++) {
  await sleep(2500);
  const r = await send("Runtime.evaluate", { expression: `({nf: typeof window.NOVA_FOX3, ready: document.readyState, title: document.title, href: location.href, bodyLen: document.body ? document.body.innerHTML.length : -1})`, returnByValue: true });
  console.log(`t=${(i + 1) * 2.5}s`, JSON.stringify(r?.result?.value), r?.exceptionDetails ? "EXC" : "");
  if (r?.result?.value?.nf === "object") break;
}
try { chrome.kill("SIGKILL"); } catch (e) {}
if (!process.env.NF_STANDIN_EXTERNAL) standin.close();
process.exit(0);
