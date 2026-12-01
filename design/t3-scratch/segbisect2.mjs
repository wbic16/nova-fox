import { spawn } from "node:child_process";
import { mkdtempSync, readFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const profile = mkdtempSync(join(tmpdir(), "nfsb2-"));
const chrome = spawn(process.env.NF_CHROME, ["--headless=new", "--no-sandbox",
  "--disable-dev-shm-usage", "--enable-unsafe-swiftshader", "--use-angle=swiftshader",
  `--remote-debugging-port=${process.env.NF_PORT}`, `--user-data-dir=${profile}`, "about:blank"],
  { stdio: ["ignore", "ignore", "pipe"] });
chrome.stderr.on("data", () => {});
async function wsUrl() { for (let i = 0; i < 50; i++) {
  try { const r = await fetch(`http://127.0.0.1:${process.env.NF_PORT}/json/list`);
    const p = (await r.json()).find((t) => t.type === "page");
    if (p) return p.webSocketDebuggerUrl; } catch (e) {} await sleep(200); } throw new Error("no dt"); }
let id = 0; const pending = new Map(); let exc = [];
const ws = new WebSocket(await wsUrl());
await new Promise((res, rej) => { ws.onopen = res; ws.onerror = rej; });
ws.onmessage = (ev) => { const m = JSON.parse(ev.data);
  if (m.id && pending.has(m.id)) { const p = pending.get(m.id); pending.delete(m.id);
    m.error ? p.reject(new Error(m.error.message)) : p.resolve(m.result); }
  else if (m.method === "Runtime.exceptionThrown")
    exc.push((m.params.exceptionDetails.exception?.description || "").split("\n")[0]); };
const send = (method, params = {}) => new Promise((resolve, reject) => {
  const i = ++id; pending.set(i, { resolve, reject });
  ws.send(JSON.stringify({ id: i, method, params })); });
await send("Runtime.enable"); await send("Page.enable");
async function trial(upto) {
  exc = [];
  await send("Page.navigate", { url: `http://127.0.0.1:8496/segbisect.html?seg=1&upto=${upto}` });
  await sleep(2200);
  return exc.some((e) => e.includes("Failed to execute 'write'"));
}
// module prefix for seg=1 is: "" (join) + "\n" + three[0..upto-1]; three.js length:
const threeLen = 1202334; // approx; binary search over a safe range
let lo = 0, hi = 1300000;
console.log("sanity full:", await trial(hi));
while (lo < hi) { const mid = (lo + hi) >> 1;
  if (await trial(mid)) hi = mid; else lo = mid + 1; }
console.log("smallest failing upto:", lo);
// print the source context around that offset from the tree's three source
const src = readFileSync(process.env.NF_THREE, "utf8");
console.log("context:", JSON.stringify(src.slice(Math.max(0, lo - 90), lo + 90)));
console.log("codes:", [...src.slice(lo - 3, lo + 3)].map((c) => c.codePointAt(0).toString(16)).join(" "));
try { chrome.kill("SIGKILL"); } catch (e) {}
process.exit(0);
