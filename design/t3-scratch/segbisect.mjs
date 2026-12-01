import { spawn } from "node:child_process";
import { mkdtempSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const profile = mkdtempSync(join(tmpdir(), "nfsb-"));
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
async function trial(qs) {
  exc = [];
  await send("Page.navigate", { url: "http://127.0.0.1:8496/segbisect.html?" + qs });
  await sleep(2600);
  let info = null;
  try { const r = await send("Runtime.evaluate", { expression: "window.__SBIT || null", returnByValue: true });
    info = r.result.value; } catch (e) {}
  const threw = exc.some((e) => e.includes("Failed to execute 'write'"));
  console.log(`${qs} -> write-throw=${threw} len=${info ? info.len : "?"} exc=${exc.slice(0,1).join("")}`);
  return { threw, info };
}
// segments in order; module coords list has 27 entries (incl. joins)
let names = null;
for (let seg = -1; seg < 27; seg++) {
  const { threw, info } = await trial(`seg=${seg}`);
  if (info && info.names) names = info.names;
  if (threw) { console.log("FIRST FAILING SEG:", seg, "name:", names ? names[Object.keys(names)[seg]] : "?"); break; }
  if (seg === 26) console.log("all segments OK?!");
}
try { chrome.kill("SIGKILL"); } catch (e) {}
process.exit(0);
