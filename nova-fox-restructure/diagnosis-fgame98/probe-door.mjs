// F-GAME-98 follow-up — controlled probe for the verify.mjs
// telling-door leg. Question: from the exact state the purse
// section leaves (board open, #eco-key focused, key typed), what
// does KeyI do — and what does it do via the player's path
// (Escape blurs the field, B closes the board, then I)?
// Usage: node probe-door.mjs <treeDir>   (serves lite.html)
import { spawn } from "node:child_process";
import { readFileSync } from "node:fs";
import { mkdtempSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { createHash } from "node:crypto";

const TREE = process.argv[2];
const URL = "http://127.0.0.1:9413/lite.html";
const CHROME = "/home/wbic16/.cache/ms-playwright/chromium-1255/chrome-linux64/chrome";
const PORT = 9425;
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

const server = spawn("python3", ["-m", "http.server", "9413", "--bind", "127.0.0.1"], {
  cwd: TREE, stdio: "ignore",
});
await sleep(1200);
const profile = mkdtempSync(join(tmpdir(), "nf98d-"));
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
async function click(x, y) {
  await send("Input.dispatchMouseEvent", { type: "mousePressed", x, y, button: "left", clickCount: 1 });
  await sleep(70);
  await send("Input.dispatchMouseEvent", { type: "mouseReleased", x, y, button: "left", clickCount: 1 });
  await sleep(250);
}
async function key(code, k) {
  await send("Input.dispatchKeyEvent", { type: "keyDown", code, key: k, text: k.length === 1 ? k : undefined });
  await sleep(60);
  await send("Input.dispatchKeyEvent", { type: "keyUp", code, key: k });
  await sleep(120);
}
const S = `(() => ({
  board: document.getElementById("board").style.display,
  ideas: document.getElementById("ideas").style.display,
  splash: document.getElementById("splash").style.display,
  authprompt: document.getElementById("authprompt").style.display,
  active: document.activeElement && document.activeElement.id,
  value: document.getElementById("eco-key").value,
  locked: !!document.pointerLockElement,
}))()`;
async function sample(label) {
  const s = await evalJs(S).catch((e) => ({ err: String(e) }));
  console.log(`  [${label}]`, JSON.stringify(s));
  return s;
}
async function centerOf(id) {
  return evalJs(`(() => { const r = document.getElementById("${id}").getBoundingClientRect(); return { cx: r.x + r.width / 2, cy: r.y + r.height / 2 }; })()`);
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
  console.log("##### PROBE-DOOR tree:", TREE);
  await send("Page.navigate", { url: URL });
  for (let i = 0; i < 60; i++) {
    const st = await evalJs(`(() => ({ ap: (document.getElementById("authprompt") || { style: {} }).style.display }))()`).catch(() => null);
    if (st && st.ap === "block") break;
    await sleep(500);
  }
  await sample("boot (card up?)");
  const dc = await centerOf("btn-auth-dismiss").catch(() => null);
  if (dc) { await click(dc.cx, dc.cy); await sleep(400); }
  const bb = await centerOf("splash-btn");
  await click(bb.cx, bb.cy); await sleep(700);
  await click(640, 300); await sleep(500); // take the helm
  await sample("in play");
  await key("KeyB", "b"); await sleep(500);
  await sample("after B (board)");
  const pu = await centerOf("purse");
  // board already open; close it the script's way is unnecessary —
  // go straight to the purse-path end state: field focused + typed.
  await evalJs(`document.getElementById("eco-key").focus()`);
  for (const ch of "BIM") await key("Key" + ch, ch.toLowerCase());
  await sleep(300);
  await sample("purse-path end state (field focused, BIM typed)");

  console.log("== variant 1: KeyI exactly as the verify leg sends it ==");
  await key("KeyI", "i"); await sleep(500);
  await sample("after KeyI (field focus)");

  console.log("== variant 2: the player's path — Escape, B, then I ==");
  await key("Escape", "Escape"); await sleep(300);
  await sample("after Escape");
  await key("KeyB", "b"); await sleep(500);
  await sample("after B (board should close)");
  await key("KeyI", "i"); await sleep(500);
  await sample("after KeyI (body focus, board closed)");

  ws.close(); chrome.kill(); server.kill();
}
main().catch((e) => { console.error("PROBE FAIL", e); try { chrome.kill(); } catch {} try { server.kill(); } catch {} process.exit(1); });
