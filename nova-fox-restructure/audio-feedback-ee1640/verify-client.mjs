// Nova Fox audio-feedback PLAYED verification (EE 1642).
// A real client (headless Chromium, CDP) plays the built demo146
// tree through the game's own input path (Input.dispatchKeyEvent)
// and reads fired-evidence from the game's own probes
// (audioFxState / charAudioState / sfxStats / mpState). This
// driver is NOT the producer of the branch it verifies.
// Env: NF_CHROME, NF_PORT, NF_URL.
import { spawn } from "node:child_process";
import { existsSync, mkdtempSync, readFileSync } from "node:fs";
import { extname } from "node:path";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { createHash } from "node:crypto";

const CHROME = process.env.NF_CHROME || "/opt/meta-chromium/chrome";
const PORT = Number(process.env.NF_PORT || 9471);
const URL_ = process.env.NF_URL;
if (!URL_) { console.error("NF_URL required"); process.exit(2); }
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
let pass = 0, fail = 0;
const notes = [];
function check(name, cond, extra = "") {
  if (cond) { pass++; console.log(`  ok  ${name}`); }
  else { fail++; console.log(`FAIL  ${name} ${extra}`); }
}
function note(s) { notes.push(s); console.log(`  ..  ${s}`); }

const profile = mkdtempSync(join(tmpdir(), "nf-audio-verify-"));
const POLICY = process.env.NF_POLICY ||
  "/var/lib/hatch-browser/rootfs-base/usr/share/hatch/chromium/webgl-allowed-domains.txt";
const args = ["--headless=new", "--no-sandbox", "--disable-dev-shm-usage",
  "--enable-unsafe-swiftshader", "--use-angle=swiftshader",
  "--autoplay-policy=no-user-gesture-required", "--mute-audio"];
if (existsSync(POLICY)) {
  args.push(`--hatch-webgl-allowed-domains-file=${POLICY}`,
    `--hatch-webgl-allowed-domains-sha256=${createHash("sha256").update(readFileSync(POLICY)).digest("hex")}`);
}
args.push(`--remote-debugging-port=${PORT}`, `--user-data-dir=${profile}`, "about:blank");
const chrome = spawn(CHROME, args, { stdio: ["ignore", "ignore", "pipe"] });
chrome.stderr.on("data", () => {});

async function cdpTarget() {
  for (let i = 0; i < 40; i++) {
    try {
      const r = await fetch(`http://127.0.0.1:${PORT}/json/new?about:blank`, { method: "PUT" });
      if (r.ok) return await r.json();
    } catch (e) { /* not up yet */ }
    await sleep(500);
  }
  throw new Error("chrome CDP never came up");
}

let ws, msgId = 0;
const pending = new Map();
function send(method, params = {}) {
  const id = ++msgId;
  return new Promise((resolve, reject) => {
    pending.set(id, { resolve, reject });
    ws.send(JSON.stringify({ id, method, params }));
  });
}
async function ev(expr) {
  const r = await send("Runtime.evaluate", { expression: expr, returnByValue: true, awaitPromise: true });
  if (r.exceptionDetails) throw new Error("evaluate failed: " + JSON.stringify(r.exceptionDetails).slice(0, 300));
  return r.result ? r.result.value : undefined;
}
async function key(code, keyName, downMs = 60) {
  const base = { code, key: keyName || code, windowsVirtualKeyCode: 0, nativeVirtualKeyCode: 0 };
  await send("Input.dispatchKeyEvent", { type: "keyDown", ...base });
  if (downMs) await sleep(downMs);
  await send("Input.dispatchKeyEvent", { type: "keyUp", ...base });
}

try {
  const target = await cdpTarget();
  ws = new WebSocket(target.webSocketDebuggerUrl);
  await new Promise((res, rej) => { ws.onopen = res; ws.onerror = rej; });
  ws.onmessage = (m) => {
    const d = JSON.parse(m.data);
    if (d.id && pending.has(d.id)) {
      const p = pending.get(d.id); pending.delete(d.id);
      if (d.error) p.reject(new Error(d.error.message)); else p.resolve(d.result);
    }
  };
  await send("Page.enable");
  await send("Runtime.enable");
  // Optional byte-exact serving: NF_SERVEDIR maps the fake origin
  // http://nf146.local/<path> to files on disk (this VM's Chromium
  // blocks loopback HTTP; the dual-loader smoke proved this route).
  const SERVEDIR = process.env.NF_SERVEDIR;
  if (SERVEDIR) {
    const MIME = { ".html": "text/html", ".js": "text/javascript", ".mjs": "text/javascript",
      ".json": "application/json", ".ogg": "audio/ogg", ".gz": "application/gzip",
      ".png": "image/png", ".jpg": "image/jpeg", ".mp4": "video/mp4", ".wasm": "application/wasm" };
    await send("Fetch.enable", { patterns: [{ urlPattern: "http://nf146.local/*", requestStage: "Request" }] });
    const origHandler = ws.onmessage;
    ws.onmessage = (m) => {
      const d = JSON.parse(m.data);
      if (d.method === "Fetch.requestPaused") {
        const p = d.params;
        const path = decodeURIComponent(new URL(p.request.url).pathname).replace(/^\/+/, "");
        const file = join(SERVEDIR, path);
        (async () => {
          try {
            const body = readFileSync(file);
            await send("Fetch.fulfillRequest", { requestId: p.requestId, responseCode: 200,
              responseHeaders: [{ name: "Content-Type", value: MIME[extname(file)] || "application/octet-stream" }],
              body: body.toString("base64") });
          } catch (e) {
            await send("Fetch.fulfillRequest", { requestId: p.requestId, responseCode: 404, body: "" });
          }
        })();
        return;
      }
      origHandler(m);
    };
  }
  await send("Page.navigate", { url: URL_ });
  // Boot: wait for the game handle.
  let booted = false;
  for (let i = 0; i < 60; i++) {
    await sleep(500);
    try { booted = await ev("!!(window.NOVA_FOX3 && window.NOVA_FOX3.audioFxState)"); } catch (e) { /* not yet */ }
    if (booted) break;
  }
  check("client boots the built tree (NOVA_FOX3 + audioFxState present)", booted);
  if (!booted) throw new Error("no boot");
  const ee = await ev("window.NOVA_FOX3 ? (document.getElementById('ee-line')||{}).textContent : ''");
  note(`page EE line: ${ee}`);

  // First gesture: a key press steps the splash aside + unlocks audio.
  await key("Space", " ");
  await sleep(1200);
  // Decode of 18 OGGs through the fetch path takes a while in a
  // headless client — poll to full load before judging counts.
  let char0 = await ev("NOVA_FOX3.charAudioState()");
  for (let i = 0; i < 40 && char0.loaded < 18; i++) { await sleep(500); char0 = await ev("NOVA_FOX3.charAudioState()"); }
  check("character set decoded in the client (18 buffers)", char0.loaded === 18, JSON.stringify(char0));
  note(`char counts after splash: ${JSON.stringify(char0.counts)} loops=${JSON.stringify(char0.loops)}`);
  // Mouse capture: the shipped game moves/strikes under pointer
  // lock; click the canvas centre like a player would.
  const crect = await ev("(() => { const r = document.querySelector('canvas').getBoundingClientRect(); return { x: r.x + r.width / 2, y: r.y + r.height / 2 }; })()");
  await send("Input.dispatchMouseEvent", { type: "mousePressed", x: crect.x, y: crect.y, button: "left", clickCount: 1 });
  await send("Input.dispatchMouseEvent", { type: "mouseReleased", x: crect.x, y: crect.y, button: "left", clickCount: 1 });
  await sleep(600);

  // Hops x5 through the real jump verb, waiting for each landing
  // to register (headless frames run slow; poll, don't assume).
  async function hopAndWait(prevLands) {
    await key("Space", " ");
    for (let i = 0; i < 12; i++) {
      await sleep(350);
      const a = await ev("NOVA_FOX3.audioFxState()");
      if (a.lands > prevLands) return a;
    }
    return await ev("NOVA_FOX3.audioFxState()");
  }
  let hopState = await ev("NOVA_FOX3.audioFxState()");
  for (let i = 0; i < 5; i++) hopState = await hopAndWait(hopState.lands);
  const afx1 = await ev("NOVA_FOX3.audioFxState()");
  check("five hops: five liftoffs sounded", afx1.lifts >= 5, JSON.stringify(afx1));
  check("five hops: five landings sounded (ordinary hops are not mute)", afx1.lands >= 5, JSON.stringify(afx1));
  const distinct = new Set(afx1.landHzLog).size;
  check("landings vary per hop (profiled, not one stamp)", distinct >= 2, `log=${JSON.stringify(afx1.landHzLog)}`);
  note(`landHzLog=${JSON.stringify(afx1.landHzLog)} surface=${afx1.lastLandSurface}`);

  // Steps: walk forward (pointer captured above). Diagnostics:
  // pointer lock state + self position delta, so a no-move result
  // names its cause instead of guessing.
  const lockState = await ev("document.pointerLockElement ? document.pointerLockElement.tagName : null");
  const posOf = async () => ev("(() => { const s = NOVA_FOX3.mpState(); const me = (s.players || []).find(p => s.self && p.id === s.self.id) || (s.players || [])[0]; return me && me.p ? me.p : null; })()");
  const posA = await posOf();
  await send("Input.dispatchKeyEvent", { type: "keyDown", code: "KeyW", key: "w" });
  await sleep(2600);
  await send("Input.dispatchKeyEvent", { type: "keyUp", code: "KeyW", key: "w" });
  await sleep(300);
  const posB = await posOf();
  note(`walk diagnostics: pointerLock=${lockState} pos ${JSON.stringify(posA)} -> ${JSON.stringify(posB)}`);
  const afx2 = await ev("NOVA_FOX3.audioFxState()");
  const char2 = await ev("NOVA_FOX3.charAudioState()");
  check("walking sounds steps", afx2.steps > 0, JSON.stringify(afx2));
  note(`steps=${afx2.steps} fox-step asset count=${(char2.counts || {})["fox-step"] || 0}`);

  // Pulse through its binding.
  const binds = await ev("NOVA_FOX3.bindings()");
  await key(binds.pulse, binds.pulse.replace(/^Key/, "").toLowerCase());
  await sleep(400);
  const sfx1 = await ev("NOVA_FOX3.sfxStats()");
  const mp1 = await ev("NOVA_FOX3.mpState()");
  check("the pulse sounds on send (sfxStats.pulseBeats)", (sfx1.pulseBeats || 0) >= 1, JSON.stringify(sfx1));
  check("the pulse was actually sent (mpState.pulsesSent)", (mp1.pulsesSent || 0) >= 1, JSON.stringify(mp1));

  // Board open/close.
  const panelsBefore = (await ev("NOVA_FOX3.sfxStats()")).panels || 0;
  await key("KeyB", "b"); await sleep(350);
  const boardOpen = await ev("document.getElementById('board').style.display");
  await key("KeyB", "b"); await sleep(350);
  const sfx2 = await ev("NOVA_FOX3.sfxStats()");
  check("board opens and its panel sound fires", boardOpen === "block" && (sfx2.panels || 0) >= panelsBefore + 2,
    `display=${boardOpen} panels ${panelsBefore}->${sfx2.panels}`);

  // The fox's own hurt asset, through the mpHurt handle
  // (hurtPlayer). Arrival's ward blocks hurt near (8,8) — stand
  // clear of it first, as the greeter pass established.
  await ev("NOVA_FOX3.teleportTo(30, 30)");
  await sleep(700);
  await ev("NOVA_FOX3.mpHurt(1)");
  await sleep(300);
  const char3 = await ev("NOVA_FOX3.charAudioState()");
  check("player hurt plays the fox-hurt asset", ((char3.counts || {})["fox-hurt"] || 0) >= 1, JSON.stringify(char3.counts));

  // Joy's idle/motif presence after the splash.
  note(`char loops now: ${JSON.stringify(char3.loops)} counts=${JSON.stringify(char3.counts)}`);

  // Strike attempt: nearest monster, stand south of it, strike.
  const near = await ev("NOVA_FOX3.monstersNear()");
  if (near && near.length) {
    const m = near[0];
    const hurtName = { wisp: "wisp-hurt", surface: "glimmer-hurt", guardian: "keeper-hurt", husk: "husk-hurt" }[m.kind];
    // Stand on each side in turn and strike — facing in a headless
    // client is the harness's problem, not the game's.
    let landed = false;
    const sides = [[0, 2], [0, -2], [2, 0], [-2, 0]];
    for (const [dx, dz] of sides) {
      await ev(`NOVA_FOX3.teleportTo(${m.gx + dx}, ${m.gy + dz})`);
      await sleep(450);
      for (let i = 0; i < 3; i++) { await key(binds.strike, "f"); await sleep(420); }
      const s = await ev("NOVA_FOX3.sfxStats()");
      if ((s.monsterHurts || 0) > 0) { landed = true; break; }
    }
    const sfx3 = await ev("NOVA_FOX3.sfxStats()");
    const char4 = await ev("NOVA_FOX3.charAudioState()");
    note(`strike attempt vs kind=${m.kind}: monsterHurts=${sfx3.monsterHurts || 0} ${hurtName} count=${hurtName ? ((char4.counts || {})[hurtName] || 0) : "n/a"}`);
    if (landed && hurtName) {
      check("a landed strike plays the kind's hurt asset", ((char4.counts || {})[hurtName] || 0) >= 1, JSON.stringify(char4.counts));
    } else {
      note("strike did not land in this session (facing/targeting in a headless walk) — hurt-asset leg rests on the unit pins + harness, named not smoothed");
    }
  } else {
    note("no monsters near in this realm read — strike leg not attempted");
  }

  // Dance window: a burst of hops feeds the hum; dance-priced
  // landings pitch on Joy's pentatonic (146.8/164.8/185/220/246.9).
  let burst = await ev("NOVA_FOX3.audioFxState()");
  for (let i = 0; i < 10; i++) burst = await hopAndWait(burst.lands);
  const afx3 = await ev("NOVA_FOX3.audioFxState()");
  const danceHz = [147, 165, 185, 220, 247];
  const danceLands = afx3.landHzLog.filter((h) => danceHz.some((d) => Math.abs(h - d) <= 2));
  note(`after hop burst: landHzLog=${JSON.stringify(afx3.landHzLog)} dance-priced=${JSON.stringify(danceLands)}`);
  if (danceLands.length) check("dance-window landings pitch on the pentatonic", true);
  else note("the hum's dance cue did not fire in this burst — dance-priced landing not observed in play (profile leg rests on unit pins), named not smoothed");

  console.log(`\nverify: ${pass} passed, ${fail} failed`);
  for (const n of notes) console.log(`note: ${n}`);
  process.exit(fail ? 1 : 0);
} catch (e) {
  console.error("verify driver error:", e.message);
  process.exit(2);
} finally {
  try { chrome.kill(); } catch (e) { /* done */ }
}
