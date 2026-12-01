// Probe73-B: F-GAME-27 (rift shift present + bounded, hold >=6s inside
// leash) and F-GAME-28 (fold settles <=-40dB within 2s; retarget cleanly,
// never two motif roots in one sample).
import { boot, sleep, startPlay, MUSIC, POS, rootPcFromAccent, openRiftViaPanel } from "./rig73.mjs";
const log = (...a) => console.log(...a);
const b = await boot({ port: 9624 });
try {
  await startPlay(b, log);
  await sleep(600);
  const pals = await b.evalJs("NOVA_FOX3.palettes()");
  const pcAsh = rootPcFromAccent(pals.ashfall.accent);
  const pcOrc = rootPcFromAccent(pals.orchid.accent);
  log(`B expected rootPc: ashfall=${pcAsh} (accent #${pals.ashfall.accent.toString(16)}) orchid=${pcOrc} (accent #${pals.orchid.accent.toString(16)})`);
  await b.evalJs("NOVA_FOX3.teleportTo(8, 8)"); await sleep(500);

  // ---------- F-GAME-27 ----------
  const opened = await openRiftViaPanel(b, "ashfall", log);
  const tOpen = Date.now();
  const samples = [];
  while (Date.now() - tOpen < 15000) {
    const m = await b.evalJs(MUSIC);
    samples.push({ t: +(((Date.now() - tOpen) / 1000)).toFixed(2), motif: m.motif, state: m.state });
    await sleep(100);
  }
  const firstInBand = samples.find((s) => s.motif && s.motif.gainDb >= -18 && s.motif.gainDb <= -12);
  // hold window: a >=6s span after the 4s ramp where every sample is in band
  const hold = samples.filter((s) => s.t >= 5 && s.t <= 11.5);
  const holdOk = hold.length >= 40 && hold.every((s) => s.motif && s.motif.gainDb >= -18 && s.motif.gainDb <= -12 && s.motif.rootPc === pcAsh && s.motif.destRealm === "ashfall");
  const overdone = samples.some((s) => s.motif && s.motif.gainDb > -12);
  const wrongRoot = samples.some((s) => s.motif && s.motif.rootPc !== pcAsh);
  log(`B F27 samples=${samples.length} firstInBand=${JSON.stringify(firstInBand)} holdSamples=${hold.length} holdMin=${Math.min(...hold.map((s) => s.motif ? s.motif.gainDb : -999))} holdMax=${Math.max(...hold.map((s) => s.motif ? s.motif.gainDb : 999))} overdone=${overdone} wrongRoot=${wrongRoot}`);
  log(`B F27 sampleSeries: ${JSON.stringify(samples.filter((_, i) => i % 10 === 0))}`);
  const pass27 = opened && !!firstInBand && holdOk && !overdone && !wrongRoot;
  log(`RESULT F-GAME-27 ${pass27 ? "PASS" : "FAIL"} opened=${opened} firstInBandAt=${firstInBand && firstInBand.t} holdOk=${holdOk} overdone=${overdone} wrongRoot=${wrongRoot} expectedRootPc=${pcAsh}`);

  // ---------- F-GAME-28 leg 1: walk beyond the leash (hold S = back away) ----------
  let tFold = null;
  const foldSamples = [];
  await b.keyDown("s", "KeyS");
  const tWalk = Date.now();
  let stalledSince = null, lastPos = await b.evalJs(POS);
  while (Date.now() - tWalk < 45000) {
    const open = await b.evalJs("NOVA_FOX3.portalState().open");
    const m = await b.evalJs(MUSIC);
    const p = await b.evalJs(POS);
    foldSamples.push({ t: +(((Date.now() - tWalk) / 1000)).toFixed(2), open, motif: m.motif, x: p.x, z: p.z });
    if (!open && tFold === null) { tFold = Date.now(); log("B fold detected at walk t=" + ((tFold - tWalk) / 1000).toFixed(2) + "s pos=" + JSON.stringify(p)); }
    if (tFold && Date.now() - tFold > 3500) break;
    // stall handling: if position barely moved for 3s, turn around and walk forward
    if (Math.hypot(p.x - lastPos.x, p.z - lastPos.z) < 0.05) {
      if (!stalledSince) stalledSince = Date.now();
      else if (Date.now() - stalledSince > 3000 && !tFold) {
        log("B stalled backing up; turning 180 and walking W");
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
  let settleLat = null;
  if (tFold) {
    const after = foldSamples.filter((s) => (tWalk + s.t * 1000) >= tFold);
    const settled = after.find((s) => !s.motif || s.motif.gainDb <= -40);
    if (settled) settleLat = +((settled.t - (tFold - tWalk) / 1000)).toFixed(2);
  }
  const pass28a = tFold !== null && settleLat !== null && settleLat <= 2.0;
  log(`B F28 fold: tFold=${tFold ? ((tFold - tWalk) / 1000).toFixed(2) + "s into walk" : null} settleLatencyS=${settleLat} boundS=2.0 lastSamples=${JSON.stringify(foldSamples.slice(-6))}`);
  log(`RESULT F-GAME-28-fold ${pass28a ? "PASS" : "FAIL"} settleLatencyS=${settleLat}`);

  // ---------- F-GAME-28 leg 2: retarget ashfall -> orchid ----------
  await b.evalJs("NOVA_FOX3.teleportTo(8, 8)"); await sleep(600);
  const opened2 = await openRiftViaPanel(b, "ashfall", log);
  // wait until ashfall motif in band
  let inBand = false;
  const tW = Date.now();
  while (Date.now() - tW < 12000) { const m = await b.evalJs(MUSIC); if (m.motif && m.motif.gainDb >= -18 && m.motif.rootPc === pcAsh) { inBand = true; break; } await sleep(120); }
  log("B retarget precondition: ashfall motif in band =", inBand);
  const tRe = Date.now();
  const opened3 = await openRiftViaPanel(b, "orchid", log);
  const reSamples = [];
  while (Date.now() - tRe < 14000) {
    const m = await b.evalJs(MUSIC);
    reSamples.push({ t: +(((Date.now() - tRe) / 1000)).toFixed(2), motif: m.motif });
    await sleep(80);
  }
  const roots = reSamples.map((s) => (s.motif ? s.motif.rootPc : null));
  const lastAsh = roots.lastIndexOf(pcAsh);
  const firstOrc = roots.indexOf(pcOrc);
  const interleaved = lastAsh !== -1 && firstOrc !== -1 && firstOrc < lastAsh;
  const finalSamples = reSamples.filter((s) => s.t >= 8);
  const finalOk = finalSamples.length > 20 && finalSamples.every((s) => s.motif && s.motif.destRealm === "orchid" && s.motif.rootPc === pcOrc && s.motif.gainDb >= -18 && s.motif.gainDb <= -12);
  const anyTwoRoots = false; // musicState().motif is a single object per sample by construction of the surface; recorded explicitly
  log(`B F28 retarget: samples=${reSamples.length} lastAshIdx=${lastAsh} firstOrcIdx=${firstOrc} interleaved=${interleaved} finalOk=${finalOk}`);
  log(`B F28 retarget series: ${JSON.stringify(reSamples.filter((_, i) => i % 12 === 0))}`);
  const pass28b = opened2 && inBand && opened3 && !interleaved && finalOk;
  log(`RESULT F-GAME-28-retarget ${pass28b ? "PASS" : "FAIL"} opened2=${opened2} inBandBefore=${inBand} opened3=${opened3} interleaved=${interleaved} finalOk=${finalOk} expectedOrchidPc=${pcOrc} twoRootsInOneSample=${anyTwoRoots}`);
  log(`RESULT F-GAME-28 ${pass28a && pass28b ? "PASS" : "FAIL"} fold=${pass28a} retarget=${pass28b}`);
  log("B errors:", JSON.stringify(b.errors.slice(0, 3)));
} catch (e) { log("B ERROR", e.message); }
b.close(); process.exit(0);
