// Nova Fox FEATURE AUDIT — live probe 2: board, shop buttons, forms, vision, trail.
import { spawn } from "node:child_process";
import { mkdtempSync, readFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { createHash } from "node:crypto";

const CHROME = "/home/wbic16/.cache/ms-playwright/chromium-1255/chrome-linux64/chrome";
const PORT = 9424;
const URL = "https://fox.phext.io/";
let pass = 0, fail = 0;
function check(name, cond, extra = "") {
  if (cond) { pass++; console.log(`  ok  ${name}`); }
  else { fail++; console.log(`FAIL  ${name} ${extra}`); }
}
function note(s) { console.log(`NOTE  ${s}`); }
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const profile = mkdtempSync(join(tmpdir(), "novafox-audit2-"));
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
    if (m.method === "Runtime.consoleAPICalled" && m.params.type === "error") consoleErrors.push("console.error");
    if (m.method === "Runtime.exceptionThrown") consoleErrors.push("exception");
  };
  await send("Page.enable");
  await send("Runtime.enable");
  await send("Page.navigate", { url: URL });

  // sample the loading trail while the page loads
  let trailSamples = [];
  for (let i = 0; i < 40; i++) {
    try {
      const t = await evalJs(`(() => { const els = [...document.querySelectorAll('body *')].filter(e => e.children.length === 0 && e.textContent && e.textContent.length > 3 && e.textContent.length < 120); return els.map(e => e.textContent.trim()).filter(x => /reticulating|charging|splines|batteries|subspace|loading/i.test(x)).join(' ;; '); })()`);
      if (t && !trailSamples.includes(t)) trailSamples.push(t);
      const ts = await evalJs(`(() => { try { return JSON.stringify(window.NOVA_FOX3.trailState()); } catch (e) { return ''; } })()`);
      if (ts && !trailSamples.includes(ts)) trailSamples.push("trailState: " + ts);
    } catch (e) {}
    await sleep(250);
  }
  note("trail samples: " + trailSamples.slice(0, 6).join(" || "));
  check("loading trail active during live load", trailSamples.length > 0);

  let up = false;
  for (let i = 0; i < 40; i++) {
    try { if (await evalJs("typeof window.NOVA_FOX3 !== 'undefined'")) { up = true; break; } } catch (e) {}
    await sleep(400);
  }
  check("game up (probe 2)", up);
  await evalJs("window.NOVA_FOX3.dismissSplash && window.NOVA_FOX3.dismissSplash()").catch(() => {});
  await sleep(800);

  // gravity reads via the handle (no shift — shared world)
  const grav = await evalJs(`(() => { try { return JSON.stringify({ state: window.NOVA_FOX3.gravityState(), readback: window.NOVA_FOX3.gravityReadback() }); } catch (e) { return 'ERR ' + e.message; } })()`);
  note("gravityState/readback: " + String(grav).slice(0, 300));

  // Fox Vision: toggle attempt at spawn (outside the Hall — must NOT take hold)
  const visBefore = await evalJs(`(() => { try { return JSON.stringify(window.NOVA_FOX3.foxVisionState()); } catch (e) { return 'ERR'; } })()`);
  await key("n", "KeyN");
  await sleep(500);
  const visAfter = await evalJs(`(() => { try { return JSON.stringify(window.NOVA_FOX3.foxVisionState()); } catch (e) { return 'ERR'; } })()`);
  note("foxVisionState before: " + String(visBefore).slice(0, 200));
  note("foxVisionState after N at spawn: " + String(visAfter).slice(0, 200));
  check("Fox Vision does not take hold outside the Hall (live negative leg)", /false|off|inactive/i.test(String(visAfter)), String(visAfter).slice(0, 160));

  // --- the board (B) ---
  await key("b", "KeyB");
  await sleep(1200);
  const board = await evalJs(`(() => {
    const g = (id) => { const e = document.getElementById(id); return e ? e.textContent.replace(/\\s+/g, ' ').trim() : null; };
    const b = document.getElementById('board');
    return JSON.stringify({
      display: b ? b.style.display : null,
      alltime: (g('board-alltime') || '').slice(0, 220),
      note: (g('board-note') || '').slice(0, 160),
      shopHas: (g('board-shop') || '').slice(0, 200),
      rungButtons: document.querySelectorAll('#board-shop [data-rung]').length,
      purchases: (g('board-purchases') || '').slice(0, 120),
    });
  })()`);
  const B = JSON.parse(board);
  note("board: " + board.slice(0, 700));
  check("board opens on B (live)", B.display === "block", board.slice(0, 120));
  check("leaderboard renders on the board (live)", /you|standing|purchase|#/i.test(B.alltime || ""), B.alltime);
  check("ladder shop renders Beat 1 + Beat 2 shelves (live)", /Keepsake Tune Pip/.test(B.shopHas) && /Dragonward/.test(B.shopHas), B.shopHas);
  check("shop rung buttons rendered (live)", B.rungButtons > 0, "count=" + B.rungButtons);

  // click the cheapest Beat 1 rung button — fresh purse: expect the funds refusal in the panel
  const clickRes = await evalJs(`(() => {
    const btns = [...document.querySelectorAll('#board-shop [data-rung]')];
    const pip = btns.find(b => b.dataset.rung === 'keepsake-tune-pip') || btns[0];
    if (!pip) return 'no button';
    pip.click();
    return 'clicked ' + pip.dataset.rung;
  })()`);
  await sleep(700);
  const shopAfter = await evalJs(`(() => { const s = document.getElementById('board-shop'); const n = document.getElementById('board-note'); return ((s ? s.textContent : '') + ' || ' + (n ? n.textContent : '')).replace(/\\s+/g, ' ').slice(0, 400); })()`);
  note("shop click: " + clickRes + " -> " + shopAfter.slice(0, 300));
  check("shop button click answers in the panel (live)", /credit|flux|afford|enough|not|need/i.test(shopAfter), shopAfter.slice(0, 160));

  // form editor surface on the board
  const form = await evalJs(`(() => {
    const els = [...document.querySelectorAll('[id^="form-"]')].map(e => e.id + ':' + (e.offsetParent !== null || getComputedStyle(e).position === 'fixed'));
    let st = ''; try { st = JSON.stringify(window.NOVA_FOX3.formState()).slice(0, 200); } catch (e) { st = 'ERR ' + e.message; }
    return JSON.stringify({ els: els.slice(0, 14), formState: st });
  })()`);
  note("form surface: " + form.slice(0, 500));
  const F = JSON.parse(form);
  check("form editor surface present on the board (live)", F.els.length > 0 && /form/i.test(F.formState) || F.els.length >= 6, form.slice(0, 160));

  check("zero page errors (probe 2)", consoleErrors.length === 0, consoleErrors.slice(0, 3).join(","));
  console.log(`\nLIVE PROBE 2: ${pass} passed, ${fail} failed`);
  try { chrome.kill("SIGKILL"); } catch (e) {}
  process.exit(fail ? 2 : 0);
}
main().catch((e) => { console.log("PROBE2 ERROR", e.message); try { chrome.kill("SIGKILL"); } catch (_) {} process.exit(2); });
