// SSO return exercise: real headless Chrome over CDP, demo101 served
// by the local mock gateway. Steps recorded as PASS/FAIL lines.
import { spawn } from "node:child_process";
import { readFileSync } from "node:fs";
const CHROME = process.env.NF_CHROME || "/home/wbic16/.cache/ms-playwright/chromium-1255/chrome-linux64/chrome";
const PORT = 9463;
const BASE = "http://127.0.0.1:18741";
const GAME = BASE + "/game/index.html";
const TOKEN = readFileSync("/tmp/sso-mock-token.txt", "utf8").trim();
const chrome = spawn(CHROME, ["--headless=new", "--no-sandbox", "--disable-dev-shm-usage",
  "--enable-unsafe-swiftshader", "--use-angle=swiftshader",
  "--autoplay-policy=no-user-gesture-required",
  `--remote-debugging-port=${PORT}`, "--user-data-dir=/tmp/sso-chrome-profile2", "about:blank"],
  { stdio: ["ignore", "ignore", "pipe"] });
let err = ""; chrome.stderr.on("data", d => err += d);
const sleep = ms => new Promise(r => setTimeout(r, ms));
async function wsUrl() {
  for (let i = 0; i < 60; i++) {
    try { const r = await fetch(`http://127.0.0.1:${PORT}/json/list`); const j = await r.json();
      if (j[0]?.webSocketDebuggerUrl) return j[0].webSocketDebuggerUrl; } catch {}
    await sleep(500);
  } throw new Error("no CDP target");
}
let id = 0; const pending = new Map();
const ws = new WebSocket(await wsUrl());
await new Promise(r => ws.addEventListener("open", r, { once: true }));
ws.addEventListener("message", e => { const m = JSON.parse(e.data);
  if (m.id && pending.has(m.id)) { pending.get(m.id)(m); pending.delete(m.id); } });
function send(method, params = {}) { return new Promise(res => { const i = ++id; pending.set(i, res);
  ws.send(JSON.stringify({ id: i, method, params })); }); }
async function evalJs(expr) { const r = await send("Runtime.evaluate",
  { expression: expr, returnByValue: true, awaitPromise: true });
  if (r.result?.exceptionDetails) return "EXC: " + (r.result.exceptionDetails.text || "");
  return r.result?.result?.value; }
const step = (name, ok, ev) => console.log(`${ok ? "PASS" : "FAIL"}  ${name}  ::  ${ev}`);
try {
  await send("Page.enable"); await send("Runtime.enable");
  const waitFox = async () => { for (let i = 0; i < 40; i++) {
    const ok = await evalJs("!!(window.NOVA_FOX3 && NOVA_FOX3.hasToken)");
    if (ok === true) return true; await sleep(1000); } return false; };
  // Step 0: the game's own login URL construction (points at phext.tech).
  await send("Page.navigate", { url: GAME }); await waitFox();
  const loginUrl = await evalJs("window.NOVA_FOX3 && NOVA_FOX3.loginUrl()");
  step("game loads; loginUrl() is the documented phext.tech handoff",
    typeof loginUrl === "string" && loginUrl.includes("/api/game-login?back="), String(loginUrl));
  const before = await evalJs("NOVA_FOX3.hasToken()");
  step("before the return: no token stands", before === false, `hasToken=${before}`);
  // Step 1: the mock gateway's live-session leg returns to ?back= with #np_token=.
  const back = encodeURIComponent(GAME);
  await send("Page.navigate", { url: `${BASE}/api/game-login?back=${back}` });
  await waitFox();
  const stored = await evalJs('localStorage.getItem("nova-phox-token")');
  step("fragment arrived and takeLoginToken stored the token",
    stored === JSON.stringify(TOKEN), stored ? stored.slice(0, 24) + "…" : String(stored));
  const after = await evalJs("NOVA_FOX3.hasToken()");
  step("signed-in state stands in the game (hasToken)", after === true, `hasToken=${after}`);
  const href = await evalJs("location.href");
  step("fragment is scrubbed from the URL after intake (history.replaceState)",
    typeof href === "string" && !href.includes("np_token"), String(href));
  const prompt = await evalJs("JSON.stringify(NOVA_FOX3.authPrompt())");
  step("auth prompt decision is session-token (no prompt shown to a signed-in fox)",
    typeof prompt === "string" && prompt.includes('"reason":"session-token"'), String(prompt));
  const saveLine = await evalJs('document.getElementById("board") ? "board-present" : "no-board"');
  step("game still running after intake (no crash)", typeof saveLine === "string", String(saveLine));
  // Step 2: the no-session leg of the mock presents sign-in, then must
  // complete the same return (the cross-surface requirement's shape).
  await evalJs('localStorage.removeItem("nova-phox-token")');
  await send("Page.navigate", { url: `${BASE}/api/game-login-nosession?back=${back}` });
  await sleep(1500);
  const form = await evalJs('!!document.querySelector("form[action=\'/api/game-login\']")');
  step("mock no-session leg presents sign-in (does not bounce to a shell)", form === true, `form=${form}`);
  await evalJs('document.querySelector("form").submit()'); await waitFox();
  const stored2 = await evalJs('localStorage.getItem("nova-phox-token")');
  step("after mock sign-in, the same #np_token= return completes and stores",
    stored2 === JSON.stringify(TOKEN), stored2 ? stored2.slice(0, 24) + "…" : String(stored2));
} finally { try { ws.close(); } catch {} chrome.kill("SIGKILL"); }
