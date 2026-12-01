// Probe73-B2: F-GAME-27 + F-GAME-28 re-run at a monster-distant spot in
// Nova (the Arrival run was interrupted by a monster closing to fight
// range of the stationary fox — FIGHT suppression, per design §3).
// Spot is chosen from the live monster list: maximize nearest-monster
// distance. All rift work via the realms panel; fold by walking (S/W).
import { boot, sleep, startPlay, MUSIC, POS, rootPcFromAccent, openRiftViaPanel } from "./rig73.mjs";
const log = (...a) => console.log(...a);
const b = await boot({ port: 9628 });
try {
  await startPlay(b, log);
  await sleep(600);
  const pals = await b.evalJs("NOVA_FOX3.palettes()");
  const pcAsh = rootPcFromAccent(pals.ashfall.accent);
  const pcOrc = rootPcFromAccent(pals.orchid.accent);
  const mons = await b.evalJs("NOVA_FOX3.monstersNear()");
  const mpos = mons.map((m) => ({ id: m.id, bx: m.gx * 2 + 1, bz: m.gy * 2 + 1 }));
  let best = null;
  for (let x = -120; x <= 220; x += 8) for (let z = -120; z <= 220; z += 8) {
    const d = Math.min(...mpos.map((m) => Math.hypot(m.bx - x, m.bz - z)));
    if (!best || d > best.d) best = { x, z, d };
  }
  log(`B2 monsters=${JSON.stringify(mpos)} chosen spot=${JSON.stringify(best)} expectedPc ashfall=${pcAsh} orchid=${pcOrc}`);
  await b.evalJs(`NOVA_FOX3.teleportTo(${best.x}, ${best.z})`);
  await sleep(700);
  log("B2 at spot:", JSON.stringify(await b.evalJs(POS)));

  // ---------- F-GAME-27 ----------
  const opened = await openRiftViaPanel(b, "ashfall", log);
  const tOpen = Date.now();
  const samples = [];
  while (Date.now() - tOpen < 14000) {
    const m = await b.evalJs(MUSIC);
    samples.push({ t: +(((Date.now() - tOpen) / 1000)).toFixed(2), motif: m.motif, state: m.state, battleOn: m.battleOn });
    await sleep(100);
  }
  const anyFight = samples.some((s) => s.battleOn || s.state === "FIGHT");
  const firstInBand = samples.find((s) => s.motif && s.motif.gainDb >= -18 && s.motif.gainDb <= -12);
  const hold = samples.filter((s) => s.t >= 5 && s.t <= 11.5);
  const holdOk = hold.length >= 40 && hold.every((s) => s.motif && s.motif.gainDb >= -18 && s.motif.gainDb <= -12 && s.motif.rootPc === pcAsh && s.motif.destRealm === "ashfall" && s.state === "BASE");
  const overdone = samples.some((s) => s.motif && s.motif.gainDb > -12);
  const wrongRoot = samples.some((s) => s.motif && s.motif.rootPc !== pcAsh);
  const gains = samples.map((s) => (s.motif ? s.motif.gainDb : null));
  log(`B2 F27 samples=${samples.length} anyFight=${anyFight} firstInBand=${JSON.stringify(firstInBand)} holdSamples=${hold.length} holdGains=${JSON.stringify(hold.map((s) => s.motif && s.motif.gainDb))} overdone=${overdone} wrongRoot=${wrongRoot}`);
  const pass27 = opened && !!firstInBand && holdOk && !overdone && !wrongRoot && !anyFight;
  log(`RESULT F-GAME-27 ${pass27 ? "PASS" : "FAIL"} opened=${opened} firstInBandAt=${firstInBand && firstInBand.t} holdOk=${holdOk} anyFight=${anyFight} expectedRootPc=${pcAsh} gainSeries=${JSON.stringify(gains.filter((_, i) => i % 10 === 0))}`);

  // ---------- F-GAME-28 fold ----------
  let tFold = null;
  const foldSamples = [];
  await b.keyDown("s", "KeyS");
  const tWalk = Date.now();
  let stalledSince = null, lastPos = await b.evalJs(POS);
  while (Date.now() - tWalk < 45000) {
    const open = await b.evalJs("NOVA_FOX3.portalState().open");
    const m = await b.evalJs(MUSIC);
    const p = await b.evalJs(POS);
    foldSamples.push({ t: +(((Date.now() - tWalk) / 1000)).toFixed(2), open, motif: m.motif, battleOn: m.battleOn, x: p.x, z: p.z });
    if (!open && tFold === null) { tFold = Date.now(); log("B2 fold at walk t=" + ((tFold - tWalk) / 1000).toFixed(2)); }
    if (tFold && Date.now() - tFold > 3500) break;
    if (Math.hypot(p.x - lastPos.x, p.z - lastPos.z) < 0.05) {
      if (!stalledSince) stalledSince = Date.now();
      else if (Date.now() - stalledSince > 3000 && !tFold) {
        await b.keyUp("s", "KeyS");
        await b.evalJs("NOVA_FOX3.state.yaw += Math.PI;");
        await b.keyDown("w", "KeyW");
        stalledSince = null;
      }
    } else stalledSince = null;
    lastPos = p;
    await sleep(120);
  }
  await b.keyUp("s", "KeyS"); await b.keyUp("w", "KeyW");
  const preFoldMotif = foldSamples.filter((s) => tFold && (tWalk + s.t * 1000) < tFold).slice(-3);
  let settleLat = null;
  if (tFold) {
    const after = foldSamples.filter((s) => (tWalk + s.t * 1000) >= tFold);
    const settled = after.find((s) => !s.motif || s.motif.gainDb <= -40);
    if (settled) settleLat = +(settled.t - (tFold - tWalk) / 1000).toFixed(2);
  }
  const foldBattle = foldSamples.some((s) => s.battleOn);
  const pass28a = tFold !== null && settleLat !== null && settleLat <= 2.0 && !foldBattle;
  log(`B2 F28 fold: preFoldMotif=${JSON.stringify(preFoldMotif)} settleLatencyS=${settleLat} boundS=2.0 battleDuring=${foldBattle} samples=${foldSamples.length}`);
  log(`RESULT F-GAME-28-fold ${pass28a ? "PASS" : "FAIL"} settleLatencyS=${settleLat}`);

  // ---------- F-GAME-28 retarget ----------
  await b.evalJs(`NOVA_FOX3.teleportTo(${best.x}, ${best.z})`); await sleep(700);
  const opened2 = await openRiftViaPanel(b, "ashfall", log);
  let inBand = false;
  const tW = Date.now();
  while (Date.now() - tW < 12000) { const m = await b.evalJs(MUSIC); if (m.motif && m.motif.gainDb >= -18 && m.motif.gainDb <= -12 && m.motif.rootPc === pcAsh && !m.battleOn) { inBand = true; break; } await sleep(120); }
  log("B2 retarget precondition ashfall in band:", inBand);
  const tRe = Date.now();
  const opened3 = await openRiftViaPanel(b, "orchid", log);
  const reSamples = [];
  while (Date.now() - tRe < 14000) {
    const m = await b.evalJs(MUSIC);
    reSamples.push({ t: +(((Date.now() - tRe) / 1000)).toFixed(2), motif: m.motif, battleOn: m.battleOn });
    await sleep(80);
  }
  const roots = reSamples.map((s) => (s.motif ? s.motif.rootPc : null));
  const lastAsh = roots.lastIndexOf(pcAsh);
  const firstOrc = roots.indexOf(pcOrc);
  const interleaved = lastAsh !== -1 && firstOrc !== -1 && firstOrc < lastAsh;
  const reBattle = reSamples.some((s) => s.battleOn);
  const finalSamples = reSamples.filter((s) => s.t >= 9);
  const finalOk = finalSamples.length > 20 && finalSamples.every((s) => s.motif && s.motif.destRealm === "orchid" && s.motif.rootPc === pcOrc && s.motif.gainDb >= -18 && s.motif.gainDb <= -12);
  const transitions = [];
  let prev = undefined;
  for (const s of reSamples) { const key = s.motif ? `${s.motif.destRealm}:${s.motif.rootPc}:${s.motif.gainDb}` : "null"; if (key !== prev) { transitions.push({ t: s.t, key }); prev = key; } }
  log(`B2 F28 retarget: samples=${reSamples.length} lastAshIdx=${lastAsh} firstOrcIdx=${firstOrc} interleaved=${interleaved} battleDuring=${reBattle} finalOk=${finalOk} transitions=${JSON.stringify(transitions)}`);
  const pass28b = opened2 && inBand && opened3 && !interleaved && finalOk && !reBattle;
  log(`RESULT F-GAME-28-retarget ${pass28b ? "PASS" : "FAIL"} inBandBefore=${inBand} interleaved=${interleaved} finalOk=${finalOk} battleDuring=${reBattle}`);
  log(`RESULT F-GAME-28 ${pass28a && pass28b ? "PASS" : "FAIL"} fold=${pass28a} retarget=${pass28b}`);
  log("B2 errors:", JSON.stringify(b.errors.slice(0, 3)));
} catch (e) { log("B2 ERROR", e.message); }
b.close(); process.exit(0);
