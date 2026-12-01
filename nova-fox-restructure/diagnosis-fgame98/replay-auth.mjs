// F-GAME-98 FOLLOW-UP — the auth prompt (#authprompt / #auth-code):
// Will's click-first path at the splash. Boot untouched, wait for the
// prompt to present, then (A) click INTO the code field, (B) click the
// prompt's body text, (C) focus the field and type one character.
// Samples after each: does the dialog survive the click?
import { spawn } from "node:child_process";
import { readFileSync } from "node:fs";
import { mkdtempSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { createHash } from "node:crypto";

const TARGET = process.argv[2] || "LIVE";
const URLS = {
  LIVE: "https://fox.phext.io/",
  MONO135: "file:///home/wbic16/nf-ship-ee1621/builds/demo135/index.html",
  LITE140: "http://127.0.0.1:9411/lite.html",
};
const URL = URLS[TARGET];
const CHROME = "/home/wbic16/.cache/ms-playwright/chromium-1255/chrome-linux64/chrome";
const PORT = 9423;
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

let server = null;
if (TARGET === "LITE140") {
  server = spawn("python3", ["-m", "http.server", "9411", "--bind", "127.0.0.1"], {
    cwd: "/home/wbic16/nf-wt-fgame98/builds/demo140", stdio: "ignore",
  });
  await sleep(1200);
}
const profile = mkdtempSync(join(tmpdir(), "nf98a-"));
const POLICY = "/home/wbic16/nf-everything/dummy-policy.txt";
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

let ws, seq = 0; const pending = new Map();
async function wsUrl() {
  for (let i = 0; i < 120; i++) {
    try {
      const r = await fetch(`http://127.0.0.1:${PORT}/json/list`);
      const j = await r.json();
      const p = j.find((t) => t.type === "page");
      if (p) return p.webSocketDebuggerUrl;
    } catch (e) {}
    await sleep(300);
  }
  throw new Error("no page target");
}
function send(method, params = {}) {
  const id = ++seq;
  ws.send(JSON.stringify({ id, method, params }));
  return new Promise((res) => pending.set(id, { resolve: res }));
}
async function evalJs(expr) {
  const r = await send("Runtime.evaluate", { expression: expr, returnByValue: true, awaitPromise: true });
  if (r.exceptionDetails) throw new Error("page exception: " + (r.exceptionDetails.exception?.description || r.exceptionDetails.text));
  return r.result.value;
}
async function click(x, y, label) {
  const hit = await evalJs(`(() => { const el = document.elementFromPoint(${x}, ${y}); if (!el) return "none"; let s = el.id || el.tagName; let p = el; const chain = []; while (p && chain.length < 4) { chain.push(p.id || p.tagName); p = p.parentElement; } return s + " chain=" + chain.join("<"); })()`).catch(() => "?");
  console.log(`  click ${label} @${Math.round(x)},${Math.round(y)} -> ${hit}`);
  await send("Input.dispatchMouseEvent", { type: "mousePressed", x, y, button: "left", clickCount: 1 });
  await sleep(70);
  await send("Input.dispatchMouseEvent", { type: "mouseReleased", x, y, button: "left", clickCount: 1 });
  await sleep(250);
}
const SAMPLE = `(() => {
  const g = (id) => { const el = document.getElementById(id); return el ? getComputedStyle(el).display : "absent"; };
  const ap = document.getElementById("authprompt");
  const r = ap ? ap.getBoundingClientRect() : null;
  return {
    authprompt: g("authprompt"), splash: g("splash"),
    apRect: r ? { x: Math.round(r.x), y: Math.round(r.y), w: Math.round(r.width), h: Math.round(r.height), dx: Math.round(r.x + r.width / 2 - innerWidth / 2), dy: Math.round(r.y + r.height / 2 - innerHeight / 2) } : null,
    active: document.activeElement ? (document.activeElement.id || document.activeElement.tagName) : "?",
    codeValue: (document.getElementById("auth-code") || {}).value,
    authNote: (document.getElementById("auth-note") || {}).textContent,
  };
})()`;
async function sample(label) {
  const s = await evalJs(SAMPLE).catch((e) => ({ err: String(e) }));
  console.log(`  [${label}]`, JSON.stringify(s));
  return s;
}
async function bootToPrompt() {
  await send("Page.navigate", { url: URL });
  // wait for the game splash, then for the prompt to present itself
  for (let i = 0; i < 60; i++) {
    const st = await evalJs(`(() => ({ splashHook: !!window.__splashDismiss, ap: (document.getElementById("authprompt") || { style: {} }).style.display }))()`).catch(() => null);
    if (st && st.ap === "block") return "shown";
    await sleep(500);
  }
  // the game's own test hook, if the natural probe did not present it
  const hook = await evalJs(`(() => { const h = window.__nfHooks || window.__nf || null; return h ? Object.keys(h).join(",") : "none"; })()`).catch(() => "err");
  console.log("  prompt did not present naturally in 30s; hooks:", hook);
  return "not-shown";
}
async function fieldRect() {
  return evalJs(`(() => { const k = document.getElementById("auth-code"); const r = k.getBoundingClientRect(); return { cx: r.x + r.width / 2, cy: r.y + r.height / 2 }; })()`);
}
async function main() {
  ws = new WebSocket(await wsUrl());
  await new Promise((res, rej) => { ws.onopen = res; ws.onerror = rej; });
  ws.onmessage = (m) => {
    const j = JSON.parse(m.data);
    if (j.id && pending.has(j.id)) { pending.get(j.id).resolve(j.result); pending.delete(j.id); }
  };
  await send("Page.enable"); await send("Runtime.enable");
  await send("Emulation.setDeviceMetricsOverride", { width: 1280, height: 800, deviceScaleFactor: 1, mobile: false });

  console.log(`##### TARGET ${TARGET}  ${URL}`);

  console.log("== A: click INTO #auth-code ==");
  console.log("  boot:", await bootToPrompt());
  await sample("prompt presented");
  let f = await fieldRect();
  await click(f.cx, f.cy, "#auth-code");
  await sample("after click INTO field");

  console.log("== B: click the prompt's body text ==");
  await send("Page.navigate", { url: "about:blank" }); await sleep(300);
  console.log("  boot:", await bootToPrompt());
  await sample("prompt presented");
  const bodyPt = await evalJs(`(() => { const ap = document.getElementById("authprompt"); const r = ap.getBoundingClientRect(); return { cx: r.x + r.width / 2, cy: r.y + 30 }; })()`);
  await click(bodyPt.cx, bodyPt.cy, "prompt body (title)");
  await sample("after body click");

  console.log("== C: focus field (assist), type one char 'N', then a full gift key ==");
  await send("Page.navigate", { url: "about:blank" }); await sleep(300);
  console.log("  boot:", await bootToPrompt());
  await evalJs(`document.getElementById("auth-code").focus()`);
  await sleep(200);
  await sample("field focused (assist)");
  await send("Input.dispatchKeyEvent", { type: "keyDown", code: "KeyN", key: "n", text: "n", windowsVirtualKeyCode: 78 });
  await sleep(60);
  await send("Input.dispatchKeyEvent", { type: "keyUp", code: "KeyN", key: "n", windowsVirtualKeyCode: 78 });
  await sleep(300);
  await sample("after typing 'n'");

  console.log("== D: click #btn-auth-code (submit) directly ==");
  await send("Page.navigate", { url: "about:blank" }); await sleep(300);
  console.log("  boot:", await bootToPrompt());
  const bc = await evalJs(`(() => { const b = document.getElementById("btn-auth-code"); const r = b.getBoundingClientRect(); return { cx: r.x + r.width / 2, cy: r.y + r.height / 2 }; })()`);
  await click(bc.cx, bc.cy, "#btn-auth-code");
  await sleep(600);
  await sample("after submit click");

  ws.close(); chrome.kill();
  if (server) server.kill();
}
main().catch((e) => { console.error("REPLAY FAIL", e); try { chrome.kill(); } catch {} try { server && server.kill(); } catch {} process.exit(1); });
