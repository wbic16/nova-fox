// F-GAME-98 verification replay — demo140 (fixed tree), headless Chromium via CDP.
// Bar: (1) from pointer-locked play, B opens the board, the board itself frees
// the pointer, no Esc menu answers; (2) click INTO #eco-key keeps the dialog
// open + focused; (3) a full realistic key types in, incl. B/I/M; submit
// reaches the gateway answer; (4) the purse click lands on the field;
// (5) the box renders viewport-centered at 1280x800 and 1920x1080.
import { spawn } from "node:child_process";
import { readFileSync, mkdtempSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { createHash } from "node:crypto";

const CHROME = "/home/wbic16/.cache/ms-playwright/chromium-1255/chrome-linux64/chrome";
const PORT = 9401;
const URL = "file:///home/wbic16/nf-wt-fgame98/builds/demo140/index.html";
const OUT = "/home/wbic16/diag-fgame98";
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
let pass = 0, fail = 0;
function check(name, cond, extra = "") {
  if (cond) { pass++; console.log(`  ok  ${name}`); }
  else { fail++; console.log(`FAIL  ${name} ${extra}`); }
}
const profile = mkdtempSync(join(tmpdir(), "nf98v-"));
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
  await sleep(150);
}
async function key(code, ch) {
  await send("Input.dispatchKeyEvent", { type: "keyDown", code, key: ch, windowsVirtualKeyCode: 0 });
  await sleep(50);
  await send("Input.dispatchKeyEvent", { type: "keyUp", code, key: ch, windowsVirtualKeyCode: 0 });
  await sleep(90);
}
function codeFor(ch) {
  if (/[a-zA-Z]/.test(ch)) return "Key" + ch.toUpperCase();
  if (/[0-9]/.test(ch)) return "Digit" + ch;
  return "Minus";
}
async function typeChar(ch) {
  const code = codeFor(ch);
  await send("Input.dispatchKeyEvent", { type: "keyDown", code, key: ch, text: ch, windowsVirtualKeyCode: 0 });
  await sleep(40);
  await send("Input.dispatchKeyEvent", { type: "keyUp", code, key: ch, windowsVirtualKeyCode: 0 });
  await sleep(60);
}
async function shot(name) {
  const r = await send("Page.captureScreenshot", { format: "png" });
  writeFileSync(join(OUT, name), Buffer.from(r.data, "base64"));
}
const S = `(() => ({
  board: document.getElementById("board").style.display,
  ideas: document.getElementById("ideas").style.display,
  realms: document.getElementById("realms").style.display,
  menu: document.getElementById("menu").style.display,
  active: document.activeElement && document.activeElement.id,
  value: document.getElementById("eco-key").value,
  locked: !!document.pointerLockElement,
}))()`;
async function main() {
  ws = new WebSocket(await wsUrl());
  await new Promise((res, rej) => { ws.onopen = res; ws.onerror = rej; });
  ws.onmessage = (m) => {
    const j = JSON.parse(m.data);
    if (j.id && pending.has(j.id)) { pending.get(j.id).resolve(j.result); pending.delete(j.id); }
  };
  await send("Page.enable"); await send("Runtime.enable");
  await send("Emulation.setDeviceMetricsOverride", { width: 1280, height: 800, deviceScaleFactor: 1, mobile: false });
  await send("Page.navigate", { url: URL });
  for (let i = 0; i < 40; i++) {
    const ready = await evalJs(`!!window.__splashDismiss && getComputedStyle(document.getElementById("splash")).display !== "none"`).catch(() => false);
    if (ready) break;
    await sleep(500);
  }
  // F-GAME-98 addendum (EE 1632): the sign-in card sits centered
  // over the splash and covers Begin while it is up — the player's
  // way through is the card's own "play free — dismiss" button.
  // Walk that path; when no card is presented, Begin is direct.
  const apShown = await evalJs(`(() => { const ap = document.getElementById("authprompt"); return !!ap && getComputedStyle(ap).display !== "none"; })()`).catch(() => false);
  if (apShown) {
    const dc = await evalJs(`(() => { const r = document.getElementById("btn-auth-dismiss").getBoundingClientRect(); return { cx: r.x + r.width / 2, cy: r.y + r.height / 2 }; })()`);
    await click(dc.cx, dc.cy);
    await sleep(500);
    console.log("  (sign-in card was up; dismissed via its own button, as a player does)");
  }
  const sb = await evalJs(`(() => { const r = document.getElementById("splash-btn").getBoundingClientRect(); return { cx: r.x + r.width / 2, cy: r.y + r.height / 2 }; })()`);
  await click(sb.cx, sb.cy);
  await sleep(600);

  console.log("== the played path: pointer-locked play -> B -> the board ==");
  await click(640, 300); // canvas: take the helm (pointer lock)
  await sleep(500);
  check("pointer locked in play", await evalJs(`!!document.pointerLockElement`));
  await key("KeyB", "b");
  await sleep(500);
  let s = await evalJs(S);
  check("B opens the board from locked play", s.board === "block", JSON.stringify(s));
  check("the board itself freed the pointer (no Esc needed)", s.locked === false, JSON.stringify(s));
  check("no Esc menu answered the board's unlock", s.menu !== "block", JSON.stringify(s));

  console.log("== geometry: the box centered ==");
  const geo = await evalJs(`(() => { const b = document.getElementById("board"); const br = b.getBoundingClientRect(); return { dx: br.x + br.width / 2 - innerWidth / 2, dy: br.y + br.height / 2 - innerHeight / 2 }; })()`);
  check("board center == viewport center at 1280x800", Math.abs(geo.dx) < 1 && Math.abs(geo.dy) < 1, JSON.stringify(geo));

  console.log("== click INTO the field, type a full realistic key ==");
  await evalJs(`document.getElementById("eco-key").scrollIntoView({ block: "center" })`);
  await sleep(300);
  const kc = await evalJs(`(() => { const kr = document.getElementById("eco-key").getBoundingClientRect(); return { cx: kr.x + kr.width / 2, cy: kr.y + kr.height / 2 }; })()`);
  await click(kc.cx, kc.cy);
  await sleep(300);
  s = await evalJs(S);
  check("click INTO the field leaves the dialog open", s.board === "block", JSON.stringify(s));
  check("the field holds focus after the click", s.active === "eco-key", JSON.stringify(s));
  const KEY = "K7B2-M4IP-9QXZ";
  let diedAt = null;
  for (const ch of KEY) {
    await typeChar(ch);
    s = await evalJs(S);
    if (s.board !== "block" || s.ideas === "block" || s.realms === "block") { diedAt = ch; break; }
  }
  check(`the whole key "${KEY}" types in — B, I, M included — dialog never dies`, diedAt === null, `died at ${diedAt}: ${JSON.stringify(s)}`);
  check("the field holds the full key", s.value === KEY, JSON.stringify(s.value));
  await shot("verify-key-typed.png");
  const rb = await evalJs(`(() => { const r = document.getElementById("btn-redeem").getBoundingClientRect(); return { cx: r.x + r.width / 2, cy: r.y + r.height / 2 }; })()`);
  await click(rb.cx, rb.cy);
  await sleep(1800);
  const note = await evalJs(`document.getElementById("eco-note").textContent`);
  s = await evalJs(S);
  check("submit reaches the gateway answer (eco-note speaks)", /Gumroad|gift key|generator/.test(note), JSON.stringify(note));
  check("the dialog is still open after submit", s.board === "block", JSON.stringify(s));
  console.log("    gateway answer:", JSON.stringify(note));

  console.log("== the purse path: one click lands on the field ==");
  await key("KeyB", "b"); // close (focus is on the redeem button; body routing)
  await sleep(400);
  // focus may sit on a button; B above routed via body? ensure closed:
  if ((await evalJs(S)).board === "block") { await evalJs(`document.activeElement.blur()`); await key("KeyB", "b"); await sleep(400); }
  check("board closed before the purse test", (await evalJs(S)).board !== "block");
  const pu = await evalJs(`(() => { const r = document.getElementById("purse").getBoundingClientRect(); return { cx: r.x + r.width / 2, cy: r.y + r.height / 2 }; })()`);
  await click(pu.cx, pu.cy);
  await sleep(500);
  s = await evalJs(S);
  const vis = await evalJs(`(() => { const b = document.getElementById("board"), k = document.getElementById("eco-key"); const br = b.getBoundingClientRect(), kr = k.getBoundingClientRect(); return kr.y >= br.y && kr.bottom <= br.bottom; })()`);
  check("purse click opens the board", s.board === "block", JSON.stringify(s));
  check("purse click puts the key field in view, no scrolling", vis === true);
  check("purse click focuses the key field", s.active === "eco-key", JSON.stringify(s));
  await shot("verify-purse-path.png");
  for (const ch of "BIM") await typeChar(ch);
  s = await evalJs(S);
  check("typing B/I/M from the purse path: dialog lives, letters land", s.board === "block" && s.value.endsWith("BIM"), JSON.stringify(s));

  console.log("== regression: the telling door's fields still type ==");
  // The purse path leaves the key field focused, and a focused field
  // owns its letters (the F-GAME-98 rule itself): "i" there is text,
  // not the door verb. The player's path hands the key back first —
  // Escape blurs the field (the board stays open), then I is a verb.
  // (EE 1632: this leg previously sent KeyI into the focused field
  // and failed identically on the pristine and fixed trees.)
  await key("Escape", "Escape");
  await sleep(300);
  await key("KeyI", "i");
  await sleep(400);
  const ideasOpen = await evalJs(`document.getElementById("ideas").style.display`);
  check("I still opens the telling door from play", ideasOpen === "block", ideasOpen);
  await evalJs(`document.getElementById("idea-title").scrollIntoView({ block: "center" })`);
  await sleep(250);
  const ic = await evalJs(`(() => { const r = document.getElementById("idea-title").getBoundingClientRect(); return { cx: r.x + r.width / 2, cy: r.y + r.height / 2 }; })()`);
  await click(ic.cx, ic.cy);
  await sleep(250);
  for (const ch of "bib") await typeChar(ch);
  const iv = await evalJs(`document.getElementById("idea-title").value`);
  const io = await evalJs(`document.getElementById("ideas").style.display`);
  check("idea title takes 'bib' whole, door stays open", iv === "bib" && io === "block", `${iv} / ${io}`);

  console.log("== geometry at 1920x1080 ==");
  await send("Emulation.setDeviceMetricsOverride", { width: 1920, height: 1080, deviceScaleFactor: 1, mobile: false });
  await sleep(400);
  const geo2 = await evalJs(`(() => { const b = document.getElementById("board"); const br = b.getBoundingClientRect(); return { dx: br.x + br.width / 2 - innerWidth / 2, dy: br.y + br.height / 2 - innerHeight / 2, d: b.style.display }; })()`);
  check("board center == viewport center at 1920x1080", Math.abs(geo2.dx) < 1 && Math.abs(geo2.dy) < 1, JSON.stringify(geo2));

  console.log(`\n${pass} passed, ${fail} failed`);
  ws.close(); chrome.kill();
  process.exit(fail ? 1 : 0);
}
main().catch((e) => { console.error("VERIFY FAIL", e); try { chrome.kill(); } catch {} process.exit(1); });
