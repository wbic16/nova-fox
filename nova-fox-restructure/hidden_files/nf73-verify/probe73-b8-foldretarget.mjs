// Probe73-B8: F-GAME-28 fold + retarget legs at the remote Nova spot,
// with the fold walk directed AWAY from the ring's live position
// (probe73-b7's fold walk ran into the ring and crossed instead).
import { boot, sleep, startPlay, MUSIC, POS, rootPcFromAccent, openRiftViaPanel } from "./rig73.mjs";
import { killMonster } from "./helpers73.mjs";
const log = (...a) => console.log(...a);
const b = await boot({ port: 9640 });
const SPOT = { x: 216, z: -120 };
const NEAREST_NG = `(() => { const st = NOVA_FOX3.state;
  let best = null;
  for (const m of NOVA_FOX3.sub.monsters) { if (!m.alive || m.realmId !== st.realm || m.kind === "wisp" || m.kind === "guardian") continue;
    const d = Math.hypot(m.gx*2+1 - st.pos.x, m.gy*2+1 - st.pos.z);
    if (!best || d < best.d) best = { id: m.id, d: +d.toFixed(1), kind: m.kind }; }
  return best; })()`;
function bandWindow(samples, pc, dest, minDur, fromT = 0) {
  const ss = samples.filter((s) => s.t >= fromT);
  for (let i = 0; i < ss.length; i++) {
    const s = ss[i];
    if (s.motif && s.motif.gainDb >= -18 && s.motif.gainDb <= -12 && s.motif.rootPc === pc && s.motif.destRealm === dest && s.state === "BASE" && !s.battleOn) {
      let j = i;
      while (j < ss.length) {
        const q = ss[j];
        if (!(q.motif && q.motif.gainDb >= -18 && q.motif.gainDb <= -12 && q.motif.rootPc === pc && q.motif.destRealm === dest && q.state === "BASE" && !q.battleOn)) break;
        j++;
      }
      if (ss[j - 1].t - s.t >= minDur) return { start: s.t, end: ss[j - 1].t, count: j - i };
    }
  }
  return null;
}
async function gateQuiet(label, maxMs = 240000) {
  const t0 = Date.now();
  let kills = 0;
  while (Date.now() - t0 < maxMs) {
    if (await b.evalJs("NOVA_FOX3.state.dead")) { await sleep(1500); continue; }
    await b.evalJs(`NOVA_FOX3.teleportTo(${SPOT.x}, ${SPOT.z})`);
    await sleep(350);
    const on = await b.evalJs("NOVA_FOX3.battleState().on");
    const near = await b.evalJs(NEAREST_NG);
    if (!on && near && near.d >= 80) { log(`B8 gate ${label}: quiet nearest=${near.d} kills=${kills}`); return true; }
    if (!near) return true;
    const ok = await killMonster(b, near.id, log, 30000);
    log(`B8 gate ${label}: kill id=${near.id} d=${near.d} ok=${ok}`);
    if (ok) kills++; else await sleep(800);
  }
  log(`B8 gate ${label}: TIMEOUT`);
  return false;
}
try {
  await startPlay(b, log);
  await sleep(600);
  const pals = await b.evalJs("NOVA_FOX3.palettes()");
  const pcAsh = rootPcFromAccent(pals.ashfall.accent);
  const pcOrc = rootPcFromAccent(pals.orchid.accent);
  log(`B8 expected rootPc ashfall=${pcAsh} orchid=${pcOrc}`);
  await gateQuiet("fold-setup");
  await b.evalJs(`NOVA_FOX3.teleportTo(${SPOT.x}, ${SPOT.z})`); await sleep(400);
  const opened = await openRiftViaPanel(b, "ashfall", log);
  // wait for band
  let inBand = false;
  const tW = Date.now();
  while (Date.now() - tW < 12000) { const m = await b.evalJs(MUSIC); if (m.motif && m.motif.gainDb >= -18 && m.motif.gainDb <= -12 && !m.battleOn) { inBand = true; break; } await sleep(120); }
  log("B8 fold precondition in band:", inBand);
  const ring = await b.evalJs(`(() => { const L = NOVA_FOX3.state.riftLink; if (!L) return null;
    const a = L.a; return { ax: a.x !== undefined ? a.x : a.mx, az: a.z !== undefined ? a.z : a.mz, keys: Object.keys(a) }; })()`);
  const fox0 = await b.evalJs(POS);
  log("B8 ring end a:", JSON.stringify(ring), "fox:", JSON.stringify(fox0));
  // yaw pointing AWAY from the ring: forward = (-sin yaw, -cos yaw) = (fox-ring)/d
  const dx = fox0.x - ring.ax, dz = fox0.z - ring.az;
  const yawAway = Math.atan2(-dx, -dz);
  await b.evalJs(`NOVA_FOX3.state.yaw = ${yawAway};`);
  let tFold = null;
  const foldSamples = [];
  await b.keyDown("Shift", "ShiftLeft"); await b.keyDown("w", "KeyW");
  const tWalk = Date.now();
  while (Date.now() - tWalk < 40000) {
    const open = await b.evalJs("NOVA_FOX3.portalState().open");
    const m = await b.evalJs(MUSIC);
    foldSamples.push({ t: +(((Date.now() - tWalk) / 1000)).toFixed(2), open, motif: m.motif, battleOn: m.battleOn, realm: m.realm, transit: m.transit });
    if (!open && tFold === null) { tFold = Date.now(); log("B8 fold at walk t=" + ((tFold - tWalk) / 1000).toFixed(2)); }
    if (tFold && Date.now() - tFold > 3500) break;
    await sleep(110);
  }
  await b.keyUp("w", "KeyW"); await b.keyUp("Shift", "ShiftLeft");
  const preFold = foldSamples.filter((s) => tFold && (tWalk + s.t * 1000) < tFold).slice(-3);
  let settleLat = null;
  if (tFold) {
    const after = foldSamples.filter((s) => (tWalk + s.t * 1000) >= tFold);
    const settled = after.find((s) => !s.motif || s.motif.gainDb <= -40);
    if (settled) settleLat = +(settled.t - (tFold - tWalk) / 1000).toFixed(2);
  }
  const preFoldPresent = preFold.length > 0 && !!preFold[preFold.length - 1].motif && preFold[preFold.length - 1].motif.gainDb >= -18;
  const stayedNova = foldSamples.every((s) => s.realm === "nova" && !s.transit);
  const pass28a = tFold !== null && settleLat !== null && settleLat <= 2.0 && preFoldPresent && stayedNova;
  log(`B8 F28 fold: preFold=${JSON.stringify(preFold)} settleLatencyS=${settleLat} boundS=2.0 motifPresentBeforeFold=${preFoldPresent} stayedNovaNoTransit=${stayedNova}`);
  log(`RESULT F-GAME-28-fold ${pass28a ? "PASS" : "FAIL"} settleLatencyS=${settleLat}`);

  // ---------- retarget ----------
  await gateQuiet("retarget");
  await b.evalJs(`NOVA_FOX3.teleportTo(${SPOT.x}, ${SPOT.z})`); await sleep(400);
  const realmNow = await b.evalJs("NOVA_FOX3.state.realm");
  log("B8 realm before retarget:", realmNow);
  const opened2 = await openRiftViaPanel(b, "ashfall", log);
  let inBand2 = false;
  const tW2 = Date.now();
  while (Date.now() - tW2 < 12000) { const m = await b.evalJs(MUSIC); if (m.motif && m.motif.gainDb >= -18 && m.motif.gainDb <= -12 && m.motif.rootPc === pcAsh && !m.battleOn) { inBand2 = true; break; } await sleep(120); }
  log("B8 retarget precondition ashfall in band:", inBand2);
  const tRe = Date.now();
  const opened3 = await openRiftViaPanel(b, "orchid", log);
  const reSamples = [];
  while (Date.now() - tRe < 14000) {
    const m = await b.evalJs(MUSIC);
    reSamples.push({ t: +(((Date.now() - tRe) / 1000)).toFixed(2), motif: m.motif, state: m.state, battleOn: m.battleOn });
    await sleep(80);
  }
  const roots = reSamples.map((s) => (s.motif ? s.motif.rootPc : null));
  const lastAsh = roots.lastIndexOf(pcAsh);
  const firstOrc = roots.indexOf(pcOrc);
  const interleaved = lastAsh !== -1 && firstOrc !== -1 && firstOrc < lastAsh;
  const transitions = [];
  let prev = undefined;
  for (const s of reSamples) { const key = s.motif ? `${s.motif.destRealm}:${s.motif.rootPc}:${s.motif.gainDb}` : "null"; if (key !== prev) { transitions.push({ t: s.t, key }); prev = key; } }
  const winOrc = bandWindow(reSamples, pcOrc, "orchid", 4, 4);
  const reBattle = reSamples.filter((s) => s.battleOn).length;
  log(`B8 F28 retarget: samples=${reSamples.length} lastAshIdx=${lastAsh} firstOrcIdx=${firstOrc} interleaved=${interleaved} orchidWindow=${JSON.stringify(winOrc)} battleSamples=${reBattle} transitions=${JSON.stringify(transitions.slice(0, 18))}`);
  const pass28b = opened2 && inBand2 && opened3 && !interleaved && !!winOrc;
  log(`RESULT F-GAME-28-retarget ${pass28b ? "PASS" : "FAIL"} inBandBefore=${inBand2} interleaved=${interleaved} orchidWindow=${JSON.stringify(winOrc)} battleSamples=${reBattle} expectedOrchidPc=${pcOrc}`);
  log(`RESULT F-GAME-28 ${pass28a && pass28b ? "PASS" : "FAIL"} fold=${pass28a} retarget=${pass28b}`);
  log("B8 errors:", JSON.stringify(b.errors.slice(0, 3)));
} catch (e) { log("B8 ERROR", e.message); }
b.close(); process.exit(0);
