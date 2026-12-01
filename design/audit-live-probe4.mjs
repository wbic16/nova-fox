// Nova Fox FEATURE AUDIT — live probe 4: trailState readback + form editor live edit.
import { spawn } from "node:child_process";
import { mkdtempSync, readFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { createHash } from "node:crypto";
const CHROME = "/home/wbic16/.cache/ms-playwright/chromium-1255/chrome-linux64/chrome";
const PORT = 9426;
const URL = "https://fox.phext.io/";
let pass = 0, fail = 0;
function check(name, cond, extra = "") {
  if (cond) { pass++; console.log(`  ok  ${name}`); }
  else { fail++; console.log(`FAIL  ${name} ${extra}`); }
}
function note(s) { console.log(`NOTE  ${s}`); }
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const profile = mkdtempSync(join(tmpdir(), "novafox-audit4-"));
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
  await send("Page.navigate", { url: URL });
  let up = false;
  for (let i = 0; i < 90; i++) {
    try { if (await evalJs("typeof window.NOVA_FOX3 !== 'undefined'")) { up = true; break; } } catch (e) {}
    await sleep(300);
  }
  check("game up (probe 4)", up);
  await sleep(1500);
  const ts = await evalJs(`(() => { try { return JSON.stringify(window.NOVA_FOX3.trailState()); } catch (e) { return 'ERR ' + e.message; } })()`);
  note("trailState after live load: " + String(ts).slice(0, 400));
  check("trail state shows the trail ran during this live load", /shown|fed|words|taps|count/i.test(String(ts)) && !/ERR/.test(String(ts)), String(ts).slice(0, 200));

  await evalJs("window.NOVA_FOX3.dismissSplash && window.NOVA_FOX3.dismissSplash()").catch(() => {});
  await sleep(500);
  await key("b", "KeyB");
  await sleep(1000);
  const before = await evalJs(`(() => { const ta = document.getElementById('form-text'); const m = document.getElementById('form-meter'); return JSON.stringify({ len: ta ? ta.value.length : -1, meter: m ? m.textContent.replace(/\\s+/g, ' ').trim() : null }); })()`);
  note("form before: " + before);
  const B = JSON.parse(before);
  const edit = await evalJs(`(() => { const ta = document.getElementById('form-text'); if (!ta) return 'no ta'; ta.focus(); ta.value = ta.value + '\\n# audit touch\\n'; ta.dispatchEvent(new Event('input', { bubbles: true })); ta.dispatchEvent(new Event('change', { bubbles: true })); return 'edited'; })()`);
  await sleep(900);
  const after = await evalJs(`(() => { const ta = document.getElementById('form-text'); const m = document.getElementById('form-meter'); const s = document.getElementById('form-status'); return JSON.stringify({ len: ta ? ta.value.length : -1, meter: m ? m.textContent.replace(/\\s+/g, ' ').trim() : null, status: s ? s.textContent.replace(/\\s+/g, ' ').trim().slice(0, 120) : null }); })()`);
  note("form after: " + edit + " -> " + after);
  const A = JSON.parse(after);
  check("form editor live edit re-meters the phext (bytes change)", B.len > 0 && A.len === B.len + 15 && A.meter !== B.meter, `before=${B.len} after=${A.len}`);
  console.log(`\nLIVE PROBE 4: ${pass} passed, ${fail} failed`);
  try { chrome.kill("SIGKILL"); } catch (e) {}
  process.exit(fail ? 2 : 0);
}
main().catch((e) => { console.log("PROBE4 ERROR", e.message); try { chrome.kill("SIGKILL"); } catch (_) {} process.exit(2); });
