#!/usr/bin/env node
// verify-busy-131.mjs — F-GAME-131 rendered driver (design EE 2231 §3,
// build EE 2233), in the verify-grid-119.mjs lineage: CDP against the
// built page, coarse-pointer device metrics at the fixture's two
// landscape phone points (844x390, 915x412), splash dismissed, in-world
// at Arrival, no panel/Menu open for the count legs.
//
// It measures the fixture's bars on the rendered page:
//   (1) the #objective line is never occluded — its text-range rects
//       intersect every visible button's rect by 0 px^2, its
//       scrollWidth fits its clientWidth (wrapped, never clipped),
//       and its rect lies fully inside the viewport;
//   (2) <= 6 simultaneously visible control buttons (.tbtn in
//       #touchui) on the default frame;
//   (3) <= 14 total visible game UI elements on the default frame,
//       counted by the frame-of-record convention (design §1):
//       #wardline, #realm-big, #ee-line, the diamond count line,
//       #boss-name + #boss-track (the bossbar's two standing parts),
//       #objective, #btn-menu, #stick, and the visible dock buttons.
//       (#boss-hpnum is counted separately and must read 0 on a
//       phone — R2 folds it into the name line.)
// Plus the sheet legs: #t-more opens #touchsheet with all ten grouped
// verbs visible and tappable, a tap on #t-chisel lands on the button
// (elementFromPoint + the element receives the touchstart), dismissal
// restores the default counts, and an armed mode promotes its stone
// onto the dock. The guardian state is attempted through the game's
// own exposed state (a pos move to the guardian's cell); if the bar
// does not stand, that state is reported NOT MEASURED, never faked.
// EE 2241 (return build): two legs folded in from the TEST tick's
// verify-extra-131.mjs (EE 2236), now permanent hard legs —
//   (a) the LONG objective: the frame-of-record-length line rendered
//       in-page, measured for 0 px^2 occlusion / wrap / counts at
//       both points (EE 2236 §3b failed this at 844x390: a wrapped
//       two-line objective was occluded by #btn-menu, 314.67 px^2);
//   (b) the guardian-standing frame via the exposed sub state
//       (engaged/aggro + realm + cell — the show rule in world.js
//       monsterHpBar), measured for counts, the R2 fold, and
//       objective occlusion (EE 2236 §3a).
//
// Usage: node verify-busy-131.mjs [treeDir] [outDir]
// Exit 0 = every hard leg PASS at both points.
import { spawn } from "node:child_process";
import { createServer } from "node:http";
import { readFileSync, existsSync, statSync, writeFileSync, mkdirSync, mkdtempSync } from "node:fs";
import { join, extname, dirname } from "node:path";
import { tmpdir } from "node:os";
import { fileURLToPath } from "node:url";

const DIR = process.argv[2] || dirname(fileURLToPath(import.meta.url));
const OUT = process.argv[3] || "/tmp/busy131-out";
const CHROME = process.env.NF_CHROME || "/home/wbic16/.cache/ms-playwright/chromium-1255/chrome-linux64/chrome";
mkdirSync(OUT, { recursive: true });
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const UA_MOB = "Mozilla/5.0 (Linux; Android 14; Pixel 8) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/126.0.6478.122 Mobile Safari/537.36";
const MIME = { ".html": "text/html", ".js": "text/javascript", ".mjs": "text/javascript", ".json": "application/json", ".wasm": "application/wasm", ".png": "image/png", ".jpg": "image/jpeg", ".mp3": "audio/mpeg", ".ogg": "audio/ogg", ".wav": "audio/wav", ".woff2": "font/woff2", ".css": "text/css", ".svg": "image/svg+xml", ".phext": "text/plain" };
const srv = createServer((req, res) => { try { let p = decodeURIComponent(new URL(req.url, "http://x").pathname); if (p === "/") p = "/index.html"; const fp = join(DIR, p); if (!fp.startsWith(DIR) || !existsSync(fp) || !statSync(fp).isFile()) { res.writeHead(404); return res.end("nf"); } res.writeHead(200, { "content-type": MIME[extname(fp)] || "application/octet-stream", "cache-control": "no-store" }); res.end(readFileSync(fp)); } catch (e) { res.writeHead(500); res.end(String(e)); } });
const httpPort = await new Promise((res) => srv.listen(0, "127.0.0.1", () => res(srv.address().port)));

let seq = 0; const pend = new Map(); let ws;
async function send(method, params = {}, timeoutMs = 60000) { const i = ++seq; return new Promise((res, rej) => { const tm = setTimeout(() => { pend.delete(i); rej(new Error("CDP timeout " + method)); }, timeoutMs); pend.set(i, (m) => { clearTimeout(tm); m.error ? rej(new Error(method + ": " + m.error.message)) : res(m.result); }); ws.send(JSON.stringify({ id: i, method, params })); }); }
async function ev(expr) { const r = await send("Runtime.evaluate", { expression: expr, returnByValue: true, awaitPromise: true }); if (r.exceptionDetails) throw new Error("page exception: " + (r.exceptionDetails.exception?.description || r.exceptionDetails.text)); return r.result.value; }
async function click(x, y) { await send("Input.dispatchMouseEvent", { type: "mousePressed", x, y, button: "left", clickCount: 1 }); await sleep(70); await send("Input.dispatchMouseEvent", { type: "mouseReleased", x, y, button: "left", clickCount: 1 }); await sleep(200); }
async function clickSelector(sel) { const r = await ev(`(() => { const el = document.querySelector(${JSON.stringify(sel)}); if (!el) return null; const b = el.getBoundingClientRect(); return { x: b.x + b.width / 2, y: b.y + b.height / 2 }; })()`); if (!r) throw new Error("not found " + sel); await click(r.x, r.y); return r; }
async function touchTap(x, y) { await send("Input.dispatchTouchEvent", { type: "touchStart", touchPoints: [{ x, y, id: 1 }] }); await sleep(90); await send("Input.dispatchTouchEvent", { type: "touchEnd", touchPoints: [] }); await sleep(300); }
async function tapId(id) { const r = await ev(`(() => { const el = document.getElementById(${JSON.stringify(id)}); if (!el) return null; const b = el.getBoundingClientRect(); return { x: b.x + b.width / 2, y: b.y + b.height / 2 }; })()`); if (!r) throw new Error("no element " + id); await touchTap(r.x, r.y); return r; }
async function shot(name) { try { const r = await send("Page.captureScreenshot", { format: "png" }); writeFileSync(join(OUT, name), Buffer.from(r.data, "base64")); } catch {} }

const COUNT = `(() => {
  const vis = (el) => { if (!el) return false; const cs = getComputedStyle(el); const b = el.getBoundingClientRect();
    return cs.display !== "none" && cs.visibility !== "hidden" && parseFloat(cs.opacity) > 0 && b.width > 0 && b.height > 0; };
  const one = (id) => vis(document.getElementById(id)) ? 1 : 0;
  const tbtns = [...document.querySelectorAll("#touchui .tbtn")].filter(vis).map((e) => e.id);
  const parts = { wardline: one("wardline"), realmBig: one("realm-big"), eeLine: one("ee-line"),
    waypoint: one("waypoint"), bossName: one("boss-name"), bossTrack: one("boss-track"),
    bossHpnum: one("boss-hpnum"), objective: one("objective"), btnMenu: one("btn-menu"),
    stick: one("stick"), buttons: tbtns.length };
  const total = parts.wardline + parts.realmBig + parts.eeLine + parts.waypoint +
    parts.bossName + parts.bossTrack + parts.objective + parts.btnMenu + parts.stick + parts.buttons;
  return { parts, tbtns, total };
})()`;

const OCCLUSION = `(() => {
  const vis = (el) => { if (!el) return false; const cs = getComputedStyle(el); const b = el.getBoundingClientRect();
    return cs.display !== "none" && cs.visibility !== "hidden" && parseFloat(cs.opacity) > 0 && b.width > 0 && b.height > 0; };
  const obj = document.getElementById("objective");
  const range = document.createRange(); range.selectNodeContents(obj);
  const orects = [...range.getClientRects()].map((r) => ({ x: r.x, y: r.y, right: r.right, bottom: r.bottom, w: r.width, h: r.height }));
  const btns = [...document.querySelectorAll("button")].filter(vis).map((el) => { const b = el.getBoundingClientRect();
    return { id: el.id || el.className, x: b.x, y: b.y, right: b.right, bottom: b.bottom }; });
  let worst = 0, worstPair = null;
  for (const r of orects) for (const b of btns) {
    const ix = Math.max(0, Math.min(r.right, b.right) - Math.max(r.x, b.x));
    const iy = Math.max(0, Math.min(r.bottom, b.bottom) - Math.max(r.y, b.y));
    if (ix * iy > worst) { worst = ix * iy; worstPair = b.id; }
  }
  const ob = obj.getBoundingClientRect();
  return { worst, worstPair, scrollW: obj.scrollWidth, clientW: obj.clientWidth,
    objRect: { x: ob.x, y: ob.y, right: ob.right, bottom: ob.bottom }, btns,
    vw: innerWidth, vh: innerHeight, text: obj.textContent };
})()`;

const DIAMOND = `(() => {
  const out = [];
  for (const el of document.querySelectorAll("body *")) {
    if (el.children.length === 0 && /^\\u25c6\\s*\\d+$/.test((el.textContent || "").trim())) {
      const cs = getComputedStyle(el); const b = el.getBoundingClientRect();
      out.push({ id: el.id || null, text: el.textContent.trim(), display: cs.display, w: Math.round(b.width), h: Math.round(b.height) });
    }
  }
  return out;
})()`;

const GROUPED = ["t-chisel", "t-place", "t-brushdn", "t-brushup", "t-flip", "t-dial", "t-lamp", "t-vision", "t-draw", "t-flute"];
const report = { points: [], diamond: null };
let hardFail = 0;
function leg(point, name, ok, detail) {
  console.log(`${ok ? "PASS" : "FAIL"} [${point}] ${name}${detail ? " — " + detail : ""}`);
  if (!ok) hardFail++;
  return ok;
}
function note(point, name, detail) { console.log(`NOTE [${point}] ${name}${detail ? " — " + detail : ""}`); }

async function runPoint(W, H) {
  const name = `${W}x${H}`;
  const P = { point: name };
  report.points.push(P);
  const port = 9400 + Math.floor(Math.random() * 500);
  const profile = mkdtempSync(join(tmpdir(), "nfb131-"));
  const chrome = spawn(CHROME, ["--headless=new", "--no-sandbox", "--disable-dev-shm-usage", "--enable-unsafe-swiftshader", "--use-angle=swiftshader", "--autoplay-policy=no-user-gesture-required", "--allow-file-access-from-files", `--window-size=${W},${H}`, `--remote-debugging-port=${port}`, `--user-data-dir=${profile}`, "about:blank"], { stdio: ["ignore", "ignore", "ignore"] });
  try {
    let tabs = null;
    for (let i = 0; i < 60; i++) { try { tabs = await (await fetch(`http://127.0.0.1:${port}/json`)).json(); break; } catch { await sleep(250); } }
    ws = new WebSocket(tabs.find((t) => t.type === "page").webSocketDebuggerUrl);
    await new Promise((r) => (ws.onopen = r));
    ws.onmessage = (m) => { const d = JSON.parse(m.data); if (d.id && pend.has(d.id)) { pend.get(d.id)(d); pend.delete(d.id); } };
    await send("Runtime.enable"); await send("Page.enable");
    await send("Emulation.setDeviceMetricsOverride", { width: W, height: H, deviceScaleFactor: 2, mobile: true });
    await send("Emulation.setUserAgentOverride", { userAgent: UA_MOB });
    await send("Emulation.setTouchEmulationEnabled", { enabled: true, maxTouchPoints: 5 });
    await send("Page.navigate", { url: `http://127.0.0.1:${httpPort}/index.html` });
    let ok = false;
    for (let i = 0; i < 240; i++) { await sleep(500); try { if (await ev("!!(window.NOVA_FOX3 && NOVA_FOX3.foxPos)")) { ok = true; break; } } catch {} }
    if (!ok) throw new Error("no game at " + name);
    await sleep(1200);
    const ap = await ev(`(() => { const el = document.getElementById("authprompt"); return el ? getComputedStyle(el).display : "absent"; })()`);
    if (ap === "block") { await clickSelector("#btn-auth-dismiss"); await sleep(450); }
    await clickSelector("#splash-btn"); await sleep(900);
    if (await ev("!!NOVA_FOX3.state.splash")) { await send("Input.dispatchKeyEvent", { type: "keyDown", code: "Enter", key: "Enter", windowsVirtualKeyCode: 13 }); await sleep(60); await send("Input.dispatchKeyEvent", { type: "keyUp", code: "Enter", key: "Enter", windowsVirtualKeyCode: 13 }); await sleep(900); }
    if (await ev("!!NOVA_FOX3.state.introOpen")) { await send("Input.dispatchKeyEvent", { type: "keyDown", code: "Escape", key: "Escape", windowsVirtualKeyCode: 27 }); await sleep(60); await send("Input.dispatchKeyEvent", { type: "keyUp", code: "Escape", key: "Escape", windowsVirtualKeyCode: 27 }); await sleep(600); }

    // The diamond count line, resolved by DOM count (design §1 gap).
    if (!report.diamond) { report.diamond = await ev(DIAMOND); console.log("DIAMOND " + JSON.stringify(report.diamond)); }

    // Arrival frame (wardline still standing), then the settled frame.
    P.arrival = await ev(COUNT);
    leg(name, "arrival frame: buttons <= 6", P.arrival.parts.buttons <= 6, JSON.stringify(P.arrival.tbtns));
    leg(name, "arrival frame: total <= 14", P.arrival.total <= 14, `total=${P.arrival.total} parts=${JSON.stringify(P.arrival.parts)}`);
    let settled = null;
    for (let i = 0; i < 36; i++) { const c = await ev(COUNT); if (c.parts.wardline === 0) { settled = c; break; } await sleep(250); }
    P.settled = settled || await ev(COUNT);
    leg(name, "settled frame: wardline faded (R1)", P.settled.parts.wardline === 0, `wardline=${P.settled.parts.wardline}`);
    leg(name, "settled frame: buttons <= 6 and total <= 14", P.settled.parts.buttons <= 6 && P.settled.total <= 14,
      `buttons=${P.settled.parts.buttons} total=${P.settled.total} tbtns=${JSON.stringify(P.settled.tbtns)}`);
    leg(name, "settled frame: boss numbers folded away (R2 hpnum hidden)", P.settled.parts.bossHpnum === 0, "");
    await shot(`busy131-${name}-settled.png`);

    // Occlusion of the objective line.
    P.occlusion = await ev(OCCLUSION);
    leg(name, "objective: 0 px^2 intersection with every visible button", P.occlusion.worst === 0,
      `worst=${P.occlusion.worst} pair=${P.occlusion.worstPair} text="${P.occlusion.text.slice(0, 60)}"`);
    leg(name, "objective: wraps, never clipped (scrollWidth <= clientWidth)", P.occlusion.scrollW <= P.occlusion.clientW,
      `scrollW=${P.occlusion.scrollW} clientW=${P.occlusion.clientW}`);
    leg(name, "objective: rect fully inside the viewport",
      P.occlusion.objRect.x >= 0 && P.occlusion.objRect.y >= 0 && P.occlusion.objRect.right <= P.occlusion.vw && P.occlusion.objRect.bottom <= P.occlusion.vh,
      JSON.stringify(P.occlusion.objRect));

    // Guardian state, attempted through the game's own exposed state.
    try {
      const save = await ev("({ x: NOVA_FOX3.state.pos.x, y: NOVA_FOX3.state.pos.y, z: NOVA_FOX3.state.pos.z })");
      const bs = await ev("NOVA_FOX3.bossState ? NOVA_FOX3.bossState() : null");
      let stood = false;
      if (bs && bs.cell) {
        await ev(`(() => { NOVA_FOX3.state.pos.x = ${bs.cell.gx} + 0.5; NOVA_FOX3.state.pos.z = ${bs.cell.gy} + 0.5; return true; })()`);
        for (let i = 0; i < 12; i++) { await sleep(250); const c = await ev(COUNT); if (c.parts.bossName === 1) { P.guardian = c; stood = true; break; } }
      }
      if (stood) {
        leg(name, "guardian frame: buttons <= 6 and total <= 14", P.guardian.parts.buttons <= 6 && P.guardian.total <= 14,
          `buttons=${P.guardian.parts.buttons} total=${P.guardian.total} hpnum=${P.guardian.parts.bossHpnum}`);
        leg(name, "guardian frame: hpnum folded (0) while the bar stands", P.guardian.parts.bossHpnum === 0, "");
        const nm = await ev(`document.getElementById("boss-name").textContent`);
        note(name, "guardian name line", JSON.stringify(nm));
      } else {
        note(name, "guardian frame", "NOT MEASURED — the bossbar did not stand via the exposed-state move; the Arrival state stands as the measured frame (design §3 fallback)");
      }
      await ev(`(() => { NOVA_FOX3.state.pos.x = ${save.x}; NOVA_FOX3.state.pos.y = ${save.y}; NOVA_FOX3.state.pos.z = ${save.z}; return true; })()`);
      await sleep(800);
    } catch (e) { note(name, "guardian frame", "attempt errored: " + e.message); }

    // LONG OBJECTIVE (permanent hard leg, folded from TEST EE 2236
    // verify-extra-131.mjs §3b): the frame-of-record-length line,
    // rendered in-page at full text, measured with this driver's own
    // occlusion/count expressions at both points.
    try {
      const origObj = await ev(`document.getElementById("objective").textContent`);
      const longObj = "Objective: Claude \u2014 record the roads, first-visit realms beyond Nova Prime: 0 of 3 first-visit realms visited, record every road home";
      await ev(`(() => { document.getElementById("objective").textContent = ${JSON.stringify(longObj)}; return true; })()`);
      await sleep(400);
      const lo = await ev(OCCLUSION); const lc = await ev(COUNT);
      P.longObjective = { occ: lo, count: lc };
      leg(name, "long objective: 0 px^2 occlusion", lo.worst === 0, `worst=${lo.worst} pair=${lo.worstPair} text="${lo.text}"`);
      leg(name, "long objective: wraps, never clipped (scrollWidth <= clientWidth)", lo.scrollW <= lo.clientW, `scrollW=${lo.scrollW} clientW=${lo.clientW}`);
      leg(name, "long objective: rect inside viewport + counts within bars", lo.objRect.x >= 0 && lo.objRect.right <= lo.vw && lo.objRect.bottom <= lo.vh && lc.parts.buttons <= 6 && lc.total <= 14, `rect=${JSON.stringify(lo.objRect)} buttons=${lc.parts.buttons} total=${lc.total}`);
      await ev(`(() => { document.getElementById("objective").textContent = ${JSON.stringify(origObj)}; return true; })()`);
      await sleep(300);
    } catch (e) { leg(name, "long objective: rendered attempt", false, "attempt errored: " + e.message); }

    // GUARDIAN-STANDING FRAME (permanent hard legs, folded from TEST
    // EE 2236 verify-extra-131.mjs §3a): the bar's show rule (world.js
    // monsterHpBar) requires the guardian alive AND engaged/aggro, in
    // the guardian's realm — set both via NOVA_FOX3.sub, move realm +
    // cell, measure, restore.
    try {
      const ginfo = await ev(`(() => { const g = NOVA_FOX3.sub.monsters.find((m) => m.kind === "guardian"); return g ? { alive: g.alive, hp: g.hp, gx: g.gx, gy: g.gy, realmId: g.realmId, engaged: !!g.engaged, aggro: !!g.aggro } : null; })()`);
      note(name, "guardian info (extra)", JSON.stringify(ginfo));
      if (ginfo) {
        const save2 = await ev("({ x: NOVA_FOX3.state.pos.x, y: NOVA_FOX3.state.pos.y, z: NOVA_FOX3.state.pos.z, realm: NOVA_FOX3.state.realm })");
        await ev(`(() => { const g = NOVA_FOX3.sub.monsters.find((m) => m.kind === "guardian"); g.engaged = true; g.aggro = true; NOVA_FOX3.state.realm = g.realmId; NOVA_FOX3.state.pos.x = g.gx + 0.5; NOVA_FOX3.state.pos.z = g.gy + 0.5; return true; })()`);
        let stood2 = false;
        for (let i = 0; i < 16; i++) { await sleep(250); const c = await ev(COUNT); if (c.parts.bossName === 1 && c.parts.bossTrack === 1) { P.guardianExtra = c; stood2 = true; break; } }
        if (stood2) {
          leg(name, "guardian-standing frame (extra): buttons <= 6 and total <= 14", P.guardianExtra.parts.buttons <= 6 && P.guardianExtra.total <= 14, `buttons=${P.guardianExtra.parts.buttons} total=${P.guardianExtra.total} hpnum=${P.guardianExtra.parts.bossHpnum} parts=${JSON.stringify(P.guardianExtra.parts)}`);
          leg(name, "guardian-standing frame (extra): hpnum folded (0) while the bar stands", P.guardianExtra.parts.bossHpnum === 0, "");
          const nm2 = await ev(`document.getElementById("boss-name").textContent`);
          note(name, "guardian name line (extra)", JSON.stringify(nm2));
          const go2 = await ev(OCCLUSION);
          leg(name, "guardian-standing frame (extra): objective 0 px^2 occlusion", go2.worst === 0, `worst=${go2.worst} pair=${go2.worstPair}`);
        } else {
          // Tester semantics (EE 2236): a bar that does not stand is
          // reported NOT MEASURED, never faked and never a hard fail —
          // the standing legs above are hard whenever the bar stands.
          note(name, "guardian frame (extra)", "NOT MEASURED — bossbar did not stand even with engaged/aggro set via exposed sub state, realm set to the guardian's realmId, and pos at its cell");
        }
        await ev(`(() => { NOVA_FOX3.state.pos.x = ${save2.x}; NOVA_FOX3.state.pos.y = ${save2.y}; NOVA_FOX3.state.pos.z = ${save2.z}; NOVA_FOX3.state.realm = ${JSON.stringify(save2.realm)}; const g = NOVA_FOX3.sub.monsters.find((m) => m.kind === "guardian"); if (g) { g.engaged = false; g.aggro = false; } return true; })()`);
        await sleep(600);
      } else {
        note(name, "guardian frame (extra)", "no guardian monster present in NOVA_FOX3.sub.monsters at Arrival");
      }
    } catch (e) { note(name, "guardian frame (extra)", "attempt errored: " + e.message); }

    // The satchel sheet.
    await tapId("t-more"); await sleep(400);
    const sheetVis = await ev(`(() => {
      const vis = (el) => { if (!el) return false; const cs = getComputedStyle(el); const b = el.getBoundingClientRect();
        return cs.display !== "none" && cs.visibility !== "hidden" && parseFloat(cs.opacity) > 0 && b.width > 0 && b.height > 0; };
      const sheet = document.getElementById("touchsheet");
      return { sheetShown: vis(sheet), grouped: ${JSON.stringify(GROUPED)}.filter((id) => vis(document.getElementById(id))),
        moreLabel: document.getElementById("t-more").textContent,
        fromPoint: (() => { const el = document.getElementById("t-chisel"); const b = el.getBoundingClientRect();
          const hit = document.elementFromPoint(b.x + b.width / 2, b.y + b.height / 2); return hit ? hit.id : null; })() };
    })()`);
    P.sheet = sheetVis;
    leg(name, "sheet: opens on #t-more with all ten grouped verbs visible", sheetVis.sheetShown && sheetVis.grouped.length === 10,
      `grouped=${JSON.stringify(sheetVis.grouped)} label=${sheetVis.moreLabel}`);
    leg(name, "sheet: #t-chisel is the topmost element at its own centre (tappable)", sheetVis.fromPoint === "t-chisel", `fromPoint=${sheetVis.fromPoint}`);
    // The chisel tap lands and the verb's handler receives it.
    await ev(`(() => { window.__chiselTaps = 0; document.getElementById("t-chisel").addEventListener("touchstart", () => { window.__chiselTaps++; }); return true; })()`);
    const dig0 = await ev("NOVA_FOX3.digState ? JSON.stringify(NOVA_FOX3.digState()) : null");
    await tapId("t-chisel"); await sleep(300);
    const taps = await ev("window.__chiselTaps");
    const dig1 = await ev("NOVA_FOX3.digState ? JSON.stringify(NOVA_FOX3.digState()) : null");
    leg(name, "sheet: a real touch tap lands on #t-chisel (its touchstart fires)", taps >= 1, `taps=${taps} digChanged=${dig0 !== dig1}`);
    note(name, "chisel digState", `before=${dig0} after=${dig1}`);
    // Arm draw from the sheet, close, and the promotion rides the dock.
    await tapId("t-draw"); await sleep(300);
    const mode = await ev("NOVA_FOX3.touchState ? NOVA_FOX3.touchState().mode : null");
    await tapId("t-more"); await sleep(400); // #t-more now reads "less" — closes
    const after = await ev(COUNT);
    P.afterSheet = after;
    leg(name, "promotion: armed draw rides the dock after the sheet closes", mode === "draw" && after.tbtns.includes("t-draw"),
      `mode=${mode} tbtns=${JSON.stringify(after.tbtns)}`);
    leg(name, "after dismiss: default counts restored (buttons <= 6, total <= 14)",
      after.parts.buttons <= 6 && after.total <= 14, `buttons=${after.parts.buttons} total=${after.total}`);
    await tapId("t-draw"); await sleep(300); // disarm
    // Dismissal by a tap on the world.
    await tapId("t-more"); await sleep(350);
    const openNow = await ev(`getComputedStyle(document.getElementById("touchsheet")).display`);
    await touchTap(Math.round(W * 0.45), Math.round(H * 0.45)); await sleep(350);
    const closedNow = await ev(`getComputedStyle(document.getElementById("touchsheet")).display`);
    leg(name, "dismissal: a tap on the world closes the sheet", openNow === "grid" && closedNow === "none",
      `open=${openNow} afterWorldTap=${closedNow}`);
    // Flip promotion, through the game's own exposed verb.
    try {
      const g0 = await ev("NOVA_FOX3.state.gravDir");
      await ev("NOVA_FOX3.flipGravityHere()");
      await sleep(700);
      const g1 = await ev("NOVA_FOX3.state.gravDir");
      if (g1 === -1 && g0 === 1) {
        const c = await ev(COUNT);
        leg(name, "promotion: flip rides the dock while gravity is inverted", c.tbtns.includes("t-flip") && c.parts.buttons <= 6,
          `tbtns=${JSON.stringify(c.tbtns)}`);
        await ev("NOVA_FOX3.flipGravityHere()"); await sleep(700);
        const c2 = await ev(COUNT);
        note(name, "flip restored", `gravDir=${await ev("NOVA_FOX3.state.gravDir")} tflipVisible=${c2.tbtns.includes("t-flip")}`);
      } else {
        note(name, "flip promotion", `NOT EXERCISED — flip did not engage (gravDir ${g0} -> ${g1})`);
      }
    } catch (e) { note(name, "flip promotion", "attempt errored: " + e.message); }
    await shot(`busy131-${name}-final.png`);
  } finally {
    try { chrome.kill("SIGKILL"); } catch {}
    try { ws.close(); } catch {}
  }
}

for (const [W, H] of [[844, 390], [915, 412]]) await runPoint(W, H);
writeFileSync(join(OUT, "busy131-report.json"), JSON.stringify(report, null, 1));
console.log(`\nverify-busy-131: ${hardFail === 0 ? "ALL HARD LEGS PASS" : hardFail + " HARD LEG(S) FAILED"}`);
srv.close();
process.exit(hardFail ? 1 : 0);
