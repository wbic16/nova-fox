// Independent verifier rig for demo73 MW-5 (adapted from the demo72
// verifier rig in ~/nf-verify72/rig.mjs — raw CDP, real input events).
import { spawn } from "node:child_process";
import { mkdtempSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";

export const CHROME = process.env.NF_CHROME ||
  "/home/wbic16/.cache/ms-playwright/chromium-1255/chrome-linux64/chrome";
export const URL = process.env.NF_URL || "http://127.0.0.1:8973/index.html";
export const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

export async function boot({ port, width = 1280, height = 800 }) {
  const profile = mkdtempSync(join(tmpdir(), "nfv73-"));
  const args = ["--headless=new", "--no-sandbox", "--disable-dev-shm-usage",
    "--enable-unsafe-swiftshader", "--use-angle=swiftshader",
    "--autoplay-policy=no-user-gesture-required",
    `--remote-debugging-port=${port}`, `--user-data-dir=${profile}`, "about:blank"];
  const chrome = spawn(CHROME, args, { stdio: ["ignore", "ignore", "pipe"] });
  chrome.stderr.on("data", () => {});
  let wsUrl = null;
  for (let i = 0; i < 60 && !wsUrl; i++) {
    try {
      const r = await fetch(`http://127.0.0.1:${port}/json/list`);
      const list = await r.json();
      const page = list.find((t) => t.type === "page");
      if (page) wsUrl = page.webSocketDebuggerUrl;
    } catch (e) {}
    if (!wsUrl) await sleep(200);
  }
  if (!wsUrl) throw new Error("devtools endpoint never came up");
  const ws = new WebSocket(wsUrl);
  await new Promise((res, rej) => { ws.onopen = res; ws.onerror = rej; });
  let msgId = 0; const pending = new Map(); const errors = [];
  ws.onmessage = (ev) => {
    const m = JSON.parse(ev.data);
    if (m.id && pending.has(m.id)) {
      const p = pending.get(m.id); pending.delete(m.id);
      m.error ? p.reject(new Error(m.error.message)) : p.resolve(m.result);
    }
    if (m.method === "Runtime.consoleAPICalled" && m.params.type === "error")
      errors.push(JSON.stringify(m.params.args).slice(0, 200));
    if (m.method === "Runtime.exceptionThrown")
      errors.push("exc: " + (m.params.exceptionDetails?.exception?.description || "").slice(0, 200));
  };
  function send(method, params = {}) {
    return new Promise((resolve, reject) => {
      const id = ++msgId;
      const t = setTimeout(() => { pending.delete(id); reject(new Error("CDP timeout " + method)); }, 30000);
      pending.set(id, { resolve: (v) => { clearTimeout(t); resolve(v); }, reject: (e) => { clearTimeout(t); reject(e); } });
      ws.send(JSON.stringify({ id, method, params }));
    });
  }
  async function evalJs(expr) {
    const r = await send("Runtime.evaluate", { expression: expr, returnByValue: true, awaitPromise: true });
    if (!r || !r.result) throw new Error("no result for: " + expr.slice(0, 80));
    if (r.exceptionDetails) throw new Error("page exception: " + (r.exceptionDetails.exception?.description || r.exceptionDetails.text));
    return r.result.value;
  }
  const VK = { ArrowUp: 38, ArrowDown: 40, ArrowLeft: 37, ArrowRight: 39, Escape: 27, " ": 32 };
  async function keyDown(k, code) {
    await send("Input.dispatchKeyEvent", { type: "keyDown", key: k, code: code || "", text: k.length === 1 ? k : "", windowsVirtualKeyCode: VK[k] || 0 });
  }
  async function keyUp(k, code) {
    await send("Input.dispatchKeyEvent", { type: "keyUp", key: k, code: code || "", windowsVirtualKeyCode: VK[k] || 0 });
  }
  async function key(k, code, holdMs = 90) { await keyDown(k, code); await sleep(holdMs); await keyUp(k, code); await sleep(140); }
  async function mouseClick(x, y) {
    await send("Input.dispatchMouseEvent", { type: "mousePressed", x, y, button: "left", clickCount: 1 });
    await sleep(80);
    await send("Input.dispatchMouseEvent", { type: "mouseReleased", x, y, button: "left", clickCount: 1 });
    await sleep(150);
  }
  async function waitFor(expr, ms, label) {
    const t0 = Date.now();
    while (Date.now() - t0 < ms) { try { if (await evalJs(expr)) return true; } catch (e) {} await sleep(250); }
    console.log("  .. timeout waiting: " + label);
    return false;
  }
  async function navigate(url = URL) {
    await send("Runtime.enable"); await send("Page.enable");
    await send("Emulation.setDeviceMetricsOverride", { width, height, deviceScaleFactor: 1, mobile: false });
    await send("Page.navigate", { url });
  }
  async function waitBoot(ms = 90000) { return waitFor("!!window.NOVA_FOX3", ms, "NOVA_FOX3 boot"); }
  async function screenshot() { const r = await send("Page.captureScreenshot", { format: "png" }); return r.data; }
  async function shotStats(b64, fogHex = null, blob = false) {
    return evalJs(`(async () => {
      const img = new Image();
      await new Promise((res, rej) => { img.onload = res; img.onerror = rej; img.src = "data:image/png;base64,${b64}"; });
      const cv = document.createElement("canvas"); cv.width = img.naturalWidth; cv.height = img.naturalHeight;
      const g = cv.getContext("2d"); g.drawImage(img, 0, 0);
      const d = g.getImageData(0, 0, cv.width, cv.height).data;
      const n = cv.width * cv.height;
      let lumSum = 0, bright = 0;
      const fog = ${fogHex === null ? "null" : fogHex};
      let fogShare = null;
      if (fog !== null) {
        const fr = (fog >> 16) & 255, fg = (fog >> 8) & 255, fb = fog & 255;
        let f = 0;
        for (let i = 0; i < d.length; i += 4) if (Math.abs(d[i]-fr)+Math.abs(d[i+1]-fg)+Math.abs(d[i+2]-fb) <= 24) f++;
        fogShare = f / n;
      }
      for (let i = 0; i < d.length; i += 4) { const l = 0.2126*d[i]+0.7152*d[i+1]+0.0722*d[i+2]; lumSum += l; if (l > 200) bright++; }
      const out = { w: cv.width, h: cv.height, meanLum: +(lumSum/n).toFixed(2), brightShare: +(bright/n).toFixed(4), fogShare };
      if (${blob ? "true" : "false"}) {
        const W = 320, H = Math.max(1, Math.round(cv.height * W / cv.width));
        const c2 = document.createElement("canvas"); c2.width = W; c2.height = H;
        const g2 = c2.getContext("2d"); g2.drawImage(img, 0, 0, W, H);
        const dd = g2.getImageData(0, 0, W, H).data;
        const mask = new Uint8Array(W*H);
        for (let i = 0, j = 0; i < dd.length; i += 4, j++) { const l = 0.2126*dd[i]+0.7152*dd[i+1]+0.0722*dd[i+2]; mask[j] = l > 60 ? 1 : 0; }
        const seen = new Uint8Array(W*H); const blobs = [];
        for (let s = 0; s < W*H; s++) { if (!mask[s] || seen[s]) continue;
          let minx=W, maxx=0, miny=H, maxy=0, cnt=0; const stack=[s]; seen[s]=1;
          while (stack.length) { const p = stack.pop(); const x=p%W, y=(p/W)|0; cnt++;
            if(x<minx)minx=x; if(x>maxx)maxx=x; if(y<miny)miny=y; if(y>maxy)maxy=y;
            if(x>0&&mask[p-1]&&!seen[p-1]){seen[p-1]=1;stack.push(p-1);}
            if(x<W-1&&mask[p+1]&&!seen[p+1]){seen[p+1]=1;stack.push(p+1);}
            if(y>0&&mask[p-W]&&!seen[p-W]){seen[p-W]=1;stack.push(p-W);}
            if(y<H-1&&mask[p+W]&&!seen[p+W]){seen[p+W]=1;stack.push(p+W);} }
          blobs.push({ cnt, w: maxx-minx+1, h: maxy-miny+1, cx: +(((minx+maxx)/2)/W).toFixed(3), cy: +(((miny+maxy)/2)/H).toFixed(3) });
        }
        blobs.sort((a,b)=>b.cnt-a.cnt);
        out.topBlobs = blobs.slice(0,6);
        out.blobsOver200px = blobs.filter(b=>b.cnt>200).length;
      }
      return out;
    })()`);
  }
  function close() { try { chrome.kill(); } catch (e) {} }
  return { evalJs, key, keyDown, keyUp, mouseClick, waitFor, navigate, waitBoot, screenshot, shotStats, close, errors, send };
}

// Ensure WASD via the game's own splash toggle (demo72 caveat), then
// dismiss the splash with a real mouse click on the Begin button.
export async function startPlay(b, log) {
  await b.navigate();
  const booted = await b.waitBoot();
  await sleep(600);
  if ((await b.evalJs("NOVA_FOX3.state.scheme")) !== "WASD") {
    const tb = await b.evalJs(`(() => { const el = document.getElementById('btn-scheme-splash'); if(!el) return null; const r = el.getBoundingClientRect(); return { x: r.left + r.width/2, y: r.top + r.height/2 }; })()`);
    if (tb) { await b.mouseClick(tb.x, tb.y); await sleep(350); }
  }
  const scheme = await b.evalJs("NOVA_FOX3.state.scheme");
  const sb = await b.evalJs(`(() => { const el = document.getElementById('splash-btn'); const r = el.getBoundingClientRect(); return { x: r.left + r.width/2, y: r.top + r.height/2 }; })()`);
  await b.mouseClick(sb.x, sb.y);
  await sleep(800);
  await b.waitFor("NOVA_FOX3.state.onGround", 12000, "grounded at spawn");
  if (log) log("startPlay booted=" + booted + " scheme=" + scheme);
  return { booted, scheme };
}

export const MUSIC = `(() => { const m = NOVA_FOX3.musicState(); const bs = NOVA_FOX3.battleState();
  return { state: m.state, trackId: m.trackId, busGain: m.busGain, duckDb: m.duckDb,
    motif: m.motif ? { destRealm: m.motif.destRealm, rootPc: m.motif.rootPc, gainDb: m.motif.gainDb } : null,
    pendingSwap: m.pendingSwap, realm: NOVA_FOX3.state.realm, transit: NOVA_FOX3.inTransit(),
    battleOn: bs.on, ins: bs.ins, outs: bs.outs }; })()`;

export const POS = `({ x: +NOVA_FOX3.state.pos.x.toFixed(2), y: +NOVA_FOX3.state.pos.y.toFixed(2), z: +NOVA_FOX3.state.pos.z.toFixed(2), realm: NOVA_FOX3.state.realm, hp: NOVA_FOX3.state.hp, onGround: NOVA_FOX3.state.onGround })`;

// My own implementation of the motif root rule (design §2.2 / music
// design rule 1), from the live derived accent — not the game's code.
export function rootPcFromAccent(hex) {
  const r = ((hex >> 16) & 255) / 255, g = ((hex >> 8) & 255) / 255, bl = (hex & 255) / 255;
  const mx = Math.max(r, g, bl), mn = Math.min(r, g, bl), d = mx - mn;
  if (d === 0) return 0;
  const l = (mx + mn) / 2;
  const sat = l > 0.5 ? d / (2 - mx - mn) : d / (mx + mn);
  if (sat < 0.2) return 0;
  let hue;
  if (mx === r) hue = ((g - bl) / d + (g < bl ? 6 : 0)) * 60;
  else if (mx === g) hue = ((bl - r) / d + 2) * 60;
  else hue = ((r - g) / d + 4) * 60;
  return Math.round(hue / 30) % 12;
}

// Establish a rift to dest via the game's own realms panel (M key +
// real click on the [data-portal] row) — the played path.
export async function openRiftViaPanel(b, dest, log) {
  await b.key("m", "KeyM"); await sleep(800);
  const row = await b.evalJs(`(() => { const el = document.querySelector('[data-portal="${dest}"]'); if (!el) return null;
    const r = el.getBoundingClientRect(); return { x: r.left + r.width/2, y: r.top + r.height/2, w: r.width, h: r.height }; })()`);
  if (log) log("panel row " + dest + ": " + JSON.stringify(row));
  if (!row) return false;
  await b.mouseClick(row.x, row.y); await sleep(900);
  const ps = await b.evalJs("NOVA_FOX3.portalState()");
  if (log) log("portalState after panel " + dest + ": " + JSON.stringify(ps));
  return !!(ps && ps.open);
}
