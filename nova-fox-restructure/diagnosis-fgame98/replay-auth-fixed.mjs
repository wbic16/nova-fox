// F-GAME-98 FOLLOW-UP — fixed-tree replay of Will's path on the
// Lite build of demo140 (branch ee1626-fgame98-key-dialog + the
// addendum fix). Legs: click INTO the field, type a full key with
// B/I/M in it, click submit, dismiss via the card's own button and
// start via Begin, and (fresh boot) click OUTSIDE the card.
import { spawn } from "node:child_process";
import { readFileSync } from "node:fs";
import { mkdtempSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { createHash } from "node:crypto";

const URL = "http://127.0.0.1:9411/lite.html";
const CHROME = "/home/wbic16/.cache/ms-playwright/chromium-1255/chrome-linux64/chrome";
const PORT = 9424;
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

const server = spawn("python3", ["-m", "http.server", "9411", "--bind", "127.0.0.1"], {
  cwd: "/home/wbic16/nf-wt-fgame98/builds/demo140", stdio: "ignore",
});
await sleep(1200);
const profile = mkdtempSync(join(tmpdir(), "nf98f-"));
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
  for (let i = 0; i < 60; i++) {
    const st = await evalJs(`(() => ({ ap: (document.getElementById("authprompt") || { style: {} }).style.display }))()`).catch(() => null);
    if (st && st.ap === "block") return "shown";
    await sleep(500);
  }
  return "not-shown";
}
async function centerOf(id) {
  return evalJs(`(() => { const el = document.getElementById("${id}"); const r = el.getBoundingClientRect(); return { cx: r.x + r.width / 2, cy: r.y + r.height / 2 }; })()`);
}
const KEYS = [
  ["KeyN", "N"], ["KeyF", "F"], ["KeyG", "G"], ["Minus", "-"],
  ["KeyB", "B"], ["KeyI", "I"], ["KeyM", "M"], ["Minus", "-"],
  ["Digit0", "0"], ["Digit0", "0"], ["Digit0", "0"], ["Digit0", "0"],
];
async function typeKey(code, ch) {
  await send("Input.dispatchKeyEvent", { type: "keyDown", code, key: ch, text: ch });
  await sleep(50);
  await send("Input.dispatchKeyEvent", { type: "keyUp", code, key: ch });
  await sleep(50);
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

  console.log("##### TARGET LITE140-FIXED  " + URL);
  console.log("== A: click INTO #auth-code ==");
  console.log("  boot:", await bootToPrompt());
  await sample("prompt presented");
  let f = await centerOf("auth-code");
  await click(f.cx, f.cy, "#auth-code");
  await sample("after click INTO field");

  console.log("== E: type the full key NFG-BIM-0000 (B, I, M aboard) ==");
  for (const [code, ch] of KEYS) await typeKey(code, ch);
  await sleep(400);
  await sample("after typing full key");

  console.log("== F: click #btn-auth-code (submit) ==");
  const bc = await centerOf("btn-auth-code");
  await click(bc.cx, bc.cy, "#btn-auth-code");
  await sleep(6000);
  await sample("after submit click (+6s for the gateway's answer)");

  console.log("== G: card's own dismiss, then Begin ==");
  await send("Page.navigate", { url: "about:blank" }); await sleep(300);
  console.log("  boot:", await bootToPrompt());
  const dc = await centerOf("btn-auth-dismiss");
  await click(dc.cx, dc.cy, "#btn-auth-dismiss");
  await sleep(400);
  await sample("after card dismiss (splash should remain)");
  const bb = await centerOf("splash-btn");
  await click(bb.cx, bb.cy, "#splash-btn (Begin)");
  await sleep(1200);
  await sample("after Begin (splash should be gone)");

  console.log("== H: fresh boot, click OUTSIDE the card ==");
  await send("Page.navigate", { url: "about:blank" }); await sleep(300);
  console.log("  boot:", await bootToPrompt());
  await sample("prompt presented");
  await click(1150, 720, "bare splash corner (outside card)");
  await sleep(400);
  await sample("after outside click (both should dismiss)");

  ws.close(); chrome.kill();
  server.kill();
}
main().catch((e) => { console.error("REPLAY FAIL", e); try { chrome.kill(); } catch {} try { server.kill(); } catch {} process.exit(1); });
