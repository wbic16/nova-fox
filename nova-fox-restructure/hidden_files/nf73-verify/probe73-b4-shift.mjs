// Probe73-B4: F-GAME-27 + F-GAME-28 with the fox kiting in a running
// square inside the leash (Shift+W/D/S/A legs), because a stationary
// fox is reached by converging engaged monsters within ~3s anywhere
// in Nova (diag probe73-b3). Timestamps: tClick = the panel-row click
// that establishes the rift.
import { boot, sleep, startPlay, MUSIC, POS, rootPcFromAccent } from "./rig73.mjs";
const log = (...a) => console.log(...a);
const b = await boot({ port: 9630 });
async function panelClick(dest) {
  await b.key("m", "KeyM"); await sleep(800);
  const row = await b.evalJs(`(() => { const el = document.querySelector('[data-portal="${dest}"]'); if (!el) return null;
    const r = el.getBoundingClientRect(); return { x: r.left + r.width/2, y: r.top + r.height/2 }; })()`);
  if (!row) return null;
  const tClick = Date.now();
  await b.mouseClick(row.x, row.y);
  await sleep(400);
  return tClick;
}
// Run a square (W,D,S,A legs) while sampling MUSIC every ~100ms.
async function kiteSample(durationMs, tRef) {
  const samples = [];
  const legs = [["w", "KeyW"], ["d", "KeyD"], ["s", "KeyS"], ["a", "KeyA"]];
  await b.keyDown("Shift", "ShiftLeft");
  const t0 = Date.now();
  let leg = 0, legStart = Date.now();
  await b.keyDown(legs[0][0], legs[0][1]);
  while (Date.now() - t0 < durationMs) {
    const m = await b.evalJs(MUSIC);
    samples.push({ t: +(((Date.now() - tRef) / 1000)).toFixed(2), motif: m.motif, state: m.state, battleOn: m.battleOn, trackId: m.trackId });
    if (Date.now() - legStart > 1050) {
      await b.keyUp(legs[leg][0], legs[leg][1]);
      leg = (leg + 1) % 4; legStart = Date.now();
      await b.keyDown(legs[leg][0], legs[leg][1]);
    }
    await sleep(95);
  }
  await b.keyUp(legs[leg][0], legs[leg][1]);
  await b.keyUp("Shift", "ShiftLeft");
  return samples;
}
try {
  await startPlay(b, log);
  await sleep(600);
  const pals = await b.evalJs("NOVA_FOX3.palettes()");
  const pcAsh = rootPcFromAccent(pals.ashfall.accent);
  const pcOrc = rootPcFromAccent(pals.orchid.accent);
  log(`B4 expected rootPc ashfall=${pcAsh} orchid=${pcOrc}`);
  await b.evalJs("NOVA_FOX3.teleportTo(216, -120)"); await sleep(700);

  // ---------- F-GAME-27 ----------
  const tClick = await panelClick("ashfall");
  log("B4 portal:", JSON.stringify(await b.evalJs("NOVA_FOX3.portalState()")));
  const samples = await kiteSample(15000, tClick);
  const anyFight = samples.some((s) => s.battleOn);
  const firstInBand = samples.find((s) => s.motif && s.motif.gainDb >= -18 && s.motif.gainDb <= -12);
  // find a >=6s all-in-band BASE window
  let winStart = null;
  for (let i = 0; i < samples.length; i++) {
    if (samples[i].motif && samples[i].motif.gainDb >= -18 && samples[i].motif.gainDb <= -12 && samples[i].motif.rootPc === pcAsh && samples[i].state === "BASE" && !samples[i].battleOn) {
      let j = i;
      while (j < samples.length && samples[j].motif && samples[j].motif.gainDb >= -18 && samples[j].motif.gainDb <= -12 && samples[j].motif.rootPc === pcAsh && samples[j].state === "BASE" && !samples[j].battleOn) j++;
      if (samples[j - 1].t - samples[i].t >= 6) { winStart = samples[i]; break; }
    }
  }
  const overdone = samples.some((s) => s.motif && s.motif.gainDb > -12);
  const wrongRoot = samples.some((s) => s.motif && s.motif.rootPc !== pcAsh);
  const steady = samples.filter((s) => s.t >= 6).map((s) => (s.motif ? s.motif.gainDb : null));
  log(`B4 F27 samples=${samples.length} anyFight=${anyFight} firstInBand=${JSON.stringify(firstInBand)} windowStart=${JSON.stringify(winStart)} overdone=${overdone} wrongRoot=${wrongRoot} steadyGains=${JSON.stringify(steady.filter((_, i) => i % 8 === 0))}`);
  const pass27 = !!winStart && !overdone && !wrongRoot;
  log(`RESULT F-GAME-27 ${pass27 ? "PASS" : "FAIL"} firstInBandAtS=${firstInBand && firstInBand.t} holdWindowStartS=${winStart && winStart.t} anyFightDuringKite=${anyFight} overdone=${overdone} wrongRoot=${wrongRoot} expectedRootPc=${pcAsh}`);

  // ---------- F-GAME-28 fold: run straight north away from the ring ----------
  let tFold = null;
  const foldSamples = [];
  await b.keyDown("Shift", "ShiftLeft"); await b.keyDown("w", "KeyW");
  const tWalk = Date.now();
  while (Date.now() - tWalk < 40000) {
    const open = await b.evalJs("NOVA_FOX3.portalState().open");
    const m = await b.evalJs(MUSIC);
    foldSamples.push({ t: +(((Date.now() - tWalk) / 1000)).toFixed(2), open, motif: m.motif, battleOn: m.battleOn });
    if (!open && tFold === null) { tFold = Date.now(); log("B4 fold at walk t=" + ((tFold - tWalk) / 1000).toFixed(2)); }
    if (tFold && Date.now() - tFold > 3500) break;
    await sleep(110);
  }
  await b.keyUp("w", "KeyW"); await b.keyUp("Shift", "ShiftLeft");
  const preFold = foldSamples.filter((s) => tFold && (tWalk + s.t * 1000) < tFold).slice(-4);
  let settleLat = null;
  if (tFold) {
    const after = foldSamples.filter((s) => (tWalk + s.t * 1000) >= tFold);
    const settled = after.find((s) => !s.motif || s.motif.gainDb <= -40);
    if (settled) settleLat = +(settled.t - (tFold - tWalk) / 1000).toFixed(2);
  }
  const foldBattle = foldSamples.some((s) => s.battleOn);
  const pass28a = tFold !== null && settleLat !== null && settleLat <= 2.0;
  log(`B4 F28 fold: preFoldSamples=${JSON.stringify(preFold)} settleLatencyS=${settleLat} boundS=2.0 battleDuringWalk=${foldBattle}`);
  log(`RESULT F-GAME-28-fold ${pass28a ? "PASS" : "FAIL"} settleLatencyS=${settleLat} (motif was ${preFold.length && preFold[preFold.length - 1].motif ? "present at " + JSON.stringify(preFold[preFold.length - 1].motif) : "ABSENT"} immediately before fold; battleDuringWalk=${foldBattle})`);

  // ---------- F-GAME-28 retarget (kiting) ----------
  await b.evalJs("NOVA_FOX3.teleportTo(216, -120)"); await sleep(700);
  const tClick2 = await panelClick("ashfall");
  const pre = await kiteSample(9000, tClick2);
  const preOk = pre.some((s) => s.motif && s.motif.gainDb >= -18 && s.motif.gainDb <= -12 && s.motif.rootPc === pcAsh);
  log(`B4 retarget precondition (ashfall in band while kiting): ${preOk}; last pre=${JSON.stringify(pre.slice(-2))}`);
  const tClick3 = await panelClick("orchid");
  const reSamples = await kiteSample(15000, tClick3);
  const roots = reSamples.map((s) => (s.motif ? s.motif.rootPc : null));
  const lastAsh = roots.lastIndexOf(pcAsh);
  const firstOrc = roots.indexOf(pcOrc);
  const interleaved = lastAsh !== -1 && firstOrc !== -1 && firstOrc < lastAsh;
  const transitions = [];
  let prev = undefined;
  for (const s of reSamples) { const key = s.motif ? `${s.motif.destRealm}:${s.motif.rootPc}:${s.motif.gainDb}` : "null"; if (key !== prev) { transitions.push({ t: s.t, key }); prev = key; } }
  const late = reSamples.filter((s) => s.t >= 9 && s.state === "BASE" && !s.battleOn);
  const lateOk = late.length >= 25 && late.every((s) => s.motif && s.motif.destRealm === "orchid" && s.motif.rootPc === pcOrc && s.motif.gainDb >= -18 && s.motif.gainDb <= -12);
  const reBattle = reSamples.some((s) => s.battleOn);
  log(`B4 F28 retarget: samples=${reSamples.length} lastAshIdx=${lastAsh} firstOrcIdx=${firstOrc} interleaved=${interleaved} battleSamples=${reSamples.filter((s) => s.battleOn).length} lateBaseSamples=${late.length} lateOk=${lateOk} transitions=${JSON.stringify(transitions.slice(0, 14))}`);
  const pass28b = preOk && !interleaved && lateOk;
  log(`RESULT F-GAME-28-retarget ${pass28b ? "PASS" : "FAIL"} preInBand=${preOk} interleaved=${interleaved} lateOk=${lateOk} battleDuring=${reBattle}`);
  log(`RESULT F-GAME-28 ${pass28a && pass28b ? "PASS" : "FAIL"} fold=${pass28a} retarget=${pass28b}`);
  log("B4 errors:", JSON.stringify(b.errors.slice(0, 3)));
} catch (e) { log("B4 ERROR", e.message); }
b.close(); process.exit(0);
