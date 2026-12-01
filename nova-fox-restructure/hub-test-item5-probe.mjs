// Item #5 TEST (rerouted) — measurement probe. DIAGNOSTIC ONLY: not an
// e2e verdict. Loads a tree's shipped index.html on a scratch port and
// measures the four failure families' mechanics with the game's own
// hooks (NOVA_FOX3), replicating the harness's walks verbatim where a
// leg is replicated. Phases via PROBE_PHASE: A (terrain, current tree),
// B (crossing trace fwd + return, pulse walk + continuous contrast),
// C (strike isolation), D (ceiling determinism in Ashfall).
import { spawn } from "node:child_process";
import { existsSync, mkdtempSync, readFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { createHash } from "node:crypto";

const CHROME = process.env.NF_CHROME || "/opt/meta-chromium/chrome";
const PORT = Number(process.env.NF_PORT || 9471);
const URL = process.env.NF_URL;
if (!URL) { console.error("NF_URL required"); process.exit(2); }
const PHASE = process.env.PROBE_PHASE || "A";
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
setTimeout(() => { console.log("PROBE_WATCHDOG_EXIT"); process.exit(3); }, 1500000);

const profile = mkdtempSync(join(tmpdir(), "novafox3-probe-"));
const POLICY = process.env.NF_POLICY || "";
const chromeArgs = [
  "--headless=new", "--no-sandbox", "--disable-dev-shm-usage",
  "--enable-unsafe-swiftshader", "--use-angle=swiftshader",
  "--autoplay-policy=no-user-gesture-required",
];
if (POLICY && existsSync(POLICY)) {
  chromeArgs.push(
    `--hatch-webgl-allowed-domains-file=${POLICY}`,
    `--hatch-webgl-allowed-domains-sha256=${createHash("sha256").update(readFileSync(POLICY)).digest("hex")}`);
}
chromeArgs.push(`--remote-debugging-port=${PORT}`, `--user-data-dir=${profile}`, "about:blank");
const chrome = spawn(CHROME, chromeArgs, { stdio: ["ignore", "ignore", "pipe"] });
chrome.stderr.on("data", () => {});

async function wsUrl() {
  for (let i = 0; i < 50; i++) {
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
let ws;
function send(method, params = {}) {
  return new Promise((resolve, reject) => {
    const id = ++msgId;
    const timer = setTimeout(() => {
      pending.delete(id);
      reject(new Error(`CDP timeout: ${method} id ${id}`));
    }, 30000);
    pending.set(id, {
      label: method,
      resolve: (v) => { clearTimeout(timer); resolve(v); },
      reject: (e) => { clearTimeout(timer); reject(e); },
    });
    try { ws.send(JSON.stringify({ id, method, params })); }
    catch (e) { clearTimeout(timer); pending.delete(id); reject(e); }
  });
}
async function evalJs(expression) {
  const r = await send("Runtime.evaluate", {
    expression, returnByValue: true, awaitPromise: true,
  });
  if (!r || !r.result) throw new Error("no result for: " + expression.slice(0, 80));
  if (r.exceptionDetails) {
    throw new Error("page exception: " +
      (r.exceptionDetails.exception?.description || r.exceptionDetails.text));
  }
  return r.result.value;
}
async function keyDown(k, code) {
  await send("Input.dispatchKeyEvent", {
    type: "keyDown", key: k, code: code || "", text: k.length === 1 ? k : "",
  });
}
async function keyUp(k, code) {
  await send("Input.dispatchKeyEvent", { type: "keyUp", key: k, code: code || "" });
}
async function key(k, code) {
  await keyDown(k, code);
  await sleep(90);
  await keyUp(k, code);
  await sleep(130);
}
async function waitFor(expr, timeoutMs, label) {
  const t0 = Date.now();
  while (Date.now() - t0 < timeoutMs) {
    if (await evalJs(expr)) return true;
    await sleep(250);
  }
  console.log(`  .. timeout waiting for: ${label}`);
  return false;
}
// --- harness walk helpers, verbatim from demo43 cdp_test3.mjs ---
async function walkThroughRift(ms = 12000) {
  await keyDown("w", "KeyW");
  await sleep(ms);
  await keyUp("w", "KeyW");
}
async function walkUntilRealm(realm, capMs) {
  const t0 = Date.now();
  let lastX = null, lastZ = null, lastMoveT = Date.now(), lastHopT = 0;
  while (Date.now() - t0 < capMs) {
    if (await evalJs(`NOVA_FOX3.state.realm === "${realm}"`)) return true;
    await evalJs(`(() => {
      const r = NOVA_FOX3.state.rift, p = NOVA_FOX3.state.pos;
      if (r) NOVA_FOX3.state.yaw = Math.atan2(-(r.x - p.x), -(r.z - p.z));
      return !!r;
    })()`);
    await keyDown("w", "KeyW");
    await sleep(500);
    await keyUp("w", "KeyW");
    const wp = await evalJs("({ x: NOVA_FOX3.state.pos.x, z: NOVA_FOX3.state.pos.z })");
    if (lastX === null || Math.hypot(wp.x - lastX, wp.z - lastZ) > 0.3) {
      lastX = wp.x; lastZ = wp.z; lastMoveT = Date.now();
    } else if (Date.now() - lastMoveT > 2500 && Date.now() - lastHopT > 3000) {
      lastHopT = Date.now();
      await key(" ", "Space");
    }
  }
  return await evalJs(`NOVA_FOX3.state.realm === "${realm}"`);
}
async function crossToRealm(realm, capMs = 90000) {
  const t0 = Date.now();
  while (Date.now() - t0 < capMs) {
    if (await evalJs(`NOVA_FOX3.state.realm === "${realm}"`)) return true;
    const faced = await evalJs(`(() => {
      const r = NOVA_FOX3.state.rift, p = NOVA_FOX3.state.pos;
      if (!r) return false;
      NOVA_FOX3.state.yaw = Math.atan2(-(r.x - p.x), -(r.z - p.z));
      return true;
    })()`);
    if (!faced) {
      let stood = false;
      for (let i = 0; i < 24 && !stood; i++) {
        await sleep(250);
        stood = await evalJs("!!NOVA_FOX3.state.rift");
      }
      if (!stood) break;
      continue;
    }
    if (await walkUntilRealm(realm, 15000)) return true;
  }
  return await evalJs(`NOVA_FOX3.state.realm === "${realm}"`);
}
async function crossInstrumented(realm, capMs = 240000) {
  const t0 = Date.now();
  let minD = Infinity, atMin = null, crosses0 = null;
  try { crosses0 = await evalJs("NOVA_FOX3.portalState().crosses"); } catch (e) {}
  while (Date.now() - t0 < capMs) {
    if (await evalJs(`NOVA_FOX3.state.realm === "${realm}"`)) break;
    const faced = await evalJs(`(() => {
      const r = NOVA_FOX3.state.rift, p = NOVA_FOX3.state.pos;
      if (!r) return false;
      NOVA_FOX3.state.yaw = Math.atan2(-(r.x - p.x), -(r.z - p.z));
      return true;
    })()`);
    if (!faced) {
      let stood = false;
      for (let i = 0; i < 24 && !stood; i++) {
        await sleep(250);
        stood = await evalJs("!!NOVA_FOX3.state.rift");
      }
      if (!stood) break;
      continue;
    }
    await keyDown("w", "KeyW");
    try {
      const burst0 = Date.now();
      while (Date.now() - burst0 < 15000) {
        const smp = await evalJs(`(() => {
          const r = NOVA_FOX3.state.rift, p = NOVA_FOX3.state.pos;
          return { realm: NOVA_FOX3.state.realm,
            d: r ? Math.hypot(p.x - r.x, p.z - r.z) : -1,
            y: p.y, feetY: r ? r.feetY : null,
            crosses: NOVA_FOX3.portalState().crosses };
        })()`);
        if (smp.d >= 0 && smp.d < minD) { minD = smp.d; atMin = smp; }
        if (smp.realm === realm) break;
        await evalJs(`(() => {
          const r = NOVA_FOX3.state.rift, p = NOVA_FOX3.state.pos;
          if (r) NOVA_FOX3.state.yaw = Math.atan2(-(r.x - p.x), -(r.z - p.z));
          return !!r;
        })()`);
        await sleep(250);
      }
    } finally { await keyUp("w", "KeyW"); }
  }
  const ok = await evalJs(`NOVA_FOX3.state.realm === "${realm}"`);
  return { ok, minD: minD === Infinity ? -1 : +minD.toFixed(2),
    yAtMin: atMin ? +atMin.y.toFixed(1) : null,
    feetYAtMin: atMin && atMin.feetY !== null && atMin.feetY !== undefined
      ? +atMin.feetY.toFixed(1) : null,
    crosses: atMin ? atMin.crosses : null, crosses0 };
}
// --- end verbatim helpers ---
async function portalDetail() {
  try {
    return await evalJs(`(() => {
      const ps = NOVA_FOX3.portalState(), r = NOVA_FOX3.state.rift, p = NOVA_FOX3.state.pos;
      return "portal=" + JSON.stringify(ps) +
        " rift=" + (r ? JSON.stringify({ x: +r.x.toFixed(1), z: +r.z.toFixed(1), feetY: r.feetY, armed: r.armed }) : "null") +
        " fox=" + JSON.stringify({ x: +p.x.toFixed(1), y: +p.y.toFixed(1), z: +p.z.toFixed(1) }) +
        " realm=" + NOVA_FOX3.state.realm + " inTransit=" + NOVA_FOX3.inTransit();
    })()`);
  } catch (e) { return "portalDetail unavailable: " + e.message; }
}

let sampler = null;
function startSampler(tag, mouth, axis) {
  const samples = [];
  const t0 = Date.now();
  let stop = false;
  const loop = (async () => {
    while (!stop) {
      try {
        const s = await evalJs(`(() => {
          const S = NOVA_FOX3, p = S.state.pos, r = S.state.rift;
          return { realm: S.state.realm, x: +p.x.toFixed(2), y: +p.y.toFixed(2), z: +p.z.toFixed(2),
            yaw: +S.state.yaw.toFixed(2), transit: S.inTransit(),
            crosses: S.portalState().crosses,
            armed: r ? r.armed : null, feetY: r ? +r.feetY.toFixed(2) : null,
            tun: (() => { try { const t = S.tunnelsState(); return t.link; } catch (e) { return "?"; } })(),
            ring: r ? { x: +r.x.toFixed(1), z: +r.z.toFixed(1) } : null,
            onGround: S.state.onGround };
        })()`);
        s.t = Date.now() - t0;
        if (mouth) {
          s.along = +(((s.x - (mouth.x + 0.5)) * axis.x) + ((s.z - (mouth.z + 0.5)) * axis.z)).toFixed(2);
          s.lat = +(((s.x - (mouth.x + 0.5)) * axis.z) - ((s.z - (mouth.z + 0.5)) * axis.x)).toFixed(2);
        }
        if (s.ring) s.dist2 = +(((s.x - s.ring.x) ** 2) + ((s.z - s.ring.z) ** 2)).toFixed(2);
        samples.push(s);
      } catch (e) { samples.push({ t: Date.now() - t0, err: String(e).slice(0, 60) }); }
      await sleep(150);
    }
  })();
  sampler = { samples, stop: () => { stop = true; }, done: loop, tag };
  return sampler;
}
function summarizeTrace(tag, smp) {
  const ss = smp.samples.filter((s) => !s.err);
  const transitSamples = ss.filter((s) => s.transit);
  const maxAlong = ss.reduce((m, s) => (s.along !== undefined ? Math.max(m, s.along) : m), -Infinity);
  const discSamples = ss.filter((s) => s.dist2 !== undefined && s.dist2 < 2.43);
  const dyAtDisc = discSamples.map((s) => +(((s.y - 1.01) - (s.feetY ?? NaN))).toFixed(2)).filter((v) => Number.isFinite(v));
  console.log(`TRACE ${tag}: samples=${ss.length} transitSamples=${transitSamples.length}` +
    ` maxAlong=${maxAlong === -Infinity ? "n/a" : maxAlong}` +
    ` dyAtDisc(min/max)=${dyAtDisc.length ? Math.min(...dyAtDisc) + "/" + Math.max(...dyAtDisc) : "never-in-disc"}` +
    ` armedSeen=${JSON.stringify([...new Set(ss.map((s) => s.armed))])}` +
    ` crossesSeen=${JSON.stringify([...new Set(ss.map((s) => s.crosses))])}`);
  // compact trace: print every sample where transit toggles, plus 1-in-6 others
  let lastTransit = null;
  ss.forEach((s, i) => {
    if (s.transit !== lastTransit || i % 6 === 0) {
      console.log(`  [${tag}] t=${s.t} realm=${s.realm} pos=(${s.x},${s.y},${s.z}) yaw=${s.yaw}` +
        ` transit=${s.transit} along=${s.along ?? "-"} lat=${s.lat ?? "-"} dist2=${s.dist2 ?? "-"}` +
        ` feetY=${s.feetY} armed=${s.armed} crosses=${s.crosses} ground=${s.onGround} tun=${s.tun ?? "-"}`);
      lastTransit = s.transit;
    }
  });
}

async function boot(pinScheme) {
  ws = new WebSocket(await wsUrl());
  await new Promise((res, rej) => { ws.onopen = res; ws.onerror = rej; });
  ws.onmessage = (ev) => {
    const m = JSON.parse(ev.data);
    if (m.id && pending.has(m.id)) {
      const p = pending.get(m.id);
      pending.delete(m.id);
      if (m.error) p.reject(new Error(`CDP error from ${p.label}: ` + (m.error.message || "")));
      else p.resolve(m.result);
    }
  };
  await send("Runtime.enable");
  await send("Page.enable");
  await send("Emulation.setDeviceMetricsOverride", {
    width: 1280, height: 800, deviceScaleFactor: 1, mobile: false,
  });
  await send("Page.navigate", { url: URL });
  let booted = false;
  for (let i = 0; i < 80 && !booted; i++) {
    await sleep(250);
    try { booted = await evalJs("!!window.NOVA_FOX3"); } catch (e) {}
  }
  if (!booted) throw new Error("page never booted");
  await sleep(800);
  if (pinScheme) {
    await evalJs("localStorage.setItem('nf.scheme', 'wasd')");
    await send("Page.reload");
    let re = false;
    for (let i = 0; i < 80 && !re; i++) {
      await sleep(250);
      try { re = await evalJs("!!window.NOVA_FOX3"); } catch (e) {}
    }
    if (!re) throw new Error("pinned reboot never returned");
    await sleep(800);
  }
  // The harness's boot ritual: the phext logo panel (splash) is up
  // first and steps aside on the button click; input and the world
  // are not live for play until it is dismissed.
  try {
    await evalJs("document.getElementById('splash-btn').click()");
    await sleep(300);
    console.log(`BOOT splash dismissed: splash=${await evalJs("NOVA_FOX3.state.splash")}`);
  } catch (e) { console.log("BOOT splash click failed: " + e.message); }
  console.log(`BOOT ok realm=${await evalJs("NOVA_FOX3.state.realm")}`);
}

try {
  if (PHASE === "A") {
    await boot(false);
    // Nova slope neighbourhood: surfaceY grid + rise scan (ring 3 ahead, -z)
    const grid = await evalJs(`(() => {
      const out = {};
      for (let x = 4; x <= 16; x++) for (let z = 20; z <= 36; z++)
        out[x + "," + z] = NOVA_FOX3.surfaceY(x, z) - 1;
      return out;
    })()`);
    console.log("SLOPE at harness stance: feetHere(10,29)=" + grid["10,29"] +
      " ringGround(10,26)=" + grid["10,26"] + " rise=" + (grid["10,26"] - grid["10,29"]));
    const hits = [];
    for (let x = 4; x <= 16; x++) for (let z = 23; z <= 36; z++) {
      const rise = grid[`${x},${z - 3}`] - grid[`${x},${z}`];
      if (rise === 3) hits.push({ x, z, feet: grid[`${x},${z}`], ring: grid[`${x},${z - 3}`] });
    }
    console.log("SLOPE rise==+3 stances (-z facing, ring 3 ahead): " + JSON.stringify(hits));
    console.log("SLOPE grid (heightAt): " + JSON.stringify(grid));
  } else if (PHASE === "B") {
    await boot(true);
    // ---- forward leg: standing-door shape, (9,9) Nova, pulse walk ----
    await evalJs("NOVA_FOX3.teleportTo(9, 9)");
    await evalJs("NOVA_FOX3.state.yaw = 0; NOVA_FOX3.state.pitch = 0;");
    await waitFor("NOVA_FOX3.state.onGround", 8000, "grounded fwd");
    await key("1", "Digit1"); await key("4", "Digit4"); await key("9", "Digit9");
    const fwdOpen = await waitFor("NOVA_FOX3.portalState().open", 6000, "fwd link opens");
    const fwdRing = await evalJs("(() => { const r = NOVA_FOX3.state.rift; return r ? { x: r.x, z: r.z, feetY: r.feetY } : null; })()");
    console.log(`FWD open=${fwdOpen} ring=${JSON.stringify(fwdRing)} land=(9.5,9.5)` +
      ` notesPlayed=${await evalJs("NOVA_FOX3.state.notesPlayed")} tunnels=${JSON.stringify(await evalJs("NOVA_FOX3.tunnelsState()"))}`);
    if (!fwdRing) { console.log("FWD tune produced no rift — phase B cannot proceed"); console.log("PROBE PHASE B DONE"); process.exit(0); }
    const fMouth = { x: Math.floor(fwdRing.x), z: Math.floor(fwdRing.z) };
    const fAxis = { x: 0, z: -1 };
    const smpF = startSampler("fwd", fMouth, fAxis);
    const fwdOk = await crossToRealm("ashfall");
    smpF.stop(); await sleep(400);
    console.log(`FWD crossToRealm -> ${fwdOk} realm=${await evalJs("NOVA_FOX3.state.realm")} ` + await portalDetail());
    summarizeTrace("fwd", smpF);
    // ---- Ashfall arrival terrain while we are here ----
    const agrid = await evalJs(`(() => {
      const out = {};
      for (let x = 3; x <= 15; x++) for (let z = 0; z <= 16; z++)
        out[x + "," + z] = NOVA_FOX3.surfaceY(x, z) - 1;
      return out;
    })()`);
    console.log("ASHFALL arrival heightAt grid: " + JSON.stringify(agrid));
    console.log("ASHFALL key cells: (8,8)=" + agrid["8,8"] + " (8,5)=" + agrid["8,5"] +
      " (9,9)=" + agrid["9,9"] + " (9,6)=" + agrid["9,6"]);
    // ---- return leg: keys-home shape, (8,8) Ashfall, pulse walk ----
    const prevLink = await evalJs("NOVA_FOX3.portalState().linkId");
    await evalJs("NOVA_FOX3.teleportTo(120, 120)");
    await sleep(400);
    await evalJs("NOVA_FOX3.teleportTo(8, 8)");
    await evalJs("NOVA_FOX3.state.yaw = 0; NOVA_FOX3.state.pitch = 0;");
    await waitFor("NOVA_FOX3.state.onGround", 8000, "grounded home");
    const folded = await evalJs("!NOVA_FOX3.portalState().open");
    await key("1", "Digit1"); await key("4", "Digit4"); await key("9", "Digit9");
    const homeStood = await waitFor(
      `!!NOVA_FOX3.state.rift && NOVA_FOX3.portalState().linkId !== ${prevLink}`,
      8000, "home tune rift stands");
    const homeRing = await evalJs("(() => { const r = NOVA_FOX3.state.rift; return r ? { x: r.x, z: r.z, feetY: r.feetY, armed: r.armed } : null; })()");
    const stanceY = await evalJs("NOVA_FOX3.state.pos.y");
    console.log(`HOME folded=${folded} stood=${homeStood} ring=${JSON.stringify(homeRing)} stancePosY=${stanceY} prevLink=${prevLink}` +
      ` tunnels=${JSON.stringify(await evalJs("NOVA_FOX3.tunnelsState()"))}`);
    if (!homeRing) { console.log("HOME tune produced no rift — return leg cannot proceed"); console.log("PROBE PHASE B DONE"); process.exit(0); }
    const hMouth = { x: Math.floor(homeRing.x), z: Math.floor(homeRing.z) };
    const hAxis = { x: 0, z: -1 };
    const smpH = startSampler("home-pulse", hMouth, hAxis);
    const homeOk = await crossToRealm("nova");
    smpH.stop(); await sleep(400);
    console.log(`HOME pulse crossToRealm -> ${homeOk} realm=${await evalJs("NOVA_FOX3.state.realm")} ` + await portalDetail());
    summarizeTrace("home-pulse", smpH);
    // ---- return contrast: continuous hold, no re-facing (if still in Ashfall) ----
    if ((await evalJs("NOVA_FOX3.state.realm")) === "ashfall") {
      const linkNow = await evalJs("NOVA_FOX3.portalState().linkId");
      await evalJs("NOVA_FOX3.teleportTo(120, 120)");
      await sleep(400);
      await evalJs("NOVA_FOX3.teleportTo(8, 8)");
      await evalJs("NOVA_FOX3.state.yaw = 0; NOVA_FOX3.state.pitch = 0;");
      await waitFor("NOVA_FOX3.state.onGround", 8000, "grounded home 2");
      await key("1", "Digit1"); await key("4", "Digit4"); await key("9", "Digit9");
      await waitFor(`!!NOVA_FOX3.state.rift && NOVA_FOX3.portalState().linkId !== ${linkNow}`,
        8000, "home tune rift stands 2");
      const ring2 = await evalJs("(() => { const r = NOVA_FOX3.state.rift; return r ? { x: r.x, z: r.z, feetY: r.feetY } : null; })()");
      console.log(`HOME2 ring=${JSON.stringify(ring2)}`);
      const smpC = startSampler("home-cont", { x: Math.floor(ring2.x), z: Math.floor(ring2.z) }, { x: 0, z: -1 });
      // face the ring once, then ONE continuous hold, no re-facing
      await evalJs(`(() => {
        const r = NOVA_FOX3.state.rift, p = NOVA_FOX3.state.pos;
        if (r) NOVA_FOX3.state.yaw = Math.atan2(-(r.x - p.x), -(r.z - p.z));
        return !!r;
      })()`);
      await walkThroughRift(30000);
      const contOk = await evalJs("NOVA_FOX3.state.realm === 'nova'");
      smpC.stop(); await sleep(400);
      console.log(`HOME2 continuous-hold -> realm nova: ${contOk} ` + await portalDetail());
      summarizeTrace("home-cont", smpC);
    }
  } else if (PHASE === "B2") {
    await boot(true);
    const faceRingOnce = async () => evalJs(`(() => {
      const r = NOVA_FOX3.state.rift, p = NOVA_FOX3.state.pos;
      if (!r) return false;
      NOVA_FOX3.state.yaw = Math.atan2(-(r.x - p.x), -(r.z - p.z));
      return true;
    })()`);
    // ---- forward via CONTINUOUS hold (the gesture leg's method) ----
    await evalJs("NOVA_FOX3.teleportTo(9, 9)");
    await evalJs("NOVA_FOX3.state.yaw = 0; NOVA_FOX3.state.pitch = 0;");
    await waitFor("NOVA_FOX3.state.onGround", 8000, "grounded fwd B2");
    await key("1", "Digit1"); await key("4", "Digit4"); await key("9", "Digit9");
    const fOpen = await waitFor("NOVA_FOX3.portalState().open", 6000, "fwd link opens B2");
    const fRing = await evalJs("(() => { const r = NOVA_FOX3.state.rift; return r ? { x: r.x, z: r.z, feetY: r.feetY } : null; })()");
    console.log(`B2 FWD open=${fOpen} ring=${JSON.stringify(fRing)} tunnels=${JSON.stringify(await evalJs("NOVA_FOX3.tunnelsState()"))}`);
    if (!fRing) { console.log("PROBE PHASE B2 DONE"); process.exit(0); }
    const smpF2 = startSampler("fwd-cont", { x: Math.floor(fRing.x), z: Math.floor(fRing.z) }, { x: 0, z: -1 });
    await faceRingOnce();
    await walkThroughRift(45000);
    const fwdContOk = await evalJs("NOVA_FOX3.state.realm === 'ashfall'");
    smpF2.stop(); await sleep(400);
    console.log(`B2 FWD continuous-hold -> ashfall: ${fwdContOk} ` + await portalDetail());
    summarizeTrace("fwd-cont", smpF2);
    if (!fwdContOk) { console.log("PROBE PHASE B2 DONE (forward continuous failed; return legs moot)"); process.exit(0); }
    // ---- return via PULSE (crossToRealm), the in-suite failing method ----
    const prevLink2 = await evalJs("NOVA_FOX3.portalState().linkId");
    await evalJs("NOVA_FOX3.teleportTo(120, 120)");
    await sleep(400);
    await evalJs("NOVA_FOX3.teleportTo(8, 8)");
    await evalJs("NOVA_FOX3.state.yaw = 0; NOVA_FOX3.state.pitch = 0;");
    await waitFor("NOVA_FOX3.state.onGround", 8000, "grounded home B2");
    await key("1", "Digit1"); await key("4", "Digit4"); await key("9", "Digit9");
    const hStood = await waitFor(
      `!!NOVA_FOX3.state.rift && NOVA_FOX3.portalState().linkId !== ${prevLink2}`,
      8000, "home tune rift stands B2");
    const hRing = await evalJs("(() => { const r = NOVA_FOX3.state.rift; return r ? { x: r.x, z: r.z, feetY: r.feetY } : null; })()");
    console.log(`B2 HOME stood=${hStood} ring=${JSON.stringify(hRing)} dest=${await evalJs("NOVA_FOX3.portalState().destRealm")} tunnels=${JSON.stringify(await evalJs("NOVA_FOX3.tunnelsState()"))}`);
    if (!hRing) { console.log("PROBE PHASE B2 DONE"); process.exit(0); }
    const smpH2 = startSampler("home-pulse2", { x: Math.floor(hRing.x), z: Math.floor(hRing.z) }, { x: 0, z: -1 });
    const pulseOk = await crossToRealm("nova", 90000);
    smpH2.stop(); await sleep(400);
    console.log(`B2 HOME pulse crossToRealm -> ${pulseOk} realm=${await evalJs("NOVA_FOX3.state.realm")} ` + await portalDetail());
    summarizeTrace("home-pulse2", smpH2);
    // ---- return retry via CONTINUOUS hold on the SAME standing link ----
    if ((await evalJs("NOVA_FOX3.state.realm")) === "ashfall") {
      const stillOpen = await evalJs("NOVA_FOX3.portalState().open");
      const smpH3 = startSampler("home-cont2", { x: Math.floor(hRing.x), z: Math.floor(hRing.z) }, { x: 0, z: -1 });
      await faceRingOnce();
      await walkThroughRift(45000);
      const contOk2 = await evalJs("NOVA_FOX3.state.realm === 'nova'");
      smpH3.stop(); await sleep(400);
      console.log(`B2 HOME continuous-hold (same link, was open=${stillOpen}) -> nova: ${contOk2} ` + await portalDetail());
      summarizeTrace("home-cont2", smpH3);
    }
    // ---- forward via crossInstrumented (the touch preamble's method) ----
    if ((await evalJs("NOVA_FOX3.state.realm")) === "nova") {
      await evalJs("NOVA_FOX3.teleportTo(120, 120)");
      await sleep(400);
      await evalJs("NOVA_FOX3.teleportTo(9, 9)");
      await evalJs("NOVA_FOX3.state.yaw = 0; NOVA_FOX3.state.pitch = 0;");
      await waitFor("NOVA_FOX3.state.onGround", 8000, "grounded fwd B2 ci");
      const linkBefore = await evalJs("NOVA_FOX3.portalState().linkId");
      await key("1", "Digit1"); await key("4", "Digit4"); await key("9", "Digit9");
      await waitFor(`!!NOVA_FOX3.state.rift && NOVA_FOX3.portalState().linkId !== ${linkBefore}`,
        8000, "ci rift stands");
      const ciRing = await evalJs("(() => { const r = NOVA_FOX3.state.rift; return r ? { x: r.x, z: r.z, feetY: r.feetY } : null; })()");
      console.log(`B2 CI ring=${JSON.stringify(ciRing)} tunnels=${JSON.stringify(await evalJs("NOVA_FOX3.tunnelsState()"))}`);
      if (ciRing) {
        const smpCI = startSampler("fwd-ci", { x: Math.floor(ciRing.x), z: Math.floor(ciRing.z) }, { x: 0, z: -1 });
        const ci = await crossInstrumented("ashfall", 120000);
        const ciOk = await evalJs("NOVA_FOX3.state.realm === 'ashfall'");
        smpCI.stop(); await sleep(400);
        console.log(`B2 FWD crossInstrumented -> ${JSON.stringify(ci)} realm ashfall: ${ciOk} ` + await portalDetail());
        summarizeTrace("fwd-ci", smpCI);
      }
    }
  } else if (PHASE === "B3") {
    await boot(true);
    // forward: continuous hold (proven in B2)
    await evalJs("NOVA_FOX3.teleportTo(9, 9)");
    await evalJs("NOVA_FOX3.state.yaw = 0; NOVA_FOX3.state.pitch = 0;");
    await waitFor("NOVA_FOX3.state.onGround", 8000, "grounded fwd B3");
    await key("1", "Digit1"); await key("4", "Digit4"); await key("9", "Digit9");
    await waitFor("NOVA_FOX3.portalState().open", 6000, "fwd link opens B3");
    await walkThroughRift(45000);
    const fwdOk3 = await evalJs("NOVA_FOX3.state.realm === 'ashfall'");
    console.log(`B3 FWD continuous -> ashfall: ${fwdOk3}`);
    if (!fwdOk3) { console.log("PROBE PHASE B3 DONE"); process.exit(0); }
    // return: fresh tune from the (8,8) stance, then ONE continuous
    // hold on the entry heading (yaw 0, ring dead ahead at -z).
    const prevLink3 = await evalJs("NOVA_FOX3.portalState().linkId");
    await evalJs("NOVA_FOX3.teleportTo(120, 120)");
    await sleep(400);
    await evalJs("NOVA_FOX3.teleportTo(8, 8)");
    await evalJs("NOVA_FOX3.state.yaw = 0; NOVA_FOX3.state.pitch = 0;");
    await waitFor("NOVA_FOX3.state.onGround", 8000, "grounded home B3");
    await key("1", "Digit1"); await key("4", "Digit4"); await key("9", "Digit9");
    const hStood3 = await waitFor(
      `!!NOVA_FOX3.state.rift && NOVA_FOX3.portalState().linkId !== ${prevLink3}`,
      8000, "home tune rift stands B3");
    const hRing3 = await evalJs("(() => { const r = NOVA_FOX3.state.rift; return r ? { x: r.x, z: r.z, feetY: r.feetY } : null; })()");
    console.log(`B3 HOME stood=${hStood3} ring=${JSON.stringify(hRing3)} dest=${await evalJs("NOVA_FOX3.portalState().destRealm")} tunnels=${JSON.stringify(await evalJs("NOVA_FOX3.tunnelsState()"))}`);
    if (!hRing3) { console.log("PROBE PHASE B3 DONE"); process.exit(0); }
    const smpH4 = startSampler("home-cont3", { x: Math.floor(hRing3.x), z: Math.floor(hRing3.z) }, { x: 0, z: -1 });
    // NO re-facing: the stance yaw (0) already faces the ring; hold W.
    await walkThroughRift(45000);
    const homeOk3 = await evalJs("NOVA_FOX3.state.realm === 'nova'");
    smpH4.stop(); await sleep(400);
    console.log(`B3 HOME continuous-hold (entry heading held) -> nova: ${homeOk3} ` + await portalDetail());
    summarizeTrace("home-cont3", smpH4);
  } else if (PHASE === "C") {
    await boot(true);
    const withQuest = process.env.PROBE_QUEST === "1";
    if (withQuest) {
      await evalJs("NOVA_FOX3.state.pos.set(60.5, 5.01, 35.5); NOVA_FOX3.state.vel.set(0,0,0);");
      const q = await waitFor("NOVA_FOX3.sub.questDone", 8000, "quest completion");
      console.log(`STRIKE-ISO quest-first variant: questDone=${q}`);
    }
    await evalJs("NOVA_FOX3.state.pos.set(8.5, 30, 8.5); NOVA_FOX3.state.vel.set(0, 0, 0);");
    await sleep(700);
    console.log("STRIKE-ISO pre: guardian encounter=" +
      await evalJs("NOVA_FOX3.encounterState().guardian"));
    const met = await evalJs(`(() => {
      const g = NOVA_FOX3.sub.monsters.find((m) => m.kind === "guardian");
      if (!g) return false;
      NOVA_FOX3.state.pos.set(g.gx * 2 + 1.5, 5.01, g.gy * 2 + 1.5);
      NOVA_FOX3.state.vel.set(0, 0, 0);
      return { gx: g.gx, gy: g.gy, alive: g.alive, hp: g.hp };
    })()`);
    console.log("STRIKE-ISO meetShadow -> " + JSON.stringify(met));
    const t0 = Date.now();
    let raisedAt = -1;
    while (Date.now() - t0 < 40000) {
      const s = await evalJs(`(() => {
        const S = NOVA_FOX3;
        const g = S.sub.monsters.find((m) => m.kind === "guardian");
        return { enc: S.encounterState(), boss: S.bossState(),
          fox: { x: +S.state.pos.x.toFixed(1), y: +S.state.pos.y.toFixed(1), z: +S.state.pos.z.toFixed(1), realm: S.state.realm },
          gpos: g ? { gx: g.gx, gy: g.gy, alive: g.alive } : null,
          questDone: S.sub.questDone };
      })()`);
      console.log(`  [strike] t=${Date.now() - t0} enc=${JSON.stringify(s.enc)} boss=${JSON.stringify(s.boss)} fox=${JSON.stringify(s.fox)} g=${JSON.stringify(s.gpos)} quest=${s.questDone}`);
      if (s.enc && s.enc.guardian) { raisedAt = Date.now() - t0; break; }
      await sleep(1000);
    }
    console.log(`STRIKE-ISO verdict: encounter raised at ${raisedAt} ms (-1 = never in 40 s), quest variant=${withQuest}`);
  } else if (PHASE === "D") {
    await boot(true);
    // cross to Ashfall by the touch preamble's shape
    await evalJs("NOVA_FOX3.teleportTo(9, 9)");
    await evalJs("NOVA_FOX3.state.yaw = 0; NOVA_FOX3.state.pitch = 0;");
    await waitFor("NOVA_FOX3.state.onGround", 8000, "grounded for the touch crossing");
    await key("1", "Digit1"); await key("4", "Digit4"); await key("9", "Digit9");
    const tc = await crossInstrumented("ashfall", 240000);
    console.log(`CEIL cross to Ashfall: ${JSON.stringify(tc)} realm=${await evalJs("NOVA_FOX3.state.realm")}`);
    await evalJs("NOVA_FOX3.teleportTo(120, 120)");
    await sleep(400);
    const flipAndLand = async (tag) => {
      const before = await evalJs("({ x: NOVA_FOX3.state.pos.x, y: NOVA_FOX3.state.pos.y, z: NOVA_FOX3.state.pos.z, gravDir: NOVA_FOX3.state.gravDir })");
      await evalJs("NOVA_FOX3.flipGravityHere()");
      const flipped = await waitFor("NOVA_FOX3.state.gravDir === -1", 8000, "flip takes");
      let rest = null, last = null, stable = 0;
      const t0 = Date.now();
      while (Date.now() - t0 < 30000) {
        const y = await evalJs("NOVA_FOX3.state.pos.y");
        if (last !== null && Math.abs(y - last) < 0.001) { stable++; if (stable >= 6) { rest = y; break; } }
        else stable = 0;
        last = y;
        await sleep(300);
      }
      const at = await evalJs("({ x: NOVA_FOX3.state.pos.x, z: NOVA_FOX3.state.pos.z, onGround: NOVA_FOX3.state.onGround })");
      console.log(`CEIL ${tag}: from=${JSON.stringify(before)} flipped=${flipped} restY=${rest} at=${JSON.stringify(at)}`);
      return rest;
    };
    const restore = async () => {
      const d = new Date();
      const mm = String(d.getMonth() + 1).padStart(2, "0");
      const dd = String(d.getDate()).padStart(2, "0");
      const today = `${d.getFullYear()}-${mm}-${dd}`;
      await evalJs(`NOVA_FOX3.gravityReadback("grav|ashfall|1|another-fox|${today}|${Date.now() + 60000}")`);
      await waitFor("NOVA_FOX3.state.gravDir === 1", 20000, "gravity restored");
      await waitFor("NOVA_FOX3.state.onGround", 20000, "landed after restore");
    };
    // D1: flip at the (9,9) Ashfall stance, as teleported
    await evalJs("NOVA_FOX3.teleportTo(9, 9)");
    await evalJs("NOVA_FOX3.state.yaw = 0; NOVA_FOX3.state.pitch = 0;");
    await waitFor("NOVA_FOX3.state.onGround", 8000, "grounded D1");
    const d1 = await flipAndLand("D1 stance(9,9)");
    await restore();
    // D2: flip after a 4 s forward stick-walk from (9,9) (touch sequence shape)
    await evalJs("NOVA_FOX3.teleportTo(9, 9)");
    await evalJs("NOVA_FOX3.state.yaw = 0; NOVA_FOX3.state.pitch = 0;");
    await waitFor("NOVA_FOX3.state.onGround", 8000, "grounded D2");
    await keyDown("w", "KeyW"); await sleep(4000); await keyUp("w", "KeyW");
    await waitFor("NOVA_FOX3.state.onGround", 8000, "grounded D2 walk end");
    const d2 = await flipAndLand("D2 post-stick-walk");
    await restore();
    // D3: repeat D2's end position flip for determinism of the residue
    await evalJs("NOVA_FOX3.teleportTo(9, 9)");
    await evalJs("NOVA_FOX3.state.yaw = 0; NOVA_FOX3.state.pitch = 0;");
    await waitFor("NOVA_FOX3.state.onGround", 8000, "grounded D3");
    await keyDown("w", "KeyW"); await sleep(4000); await keyUp("w", "KeyW");
    await waitFor("NOVA_FOX3.state.onGround", 8000, "grounded D3 walk end");
    const d3 = await flipAndLand("D3 post-stick-walk repeat");
    console.log(`CEIL verdict: D1=${d1} D2=${d2} D3=${d3}`);
  }
  console.log(`PROBE PHASE ${PHASE} DONE`);
} catch (e) {
  console.log(`PROBE PHASE ${PHASE} ERROR: ${e.message}`);
} finally {
  try { chrome.kill("SIGKILL"); } catch (e) {}
  process.exit(0);
}
