// Nova Fox FEATURE AUDIT — live probe 3: loading trail under throttled load + form editor edit.
import { spawn } from "node:child_process";
import { mkdtempSync, readFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { createHash } from "node:crypto";

const CHROME = "/home/wbic16/.cache/ms-playwright/chromium-1255/chrome-linux64/chrome";
const PORT = 9425;
const URL = "https://fox.phext.io/";
let pass = 0, fail = 0;
function check(name, cond, extra = "") {
  if (cond) { pass++; console.log(`  ok  ${name}`); }
  else { fail++; console.log(`FAIL  ${name} ${extra}`); }
}
function note(s) { console.log(`NOTE  ${s}`); }
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const profile = mkdtempSync(join(tmpdir(), "novafox-audit3-"));
const POLICY = "/home/wbic16/nf-ship/policy.txt";
const policySha = createHash("sha256").update(readFileSync(POLICY)).digest("hex");
const chrome = spawn(CHROME, [
  "--headless=new", "--no-sandbox", "--disable-dev-shm-usage",
  "--enable-unsafe-swiftshader", "--use-angle=swiftshader",
  "--autoplay-policy=no-user-gesture-required",
  `--hatch-webgl-allowed-domains-file=${POLICY}`,
  `--hatch-webgl-allowed-domains-sha256=${policySha}`,
  `--remote-debugging-port=${PORT}`, `--user-data-dir=${profile}`,
  "about:blank",
], { stdio: ["ignore", "ignore", "pipe"] });
chrome.stderr.on("data", () => {});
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
  throw new Error("no devtools");
}
let msgId = 0;
const pending = new Map();
let ws;
function send(method, params = {}) {
  return new Promise((resolve, reject) => {
    const id = ++msgId;
    pending.set(id, { resolve, reject });
    ws.send(JSON.stringify({ id, method, params }));
  });
}
async function evalJs(expression) {
  const r = await send("Runtime.evaluate", { expression, returnByValue: true, awaitPromise: true });
  if (r.exceptionDetails) throw new Error("page exception: " + (r.exceptionDetails.exception?.description || r.exceptionDetails.text));
  return r.result.value;
}
async function key(k, code) {
  await send("Input.dispatchKeyEvent", { type: "keyDown", key: k, code: code || "", text: k.length === 1 ? k : "" });
  await send("Input.dispatchKeyEvent", { type: "keyUp", key: k, code: code || "" });
}
async function main() {
  ws = new WebSocket(await wsUrl());
  await new Promise((res, rej) => { ws.onopen = res; ws.onerror = rej; });
  ws.onmessage = (ev) => {
    const m = JSON.parse(ev.data);
    if (m.id && pending.has(m.id)) { pending.get(m.id).resolve(m.result); pending.delete(m.id); }
  };
  await send("Page.enable");
  await send("Runtime.enable");
  await send("Network.enable");
  // stretch the loading window so the trail's 110 ms token cadence is samplable
  await send("Network.emulateNetworkConditions", { offline: false, latency: 150, downloadThroughput: (256 * 1024) / 8, uploadThroughput: (256 * 1024) / 8 });
  await send("Page.navigate", { url: URL });
  const samples = [];
  for (let i = 0; i < 160; i++) {
    try {
      const t = await evalJs(`(() => { const e = document.getElementById('trail-line'); return e ? e.textContent : null; })()`);
      if (t && !samples.includes(t)) samples.push(t);
    } catch (e) {}
    await sleep(100);
  }
  note("trail-line samples (" + samples.length + "): " + samples.slice(0, 8).join(" || "));
  check("loading trail renders word trail during live load", samples.length >= 2, samples.join(" | ").slice(0, 200));
  const joined = samples.join(" ");
  check("trail vocabulary present (flavor phrases)", /reticulating|charging|splines|batteries|fox|realm|scroll/i.test(joined), joined.slice(0, 160));

  await send("Network.emulateNetworkConditions", { offline: false, latency: 0, downloadThroughput: -1, uploadThroughput: -1 });
  let up = false;
  for (let i = 0; i < 60; i++) {
    try { if (await evalJs("typeof window.NOVA_FOX3 !== 'undefined'")) { up = true; break; } } catch (e) {}
    await sleep(400);
  }
  check("game up (probe 3)", up);
  await evalJs("window.NOVA_FOX3.dismissSplash && window.NOVA_FOX3.dismissSplash()").catch(() => {});
  await sleep(600);
  await key("b", "KeyB");
  await sleep(1000);

  // form editor: load an example form into the editor and watch it parse
  const formRes = await evalJs(`(() => {
    const ex = window.NOVA_FOX3.formExamples ? window.NOVA_FOX3.formExamples() : null;
    const ta = document.getElementById('form-text');
    if (!ta) return 'no #form-text';
    const sample = Array.isArray(ex) && ex.length ? (typeof ex[0] === 'string' ? ex[0] : (ex[0].text || JSON.stringify(ex[0]))) : null;
    return JSON.stringify({ hasExamples: !!ex, n: Array.isArray(ex) ? ex.length : 0, sampleHead: sample ? sample.slice(0, 60) : null });
  })()`);
  note("formExamples: " + String(formRes).slice(0, 260));
  const editRes = await evalJs(`(() => {
    const ex = window.NOVA_FOX3.formExamples();
    const first = Array.isArray(ex) ? ex[0] : null;
    const text = typeof first === 'string' ? first : (first && (first.text || first.phext)) || null;
    if (!text) return 'no example text';
    const ta = document.getElementById('form-text');
    ta.focus();
    ta.value = text;
    ta.dispatchEvent(new Event('input', { bubbles: true }));
    ta.dispatchEvent(new Event('change', { bubbles: true }));
    return 'set ' + text.length + ' chars';
  })()`).catch((e) => "ERR " + e.message);
  await sleep(900);
  const after = await evalJs(`(() => {
    const st = document.getElementById('form-status');
    const meter = document.getElementById('form-meter');
    let fs = ''; try { fs = JSON.stringify(window.NOVA_FOX3.formState()).slice(0, 160); } catch (e) {}
    return JSON.stringify({ status: st ? st.textContent.replace(/\\s+/g, ' ').slice(0, 160) : null, meter: meter ? meter.textContent.replace(/\\s+/g, ' ').slice(0, 80) : null, formState: fs });
  })()`);
  note("form edit: " + editRes + " -> " + String(after).slice(0, 400));
  check("form editor accepts + parses an example form (live)", /set \\d+ chars/.test(String(editRes)) && /status|meter|formState/.test(String(after)) && !/error|invalid/i.test(String(after).slice(0, 120)), String(after).slice(0, 200));

  console.log(`\nLIVE PROBE 3: ${pass} passed, ${fail} failed`);
  try { chrome.kill("SIGKILL"); } catch (e) {}
  process.exit(fail ? 2 : 0);
}
main().catch((e) => { console.log("PROBE3 ERROR", e.message); try { chrome.kill("SIGKILL"); } catch (_) {} process.exit(2); });
