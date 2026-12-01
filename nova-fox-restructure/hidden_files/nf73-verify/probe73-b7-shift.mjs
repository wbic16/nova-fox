// Probe73-B7: F-GAME-27 + F-GAME-28 at a remote Nova spot (216,-120),
// 226 blocks from the guardian's home (55,39) — outside every stock
// monster's engage radius. Gate: kill nearest (aimed strikes) until
// the nearest alive non-wisp, non-guardian monster is >= 80 blocks
// away and battle is off; then run the leg immediately.
import { boot, sleep, startPlay, MUSIC, POS, rootPcFromAccent, openRiftViaPanel } from "./rig73.mjs";
import { killMonster } from "./helpers73.mjs";
const log = (...a) => console.log(...a);
const b = await boot({ port: 9637 });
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
    if (!on && near && near.d >= 80) { log(`B7 gate ${label}: quiet nearest=${near.d} (id ${near.id}) kills=${kills}`); return true; }
    if (!near) { log(`B7 gate ${label}: no monsters left`); return true; }
    const ok = await killMonster(b, near.id, log, 30000);
    log(`B7 gate ${label}: kill nearest id=${near.id} d=${near.d} ok=${ok} foxHp=${await b.evalJs("NOVA_FOX3.state.hp")}`);
    if (ok) kills++;
    else await sleep(800);
  }
  log(`B7 gate ${label}: TIMEOUT`);
  return false;
}
try {
  await startPlay(b, log);
  await sleep(600);
  const pals = await b.evalJs("NOVA_FOX3.palettes()");
  const pcAsh = rootPcFromAccent(pals.ashfall.accent);
  const pcOrc = rootPcFromAccent(pals.orchid.accent);
  log(`B7 expected rootPc ashfall=${pcAsh} orchid=${pcOrc}`);
  await b.evalJs(`NOVA_FOX3.teleportTo(${SPOT.x}, ${SPOT.z})`); await sleep(700);

  // ---------- F-GAME-27 ----------
  let pass27 = false; const attemptInfo = [];
  for (let attempt = 1; attempt <= 2 && !pass27; attempt++) {
    await gateQuiet("F27-a" + attempt);
    await b.evalJs(`NOVA_FOX3.teleportTo(${SPOT.x}, ${SPOT.z})`); await sleep(400);
    const opened = await openRiftViaPanel(b, "ashfall", log);
    const tOpen = Date.now();
    const samples = [];
    while (Date.now() - tOpen < 14000) {
      const m = await b.evalJs(MUSIC);
      samples.push({ t: +(((Date.now() - tOpen) / 1000)).toFixed(2), motif: m.motif, state: m.state, battleOn: m.battleOn });
      await sleep(100);
    }
    const firstInBand = samples.find((s) => s.motif && s.motif.gainDb >= -18 && s.motif.gainDb <= -12);
    const win = bandWindow(samples, pcAsh, "ashfall", 6);
    const overdone = samples.some((s) => s.motif && s.motif.gainDb > -12);
    const wrongRoot = samples.some((s) => s.motif && s.motif.rootPc !== pcAsh);
    const battleSamples = samples.filter((s) => s.battleOn).length;
    attemptInfo.push({ attempt, opened, firstInBandAt: firstInBand ? firstInBand.t : null, win, overdone, wrongRoot, battleSamples });
    log(`B7 F27 attempt${attempt}: firstInBand=${JSON.stringify(firstInBand)} window=${JSON.stringify(win)} overdone=${overdone} wrongRoot=${wrongRoot} battleSamples=${battleSamples} gains=${JSON.stringify(samples.map((s) => (s.motif ? s.motif.gainDb : null)).filter((_, i) => i % 9 === 0))}`);
    pass27 = opened && !!win && !overdone && !wrongRoot;
  }
  log(`RESULT F-GAME-27 ${pass27 ? "PASS" : "FAIL"} attempts=${JSON.stringify(attemptInfo)} expectedRootPc=${pcAsh}`);

  // ---------- F-GAME-28 fold ----------
  const haveRift = await b.evalJs("NOVA_FOX3.portalState().open");
  if (!haveRift || !pass27) {
    await gateQuiet("F28-fold-setup");
    await b.evalJs(`NOVA_FOX3.teleportTo(${SPOT.x}, ${SPOT.z})`); await sleep(400);
    await openRiftViaPanel(b, "ashfall", log);
    const tW = Date.now();
    while (Date.now() - tW < 12000) { const m = await b.evalJs(MUSIC); if (m.motif && m.motif.gainDb >= -18 && !m.battleOn) break; await sleep(120); }
  }
  let tFold = null;
  const foldSamples = [];
  await b.keyDown("Shift", "ShiftLeft"); await b.keyDown("w", "KeyW");
  const tWalk = Date.now();
  while (Date.now() - tWalk < 40000) {
    const open = await b.evalJs("NOVA_FOX3.portalState().open");
    const m = await b.evalJs(MUSIC);
    foldSamples.push({ t: +(((Date.now() - tWalk) / 1000)).toFixed(2), open, motif: m.motif, battleOn: m.battleOn });
    if (!open && tFold === null) { tFold = Date.now(); log("B7 fold at walk t=" + ((tFold - tWalk) / 1000).toFixed(2)); }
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
  const pass28a = tFold !== null && settleLat !== null && settleLat <= 2.0 && preFoldPresent;
  log(`B7 F28 fold: preFold=${JSON.stringify(preFold)} settleLatencyS=${settleLat} boundS=2.0 motifPresentBeforeFold=${preFoldPresent}`);
  log(`RESULT F-GAME-28-fold ${pass28a ? "PASS" : "FAIL"} settleLatencyS=${settleLat}`);

  // ---------- F-GAME-28 retarget ----------
  await gateQuiet("F28-retarget");
  await b.evalJs(`NOVA_FOX3.teleportTo(${SPOT.x}, ${SPOT.z})`); await sleep(400);
  const opened2 = await openRiftViaPanel(b, "ashfall", log);
  let inBand = false;
  const tW2 = Date.now();
  while (Date.now() - tW2 < 12000) { const m = await b.evalJs(MUSIC); if (m.motif && m.motif.gainDb >= -18 && m.motif.gainDb <= -12 && m.motif.rootPc === pcAsh && !m.battleOn) { inBand = true; break; } await sleep(120); }
  log("B7 retarget precondition ashfall in band:", inBand);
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
  log(`B7 F28 retarget: samples=${reSamples.length} lastAshIdx=${lastAsh} firstOrcIdx=${firstOrc} interleaved=${interleaved} orchidWindow=${JSON.stringify(winOrc)} battleSamples=${reBattle} transitions=${JSON.stringify(transitions.slice(0, 18))}`);
  const pass28b = opened2 && inBand && opened3 && !interleaved && !!winOrc;
  log(`RESULT F-GAME-28-retarget ${pass28b ? "PASS" : "FAIL"} inBandBefore=${inBand} interleaved=${interleaved} orchidWindow=${JSON.stringify(winOrc)} battleSamples=${reBattle} expectedOrchidPc=${pcOrc}`);
  log(`RESULT F-GAME-28 ${pass28a && pass28b ? "PASS" : "FAIL"} fold=${pass28a} retarget=${pass28b}`);
  log("B7 errors:", JSON.stringify(b.errors.slice(0, 3)));
} catch (e) { log("B7 ERROR", e.message); }
b.close(); process.exit(0);
