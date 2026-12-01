// Probe73-D: F-GAME-31 (narration ducks whole music bus) then
// F-GAME-30 (fight swap on bar contract; sfx battleIns/Outs +1 exactly).
import { boot, sleep, startPlay, MUSIC, POS } from "./rig73.mjs";
const log = (...a) => console.log(...a);
const b = await boot({ port: 9626 });
const NARR = `(() => { const n = NOVA_FOX3.narration.state(); const m = NOVA_FOX3.musicState();
  return { speaking: n.speaking, pending: n.pending, ended: n.ended, skipped: n.skipped, duckDb: m.duckDb, busGain: m.busGain, trackId: m.trackId, state: m.state }; })()`;
try {
  await startPlay(b, log);
  // wait for spawn narration to drain so duck baseline is 0
  const drained0 = await b.waitFor("(() => { const n = NOVA_FOX3.narration.state(); return !n.speaking && n.pending.length === 0; })()", 90000, "spawn narration drain");
  await sleep(1200);
  const base = await b.evalJs(NARR);
  log("D baseline after spawn drain:", JSON.stringify(base), "drained0=", drained0);

  // ---------- F-GAME-31 ----------
  const id1 = "BEAT-pocket", id2 = "BEAT-stay";
  const ready = await b.evalJs(`({ a: NOVA_FOX3.narration.ready(${JSON.stringify(id1)}), b: NOVA_FOX3.narration.ready(${JSON.stringify(id2)}) })`);
  log("D beat ready:", JSON.stringify(ready));
  const tCall = Date.now();
  const played = await b.evalJs(`({ a: NOVA_FOX3.narration.play(${JSON.stringify(id1)}), b: NOVA_FOX3.narration.play(${JSON.stringify(id2)}) })`);
  log("D play() returns:", JSON.stringify(played));
  const samples = [];
  let tDrain = null;
  const tS = Date.now();
  while (Date.now() - tS < 90000) {
    const n = await b.evalJs(NARR);
    samples.push({ t: +(((Date.now() - tCall) / 1000)).toFixed(3), duckDb: n.duckDb, speaking: n.speaking, pending: n.pending });
    if (tDrain === null && samples.length > 3 && !n.speaking && n.pending.length === 0 && samples.some((s) => s.speaking === id1)) { tDrain = Date.now(); }
    if (tDrain && Date.now() - tDrain > 2500) break;
    await sleep(50);
  }
  const firstDuck = samples.find((s) => s.duckDb <= -6);
  const duckLatMs = firstDuck ? Math.round(firstDuck.t * 1000) : null;
  const duckMin = Math.min(...samples.map((s) => s.duckDb));
  let restoreLat = null;
  if (tDrain) {
    const after = samples.filter((s) => (tCall + s.t * 1000) >= tDrain);
    const hit = after.find((s) => s.duckDb === 0);
    if (hit) restoreLat = +(hit.t - (tDrain - tCall) / 1000).toFixed(3);
  }
  const speakSeq = [];
  for (const s of samples) if (s.speaking && speakSeq[speakSeq.length - 1] !== s.speaking) speakSeq.push(s.speaking);
  const finalNarr = await b.evalJs(NARR);
  const idx1 = finalNarr.ended.indexOf(id1), idx2 = finalNarr.ended.indexOf(id2);
  const orderOk = idx1 !== -1 && idx2 !== -1 && idx1 < idx2 && !finalNarr.skipped.includes(id1) && !finalNarr.skipped.includes(id2);
  log(`D F31: duckLatencyMs=${duckLatMs} boundMs=200 duckMinDb=${duckMin} drainAtS=${tDrain ? ((tDrain - tCall) / 1000).toFixed(2) : null} restoreLatencyS=${restoreLat} boundRestoreS=1.0 speakSeq=${JSON.stringify(speakSeq)} endedOrderOk=${orderOk} ended=${JSON.stringify(finalNarr.ended)} skipped=${JSON.stringify(finalNarr.skipped)}`);
  const pass31 = duckLatMs !== null && duckLatMs <= 200 && duckMin <= -6 && restoreLat !== null && restoreLat <= 1.0 && orderOk;
  log(`RESULT F-GAME-31 ${pass31 ? "PASS" : "FAIL"} duckLatencyMs=${duckLatMs} duckMinDb=${duckMin} restoreLatencyS=${restoreLat} orderOk=${orderOk}`);

  // ---------- F-GAME-30 ----------
  // Isolated surface monster id 7 at cell (55,9) -> blocks (111,19) in Nova.
  const before = await b.evalJs(MUSIC);
  log("D pre-fight music/battle:", JSON.stringify(before));
  const mon = await b.evalJs(`(() => { const m = NOVA_FOX3.sub.monsters.find(x => x.id === 7); return m ? { id: m.id, kind: m.kind, hp: m.hp, gx: m.gx, gy: m.gy, alive: m.alive, realmId: m.realmId } : null; })()`);
  log("D target monster:", JSON.stringify(mon));
  const bx = mon.gx * 2 + 1, bz = mon.gy * 2 + 1;
  await b.evalJs(`NOVA_FOX3.teleportTo(${bx}, ${bz + 16})`);
  await sleep(600);
  await b.evalJs("NOVA_FOX3.state.yaw = 0;");
  // Approach with held W, sampling battle/music at ~80ms.
  await b.keyDown("w", "KeyW");
  let tBattle = null;
  const appSamples = [];
  const tA = Date.now();
  while (Date.now() - tA < 40000) {
    const m = await b.evalJs(MUSIC);
    appSamples.push({ t: +(((Date.now() - tA) / 1000)).toFixed(2), battleOn: m.battleOn, state: m.state, trackId: m.trackId, pending: !!m.pendingSwap });
    if (m.battleOn) { tBattle = Date.now(); break; }
    await sleep(80);
  }
  log("D battleOn rise:", tBattle !== null, "approach samples:", appSamples.length);
  if (!tBattle) { log("RESULT F-GAME-30 FAIL battleOn never rose"); }
  else {
    // Keep close; sample the swap.
    const swapSamples = [];
    let tFightTrack = null, tFightState = null;
    const tF = Date.now();
    while (Date.now() - tF < 12000) {
      const m = await b.evalJs(MUSIC);
      swapSamples.push({ t: +(((Date.now() - tBattle) / 1000)).toFixed(2), state: m.state, trackId: m.trackId, pendingSwap: m.pendingSwap, battleOn: m.battleOn, ins: m.ins, outs: m.outs });
      if (m.state === "FIGHT" && tFightState === null) tFightState = Date.now();
      if (m.trackId === "11-monster-fight" && tFightTrack === null) { tFightTrack = Date.now(); break; }
      await sleep(80);
    }
    await b.keyUp("w", "KeyW");
    const FIGHT_BAR = 240 / 92, NOVA_BAR = 240 / 79;
    const boundIn = NOVA_BAR + FIGHT_BAR + 0.3;
    const trackLat = tFightTrack ? +(((tFightTrack - tBattle) / 1000)).toFixed(2) : null;
    const fullEst = trackLat !== null ? +(trackLat + FIGHT_BAR).toFixed(2) : null;
    log(`D F30 entry: tFightStateS=${tFightState ? ((tFightState - tBattle) / 1000).toFixed(2) : null} trackChangeLatencyS=${trackLat} fullLevelEstS=${fullEst} (trackChange + one fight bar ${FIGHT_BAR.toFixed(3)}) boundS=${boundIn.toFixed(3)} (nova bar ${NOVA_BAR.toFixed(3)} + fight bar + 0.3)`);
    log("D swap samples:", JSON.stringify(swapSamples.filter((_, i) => i % 6 === 0)));
    // Kill the monster with real F strikes while staying in range.
    let killed = false;
    const tK = Date.now();
    while (Date.now() - tK < 45000) {
      const mm = await b.evalJs(`(() => { const m = NOVA_FOX3.sub.monsters.find(x => x.id === 7); return m ? { alive: m.alive, hp: m.hp, hurtSeq: m.hurtSeq || 0 } : null; })()`);
      if (!mm || !mm.alive) { killed = true; break; }
      // face + close distance if needed
      const p = await b.evalJs(POS);
      const d = Math.hypot(bx - p.x, bz - p.z);
      if (d > 3) { await b.evalJs(`NOVA_FOX3.teleportTo(${bx}, ${bz + 2})`); await b.evalJs("NOVA_FOX3.state.yaw = 0;"); await sleep(250); }
      await b.key("f", "KeyF", 70);
      await sleep(220);
    }
    log("D monster killed:", killed);
    // Sample the restore.
    let tFall = null, tRestoreTrack = null;
    const rs = [];
    const tR = Date.now();
    while (Date.now() - tR < 20000) {
      const m = await b.evalJs(MUSIC);
      rs.push({ t: +(((Date.now() - tR) / 1000)).toFixed(2), battleOn: m.battleOn, state: m.state, trackId: m.trackId, pending: !!m.pendingSwap, ins: m.ins, outs: m.outs });
      if (!m.battleOn && tFall === null) tFall = Date.now();
      if (tFall && m.state === "BASE" && m.trackId === "01-nova-prime" && !m.pendingSwap) { tRestoreTrack = Date.now(); break; }
      await sleep(80);
    }
    const restoreLat = (tFall && tRestoreTrack) ? +(((tRestoreTrack - tFall) / 1000)).toFixed(2) : null;
    const restoreFullEst = restoreLat !== null ? +(restoreLat + FIGHT_BAR).toFixed(2) : null;
    const boundOut = FIGHT_BAR + FIGHT_BAR + 0.3;
    const after = await b.evalJs(MUSIC);
    const insDelta = after.ins - before.ins, outsDelta = after.outs - before.outs;
    log(`D F30 exit: battleFallFound=${!!tFall} restoreTrackLatencyS=${restoreLat} restoreFullEstS=${restoreFullEst} (trackChange + one fight bar) boundOutS=${boundOut.toFixed(3)} (fight bar + fight bar + 0.3) insDelta=${insDelta} outsDelta=${outsDelta} after=${JSON.stringify(after)}`);
    log("D restore samples:", JSON.stringify(rs.filter((_, i) => i % 6 === 0)));
    const pass30 = fullEst !== null && fullEst <= boundIn && restoreFullEst !== null && restoreFullEst <= boundIn && insDelta === 1 && outsDelta === 1;
    log(`RESULT F-GAME-30 ${pass30 ? "PASS" : "FAIL"} entryFullEstS=${fullEst} boundInS=${boundIn.toFixed(3)} restoreFullEstS=${restoreFullEst} restoreBoundUsedS=${boundIn.toFixed(3)} (stricter fight-bar bound ${boundOut.toFixed(3)}: ${restoreFullEst !== null && restoreFullEst <= boundOut ? "also within" : "exceeds"}) insDelta=${insDelta} outsDelta=${outsDelta}`);
  }
  log("D errors:", JSON.stringify(b.errors.slice(0, 3)));
} catch (e) { log("D ERROR", e.message); }
b.close(); process.exit(0);
