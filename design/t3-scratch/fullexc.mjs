import { spawn } from "node:child_process";
import { mkdtempSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const profile = mkdtempSync(join(tmpdir(), "nffe-"));
const chrome = spawn(process.env.NF_CHROME, ["--headless=new", "--no-sandbox",
  "--disable-dev-shm-usage", "--enable-unsafe-swiftshader", "--use-angle=swiftshader",
  `--remote-debugging-port=${process.env.NF_PORT}`, `--user-data-dir=${profile}`, "about:blank"],
  { stdio: ["ignore", "ignore", "pipe"] });
chrome.stderr.on("data", () => {});
async function wsUrl() { for (let i = 0; i < 50; i++) {
  try { const r = await fetch(`http://127.0.0.1:${process.env.NF_PORT}/json/list`);
    const p = (await r.json()).find((t) => t.type === "page");
    if (p) return p.webSocketDebuggerUrl; } catch (e) {} await sleep(200); } throw new Error("no dt"); }
let id = 0; const pending = new Map(); const raw = [];
const ws = new WebSocket(await wsUrl());
await new Promise((res, rej) => { ws.onopen = res; ws.onerror = rej; });
ws.onmessage = (ev) => { const m = JSON.parse(ev.data);
  if (m.id && pending.has(m.id)) { const p = pending.get(m.id); pending.delete(m.id);
    m.error ? p.reject(new Error(m.error.message)) : p.resolve(m.result); }
  else if (m.method === "Runtime.exceptionThrown") raw.push(JSON.stringify(m.params.exceptionDetails).slice(0, 900));
  else if (m.method === "Runtime.consoleAPICalled" && m.params.type === "error")
    raw.push("console: " + m.params.args.map((a) => a.description || a.value || "").join(" ").slice(0, 300)); };
const send = (method, params = {}) => new Promise((resolve, reject) => {
  const i = ++id; pending.set(i, { resolve, reject });
  ws.send(JSON.stringify({ id: i, method, params })); });
await send("Runtime.enable"); await send("Page.enable");
await send("Page.navigate", { url: "http://127.0.0.1:8497/selfwrite.html?mode=plain" });
await sleep(9000);
console.log(raw.join("\n---\n") || "(no exceptions captured)");
try { chrome.kill("SIGKILL"); } catch (e) {}
process.exit(0);
