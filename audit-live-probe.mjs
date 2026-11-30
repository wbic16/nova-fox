// Nova Fox FEATURE AUDIT — live probe against https://fox.phext.io/
// Drives the real input path (CDP keyboard) + the game's own exposed
// handle (window.NOVA_FOX3) for read-only state and refusal-path buys.
// No real key redemption, no gravity shift (shared-world side effects).
import { spawn } from "node:child_process";
import { mkdtempSync, readFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { createHash } from "node:crypto";

const CHROME = "/home/wbic16/.cache/ms-playwright/chromium-1255/chrome-linux64/chrome";
const PORT = 9423;
const URL = "https://fox.phext.io/";

let pass = 0, fail = 0, notes = [];
function check(name, cond, extra = "") {
  if (cond) { pass++; console.log(`  ok  ${name}`); }
  else { fail++; console.log(`FAIL  ${name} ${extra}`); }
}
function note(s) { notes.push(s); console.log(`NOTE  ${s}`); }
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const profile = mkdtempSync(join(tmpdir(), "novafox-audit-"));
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
  throw new Error("devtools endpoint never came up");
}
let msgId = 0;
const pending = new Map();
const consoleErrors = [];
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
    if (m.method === "Runtime.consoleAPICalled" && m.params.type === "error") {
      consoleErrors.push(m.params.args?.map(a => a.value || a.description || "").join(" "));
    }
    if (m.method === "Runtime.exceptionThrown") consoleErrors.push("exception: " + (m.params.exceptionDetails?.exception?.description || ""));
  };
  await send("Page.enable");
  await send("Runtime.enable");
  await send("Page.navigate", { url: URL });

  // wait for the game handle
  let up = false;
  for (let i = 0; i < 90; i++) {
    try { if (await evalJs("typeof window.NOVA_FOX3 !== 'undefined'")) { up = true; break; } } catch (e) {}
    await sleep(500);
  }
  check("live page loads; window.NOVA_FOX3 present", up);
  if (!up) { console.log("chrome errors so far:", consoleErrors); finish(); return; }

  const handleKeys = await evalJs("Object.keys(window.NOVA_FOX3).join(',')");
  note("NOVA_FOX3 keys: " + handleKeys);

  // version stamp visible on the title row
  const titleText = await evalJs(`(() => { const els=[...document.querySelectorAll('body *')].filter(e=>e.children.length===0 && /974/.test(e.textContent||'')); return els.slice(0,3).map(e=>e.id+'|'+e.className+'|'+e.textContent.trim().slice(0,80)).join(' ;; '); })()`);
  check("live title surface shows ship EE 974", /974/.test(titleText || ""), String(titleText));
  note("version element: " + titleText);

  // DOM surfaces
  const dom = await evalJs(`(() => {
    const q = (s) => document.querySelectorAll(s).length;
    const inputs = [...document.querySelectorAll('input')].map(i => i.id + ':' + (i.placeholder||'')).join(',');
    return JSON.stringify({
      rungButtons: q('[data-rung]'),
      formEls: q('[id^="form-"]'),
      inputs,
      bodyHasLeaderboard: /leaderboard/i.test(document.body.innerHTML),
      bodyHasRedeem: /redeem/i.test(document.body.innerHTML),
    });
  })()`);
  const D = JSON.parse(dom);
  note("DOM: " + dom);
  check("ladder shop rung buttons present in live DOM", D.rungButtons > 0, "count=" + D.rungButtons);
  check("form editor elements present in live DOM", D.formEls > 0, "count=" + D.formEls);
  check("leaderboard surface present in live DOM", D.bodyHasLeaderboard);
  check("key-redemption surface present in live DOM", D.bodyHasRedeem || /key/i.test(D.inputs), D.inputs);

  // dismiss intro/logo if present: Enter + click center
  await key("Enter", "Enter");
  await sleep(1200);

  // --- in-game console ---
  await key("`", "Backquote");
  await sleep(600);
  const cons = await evalJs(`(() => { const inp = document.querySelector('#nfconsole-input'); const box = document.querySelector('#nfconsole'); return JSON.stringify({ input: !!inp, visible: box ? getComputedStyle(box).display !== 'none' && box.offsetParent !== null : false }); })()`);
  const C = JSON.parse(cons);
  check("console opens on Backquote (live)", C.input && C.visible, cons);

  async function runCmd(cmd, waitMs = 900) {
    await evalJs(`(() => { const i = document.querySelector('#nfconsole-input'); i.focus(); i.value = ''; return true; })()`);
    await send("Input.insertText", { text: cmd });
    await key("Enter", "Enter");
    await sleep(waitMs);
    return await evalJs(`(() => { const o = document.querySelector('#nfconsole-out'); return o ? o.textContent.slice(-600) : ''; })()`);
  }
  const vOut = await runCmd("version");
  note("console version -> " + vOut.replace(/\n/g, " | ").slice(-300));
  check("console 'version' answers with EE 974 (live)", /974/.test(vOut), vOut.slice(-200));
  const wOut = await runCmd("where");
  note("console where -> " + wOut.replace(/\n/g, " | ").slice(-260));
  check("console 'where' answers (live)", /realm|Nova|Ashfall/i.test(wOut), wOut.slice(-200));
  const pOut = await runCmd("purse");
  note("console purse -> " + pOut.replace(/\n/g, " | ").slice(-260));
  check("console 'purse' answers with flux/credits (live)", /flux/.test(pOut) && /credit/.test(pOut), pOut.slice(-200));
  const gOut = await runCmd("gravity");
  note("console gravity -> " + gOut.replace(/\n/g, " | ").slice(-260));
  check("console 'gravity' reports subspace state (live)", /grav|down|up|shift/i.test(gOut), gOut.slice(-200));

  // portal: the console's own straight-rift probe, walked live
  const rOut = await runCmd("rift-straight", 45000);
  note("console rift-straight -> " + rOut.replace(/\n/g, " | ").slice(-320));
  check("portal probe crosses live (rift-straight)", /cross|Ashfall|PASS/i.test(rOut), rOut.slice(-220));

  await key("`", "Backquote");
  await sleep(400);

  // --- shop refusal paths via the game's own buy entry (no state change) ---
  const buyRed = await evalJs(`(() => { try { const r = window.NOVA_FOX3.ecoBuyRung('dragonward-helm'); return JSON.stringify(r); } catch (e) { return 'ERR ' + e.message; } })()`);
  note("ecoBuyRung(dragonward-helm, red/Beat 2) -> " + buyRed);
  check("red rung buy refused live (Beat 2 lock)", /beat|lock|not yet|christmas|refus|unavail|no/i.test(buyRed) && !/"ok":true/.test(buyRed), buyRed);
  const buyB1 = await evalJs(`(() => { try { const r = window.NOVA_FOX3.ecoBuyRung('keepsake-tune-pip'); return JSON.stringify(r); } catch (e) { return 'ERR ' + e.message; } })()`);
  note("ecoBuyRung(keepsake-tune-pip, Beat 1, 5cr) -> " + buyB1);
  check("Beat 1 rung buy path answers live (bought or funds-refused)", /ok|credit|flux|afford|enough/i.test(buyB1), buyB1);

  // --- Fox Vision negative leg outside the Hall (honest boundary) ---
  const vis = await evalJs(`(() => { const s = window.NOVA_FOX3.state ? window.NOVA_FOX3.state() : null; return JSON.stringify(s).slice(0, 400); })()`).catch(() => "no state()");
  note("NOVA_FOX3.state() -> " + vis);

  check("zero page console errors during live probe", consoleErrors.length === 0, consoleErrors.slice(0, 3).join(" ;; "));
  finish();
}
function finish() {
  console.log(`\nLIVE PROBE: ${pass} passed, ${fail} failed`);
  try { chrome.kill("SIGKILL"); } catch (e) {}
  process.exit(fail ? 2 : 0);
}
main().catch((e) => { console.log("PROBE ERROR", e.message); finish(); });
