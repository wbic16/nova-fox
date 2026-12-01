// Probe73-E: F-GAME-32 — priority: with a rift standing, a fight silences
// the shift for the fight's whole span; fight ends with the link standing
// -> motif ramps back into [-18,-12].
import { boot, sleep, startPlay, MUSIC, POS, rootPcFromAccent, openRiftViaPanel } from "./rig73.mjs";
const log = (...a) => console.log(...a);
const b = await boot({ port: 9627 });
try {
  await startPlay(b, log);
  await sleep(600);
  const pals = await b.evalJs("NOVA_FOX3.palettes()");
  const pcAsh = rootPcFromAccent(pals.ashfall.accent);
  log("E expected ashfall rootPc:", pcAsh);
  // Monster id 7 at blocks (111,19). Stand 18 blocks south of it.
  const mon = await b.evalJs(`(() => { const m = NOVA_FOX3.sub.monsters.find(x => x.id === 7); return m ? { id: m.id, hp: m.hp, gx: m.gx, gy: m.gy, alive: m.alive } : null; })()`);
  const bx = mon.gx * 2 + 1, bz = mon.gy * 2 + 1;
  log("E monster:", JSON.stringify(mon), "blocks:", bx, bz);
  await b.evalJs(`NOVA_FOX3.teleportTo(${bx}, ${bz + 18})`);
  await sleep(700);
  const opened = await openRiftViaPanel(b, "ashfall", log);
  // Ramp phase: keep distance 13..22 from the monster (retreat with S if
  // it closes) while sampling motif until in band.
  let inBandAt = null;
  const t0 = Date.now();
  const rampSamples = [];
  while (Date.now() - t0 < 25000) {
    const m = await b.evalJs(MUSIC);
    const p = await b.evalJs(POS);
    const d = Math.hypot(bx - p.x, bz - p.z);
    rampSamples.push({ t: +(((Date.now() - t0) / 1000)).toFixed(2), motif: m.motif, battleOn: m.battleOn, dist: +d.toFixed(1) });
    if (m.motif && m.motif.gainDb >= -18 && m.motif.gainDb <= -12 && m.motif.rootPc === pcAsh && !m.battleOn) { inBandAt = Date.now(); break; }
    if (d < 13.5 && !m.battleOn) { await b.keyDown("s", "KeyS"); await sleep(350); await b.keyUp("s", "KeyS"); }
    await sleep(120);
  }
  log(`E motif in band before fight: ${inBandAt !== null} samples=${rampSamples.length} last=${JSON.stringify(rampSamples.slice(-3))}`);
  if (!inBandAt) { log("RESULT F-GAME-32 FAIL motif never reached band before fight"); b.close(); process.exit(0); }
  // Approach the monster (face north, yaw=0, hold W) until battleOn.
  await b.evalJs("NOVA_FOX3.state.yaw = 0;");
  await b.keyDown("w", "KeyW");
  let tBattle = null;
  const tA = Date.now();
  while (Date.now() - tA < 40000) {
    const m = await b.evalJs(MUSIC);
    if (m.battleOn) { tBattle = Date.now(); break; }
    await sleep(80);
  }
  await b.keyUp("w", "KeyW");
  log("E battleOn rise:", tBattle !== null);
  if (!tBattle) { log("RESULT F-GAME-32 FAIL battleOn never rose"); b.close(); process.exit(0); }
  // Fight span: sample motif for ~6s while staying in range (no strikes
  // yet — the fight stays live while the monster lives within 12).
  const fightSamples = [];
  const tF = Date.now();
  while (Date.now() - tF < 6000) {
    const m = await b.evalJs(MUSIC);
    fightSamples.push({ t: +(((Date.now() - tBattle) / 1000)).toFixed(2), motif: m.motif, state: m.state, battleOn: m.battleOn, trackId: m.trackId });
    await sleep(90);
  }
  const motifSilent = fightSamples.length > 20 && fightSamples.every((s) => !s.motif || s.motif.gainDb <= -40);
  log(`E fight samples=${fightSamples.length} motifSilentThroughout=${motifSilent} distinctMotif=${JSON.stringify([...new Set(fightSamples.map((s) => JSON.stringify(s.motif)))])} states=${JSON.stringify([...new Set(fightSamples.map((s) => s.state))])}`);
  // End the fight: kill the monster with real F strikes.
  let killed = false;
  const tK = Date.now();
  while (Date.now() - tK < 45000) {
    const mm = await b.evalJs(`(() => { const m = NOVA_FOX3.sub.monsters.find(x => x.id === 7); return m ? { alive: m.alive, hp: m.hp } : null; })()`);
    if (!mm || !mm.alive) { killed = true; break; }
    const p = await b.evalJs(POS);
    const d = Math.hypot(bx - p.x, bz - p.z);
    if (d > 3) { await b.evalJs(`NOVA_FOX3.teleportTo(${bx}, ${bz + 2})`); await b.evalJs("NOVA_FOX3.state.yaw = 0;"); await sleep(250); }
    await b.key("f", "KeyF", 70);
    await sleep(220);
  }
  log("E monster killed:", killed);
  let tFall = null;
  const tR = Date.now();
  while (Date.now() - tR < 20000) {
    const m = await b.evalJs(MUSIC);
    if (!m.battleOn) { tFall = Date.now(); break; }
    await sleep(80);
  }
  const linkStanding = await b.evalJs("NOVA_FOX3.portalState()");
  log("E battleOn fell:", !!tFall, "portalState after fight:", JSON.stringify(linkStanding));
  // Motif return: sample up to 12s for in-band ashfall motif.
  let returnAt = null, returnSample = null;
  if (tFall) {
    const tP = Date.now();
    while (Date.now() - tP < 14000) {
      const m = await b.evalJs(MUSIC);
      if (m.motif && m.motif.destRealm === "ashfall" && m.motif.rootPc === pcAsh && m.motif.gainDb >= -18 && m.motif.gainDb <= -12) { returnAt = Date.now(); returnSample = m.motif; break; }
      await sleep(100);
    }
  }
  const returnLat = (tFall && returnAt) ? +(((returnAt - tFall) / 1000)).toFixed(2) : null;
  log(`E motif return: latencyS=${returnLat} sample=${JSON.stringify(returnSample)}`);
  const pass32 = motifSilent && killed && !!tFall && !!(linkStanding && linkStanding.open) && returnAt !== null;
  log(`RESULT F-GAME-32 ${pass32 ? "PASS" : "FAIL"} motifInBandBefore=${!!inBandAt} motifSilentDuringFight=${motifSilent} killed=${killed} linkStandingAfter=${!!(linkStanding && linkStanding.open)} motifReturnLatencyS=${returnLat} motifReturn=${JSON.stringify(returnSample)}`);
  log("E errors:", JSON.stringify(b.errors.slice(0, 3)));
} catch (e) { log("E ERROR", e.message); }
b.close(); process.exit(0);
