// Nova Fox — focused standing-door probe (producer evidence, EE 1642).
// Implements RESULT.md (door-diagnosis-ee1641) section 5 verification:
// reuses the harness's own boot/stub setup pattern (probe-1034 pattern),
// executes ONLY the standing-door section's outbound + return legs.
// Modes (NF_PROBE_MODE):
//   control — against the PRE-FIX tree (demo146): after the outbound
//     crossing, snap (expect forward*ring dot > 0.999, the F52 arrival
//     facing), apply the OLD line `state.yaw += Math.PI`, snap again
//     (expect dot < -0.999), hold W 10 s sampling distance-to-ring
//     (expect strictly increasing). The falsifiable reproduction.
//   fixed — against the FIXED tree (demo147): face-the-ring absolute
//     aim (the exact payload the fixed harness line evaluates), then
//     walkThroughRift("nova"); assert realm nova, crosses === 2,
//     same linkId; log the return-walk duration.
import { spawn } from "node:child_process";
import { existsSync, mkdtempSync, readFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { dirname, join } from "node:path";
import { fileURLToPath, pathToFileURL } from "node:url";
import { createHash } from "node:crypto";

const MODE = process.env.NF_PROBE_MODE || "fixed";
const CHROME = process.env.NF_CHROME || "/opt/meta-chromium/chrome";
const PORT = Number(process.env.NF_PORT || 9471);
const URL = process.env.NF_URL || pathToFileURL(join(dirname(fileURLToPath(import.meta.url)), "index.html")).href;

let pass = 0, fail = 0;
function check(name, cond, extra = "") {
  if (cond) { pass++; console.log(`  ok  ${name}`); }
  else { fail++; console.log(`FAIL  ${name} ${extra}`); }
}
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const profile = mkdtempSync(join(tmpdir(), "novafox-door-probe-"));
const POLICY = process.env.NF_POLICY ||
  "/var/lib/hatch-browser/rootfs-base/usr/share/hatch/chromium/webgl-allowed-domains.txt";
const policyExists = existsSync(POLICY);
const policySha = policyExists
  ? createHash("sha256").update(readFileSync(POLICY)).digest("hex") : null;
const chromeArgs = [
  "--headless=new", "--no-sandbox", "--disable-dev-shm-usage",
  "--enable-unsafe-swiftshader", "--use-angle=swiftshader",
  "--autoplay-policy=no-user-gesture-required",
];
if (policyExists) {
  chromeArgs.push(
    `--hatch-webgl-allowed-domains-file=${POLICY}`,
    `--hatch-webgl-allowed-domains-sha256=${policySha}`);
}
chromeArgs.push(`--remote-debugging-port=${PORT}`, `--user-data-dir=${profile}`, "about:blank");
const chrome = spawn(CHROME, chromeArgs, { stdio: ["ignore", "ignore", "pipe"] });
let chromeErr = "";
chrome.stderr.on("data", (d) => { chromeErr += d; });

async function wsUrl() {
  for (let i = 0; i < 50; i++) {
    try {
      const r = await fetch(`http://127.0.0.1:${PORT}/json/list`);
      const list = await r.json();
      const page = list.find((t) => t.type === "page");
      if (page) return page.webSocketDebuggerUrl;
    } catch (e) { /* not up yet */ }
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
    const timer = setTimeout(() => {
      pending.delete(id);
      reject(new Error(`CDP timeout: no response to ${method} (id ${id}) within 30s`));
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
  if (!r || !r.result) throw new Error("page evaluate returned no result for: " + expression.slice(0, 80));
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
  await keyDown(k, code); await sleep(90); await keyUp(k, code); await sleep(130);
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
// The harness's own helper, verbatim (cdp_test3.mjs:150).
async function walkThroughRift(targetRealm) {
  await keyDown("w", "KeyW");
  const crossed = await waitFor(
    `NOVA_FOX3.state.realm === '${targetRealm}'`, 60000,
    `walk through rift to ${targetRealm}`);
  await keyUp("w", "KeyW");
  return crossed;
}
// State snap in the diagnosis section 5 shape, plus the fox's
// forward dot ring direction and distance-to-ring.
async function snap(tag) {
  const s = await evalJs(`(() => { const st = NOVA_FOX3.state; const ps = NOVA_FOX3.portalState();
    const r = st.rift, p = st.pos;
    let dot = null, dist = null;
    if (r) { const dx = r.x - p.x, dz = r.z - p.z; const L = Math.hypot(dx, dz);
      const fx = -Math.sin(st.yaw), fz = -Math.cos(st.yaw);
      if (L > 0) { dot = +(((fx * dx) + (fz * dz)) / L).toFixed(4); dist = +L.toFixed(3); } }
    return { realm: st.realm,
      pos: { x: +p.x.toFixed(2), y: +p.y.toFixed(2), z: +p.z.toFixed(2) },
      yaw: +st.yaw.toFixed(4),
      rift: r ? { x: +r.x.toFixed(2), z: +r.z.toFixed(2), end: r.end } : null,
      transit: !!st.transit, linkId: ps.linkId, crosses: ps.crosses,
      dead: !!st.dead, hp: (typeof st.hp === "number") ? st.hp : null,
      dot, distToRing: dist }; })()`);
  console.log(`SNAP ${tag}: ${JSON.stringify(s)}`);
  return s;
}

console.log(`PROBE mode=${MODE} url=${URL} port=${PORT}`);
try {
  ws = new WebSocket(await wsUrl());
  await new Promise((res, rej) => { ws.onopen = res; ws.onerror = rej; });
  ws.onclose = () => {
    for (const p of pending.values()) {
      p.reject(new Error(`CDP connection closed while waiting for ${p.label}`));
    }
    pending.clear();
  };
  ws.onmessage = (ev) => {
    const m = JSON.parse(ev.data);
    if (m.id && pending.has(m.id)) {
      const p = pending.get(m.id);
      pending.delete(m.id);
      if (m.error) {
        p.reject(new Error(`CDP error from ${p.label}: ` + (m.error.message || JSON.stringify(m.error))));
      } else {
        p.resolve(m.result);
      }
    } else if (m.method === "Runtime.consoleAPICalled" && m.params.type === "error") {
      consoleErrors.push(JSON.stringify(m.params.args));
    } else if (m.method === "Runtime.exceptionThrown") {
      consoleErrors.push("exception: " + (m.params.exceptionDetails.exception?.description || ""));
    }
  };
  await send("Runtime.enable");
  await send("Page.enable");
  await send("Emulation.setDeviceMetricsOverride", {
    width: 1280, height: 800, deviceScaleFactor: 1, mobile: false,
  });
  await send("Page.navigate", { url: URL });
  let booted = false;
  for (let i = 0; i < 60 && !booted; i++) {
    await sleep(250);
    try { booted = await evalJs("!!window.NOVA_FOX3"); } catch (e) { /* loading */ }
  }
  check("page boots, NOVA_FOX3 handle present", booted);
  await sleep(800);
  // The harness's scheme pin (demo19): deterministic WASD boot.
  await evalJs("localStorage.setItem('nf.scheme', 'wasd')");
  await send("Page.reload");
  {
    let rebooted = false;
    for (let i = 0; i < 60 && !rebooted; i++) {
      await sleep(250);
      try { rebooted = await evalJs("!!window.NOVA_FOX3"); } catch (e) { /* loading */ }
    }
    check("the pinned boot returns", rebooted);
    await sleep(800);
  }
  check("scheme is WASD", await evalJs("NOVA_FOX3.state.scheme") === "WASD",
    await evalJs("NOVA_FOX3.state.scheme"));
  await evalJs("document.getElementById('splash-btn').click()");
  await sleep(200);
  check("splash bypassed", (await evalJs("NOVA_FOX3.state.splash")) === false);

  // THE DOOR STANDS — the section's own opening (invuln + tune),
  // exactly as the harness runs it.
  await evalJs("NOVA_FOX3.state.invulnUntil = performance.now() + 300000");
  await key("1", "Digit1");
  await key("4", "Digit4");
  await key("9", "Digit9");
  check("the bridge rift opens as a standing link",
    await waitFor("NOVA_FOX3.portalState().open", 6000, "link opens"));
  const linkId = await evalJs("NOVA_FOX3.portalState().linkId");
  check("the standing door reports its subspace span: entry to corridor, 18",
    await evalJs("NOVA_FOX3.portalState().distance") === 18);
  console.log(`LINK linkId=${linkId}`);
  const crossedOut = await walkThroughRift("ashfall");
  check("crossing through the standing door reaches Ashfall", crossedOut &&
    (await evalJs("NOVA_FOX3.state.realm")) === "ashfall",
    await evalJs("NOVA_FOX3.state.realm"));
  check("the door still stands on the far side — the same link",
    await evalJs("NOVA_FOX3.portalState().open") === true &&
    await evalJs("NOVA_FOX3.portalState().linkId") === linkId &&
    await evalJs("NOVA_FOX3.portalState().end") === "b");
  await sleep(400); // settle after arrival
  const s0 = await snap("arrival-pre-aim");
  check("F52 arrival facing: forward dot ring > 0.999 BEFORE any aim",
    s0.dot !== null && s0.dot > 0.999, `dot=${s0.dot}`);

  if (MODE === "control") {
    // The pre-fix harness line, verbatim (demo146 cdp_test3.mjs:851).
    await evalJs("NOVA_FOX3.state.yaw += Math.PI"); // the door is at your back — turn for it
    const s1 = await snap("after-old-pi-turn");
    check("control: after the OLD pi turn, forward dot ring < -0.999",
      s1.dot !== null && s1.dot < -0.999, `dot=${s1.dot}`);
    await keyDown("w", "KeyW");
    const dists = [];
    for (let i = 0; i <= 5; i++) {
      const si = await snap(`control-walk+${i * 2}s`);
      if (si.distToRing !== null) dists.push(si.distToRing);
      if (i < 5) await sleep(2000);
    }
    await keyUp("w", "KeyW");
    console.log(`CONTROL_DIST_SERIES ${JSON.stringify(dists)}`);
    check("control: distance-to-ring strictly increasing over 10 s of W",
      dists.length >= 2 && dists[dists.length - 1] > dists[0],
      `first=${dists[0]} last=${dists[dists.length - 1]}`);
    const sEnd = await snap("control-end");
    check("control: fox still in Ashfall, crosses still 1 (no return happened)",
      sEnd.realm === "ashfall" && sEnd.crosses === 1,
      `realm=${sEnd.realm} crosses=${sEnd.crosses}`);
  } else {
    // The fixed harness line's payload, verbatim from demo147
    // cdp_test3.mjs (the face-the-ring absolute aim).
    await evalJs(`(() => { const r = NOVA_FOX3.state.rift, p = NOVA_FOX3.state.pos;
    if (r) NOVA_FOX3.state.yaw = Math.atan2(-(r.x - p.x), -(r.z - p.z)); return true; })()`);
    const s1 = await snap("after-fix-aim");
    check("fixed: after the face-the-ring aim, forward dot ring > 0.999",
      s1.dot !== null && s1.dot > 0.999, `dot=${s1.dot}`);
    const t0 = Date.now();
    const crossedBack = await walkThroughRift("nova");
    const durMs = Date.now() - t0;
    console.log(`RETURN_WALK_MS ${durMs} crossed=${crossedBack}`);
    check("the same door takes you home — no tune replayed (probe form)",
      crossedBack && (await evalJs("NOVA_FOX3.state.realm")) === "nova",
      await evalJs("NOVA_FOX3.state.realm"));
    const sEnd = await snap("return-arrival");
    check("one link, two crossings (probe form)",
      sEnd.linkId === linkId && sEnd.crosses === 2,
      `linkId=${sEnd.linkId} (opened ${linkId}) crosses=${sEnd.crosses}`);
    check("return walk took seconds, not the 60 s timeout", durMs < 30000, `${durMs} ms`);
  }
  check("no page console errors", consoleErrors.length === 0,
    consoleErrors.slice(0, 3).join(" | "));
} catch (e) {
  fail++;
  console.log("FAIL  probe error:", e.message);
  if (chromeErr) console.log(chromeErr.slice(-800));
} finally {
  try { ws && ws.close(); } catch (e) {}
  chrome.kill("SIGKILL");
}
console.log(`PROBE_RESULT mode=${MODE} ${pass} passed, ${fail} failed`);
process.exit(fail ? 1 : 0);
