// Probe73-D2: F-GAME-31 (narration duck) then F-GAME-30 (fight swap on
// its bar contract) against the most isolated surface monster in Nova,
// so the fight is a single battleOn cycle (ins/outs +1 exactly).
import { boot, sleep, startPlay, MUSIC, POS } from "./rig73.mjs";
const log = (...a) => console.log(...a);
const b = await boot({ port: 9634 });
const NARR = `(() => { const n = NOVA_FOX3.narration.state(); const m = NOVA_FOX3.musicState();
  return { speaking: n.speaking, pending: n.pending, ended: n.ended, skipped: n.skipped, duckDb: m.duckDb, busGain: m.busGain, trackId: m.trackId, state: m.state }; })()`;
try {
  await startPlay(b, log);
  const drained0 = await b.waitFor("(() => { const n = NOVA_FOX3.narration.state(); return !n.speaking && n.pending.length === 0; })()", 90000, "spawn narration drain");
  await sleep(1200);
  const base = await b.evalJs(NARR);
  log("D2 baseline after spawn drain:", JSON.stringify(base), "drained0=", drained0);

  // ---------- F-GAME-31 ----------
  const id1 = "BEAT-pocket", id2 = "BEAT-stay";
  const ready = await b.evalJs(`({ a: NOVA_FOX3.narration.ready(${JSON.stringify(id1)}), b: NOVA_FOX3.narration.ready(${JSON.stringify(id2)}) })`);
  log("D2 beat ready:", JSON.stringify(ready));
  const tCall = Date.now();
  const played = await b.evalJs(`({ a: NOVA_FOX3.narration.play(${JSON.stringify(id1)}), b: NOVA_FOX3.narration.play(${JSON.stringify(id2)}) })`);
  log("D2 play() returns:", JSON.stringify(played));
  const samples = [];
  let tDrain = null;
  const tS = Date.now();
  while (Date.now() - tS < 90000) {
    const n = await b.evalJs(NARR);
    samples.push({ t: +(((Date.now() - tCall) / 1000)).toFixed(3), duckDb: n.duckDb, speaking: n.speaking, pending: n.pending, mstate: n.state });
    if (tDrain === null && samples.length > 3 && !n.speaking && n.pending.length === 0 && samples.some((s) => s.speaking === id1)) tDrain = Date.now();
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
  log(`D2 F31: duckLatencyMs=${duckLatMs} boundMs=200 duckMinDb=${duckMin} drainAtS=${tDrain ? ((tDrain - tCall) / 1000).toFixed(2) : null} restoreLatencyS=${restoreLat} boundRestoreS=1.0 speakSeq=${JSON.stringify(speakSeq)} ended=${JSON.stringify(finalNarr.ended)} skipped=${JSON.stringify(finalNarr.skipped)}`);
  const pass31 = duckLatMs !== null && duckLatMs <= 200 && duckMin <= -6 && restoreLat !== null && restoreLat <= 1.0 && orderOk;
  log(`RESULT F-GAME-31 ${pass31 ? "PASS" : "FAIL"} duckLatencyMs=${duckLatMs} duckMinDb=${duckMin} restoreLatencyS=${restoreLat} orderOk=${orderOk}`);

  // ---------- F-GAME-30 ----------
  // Most isolated surface monster in Nova (max nearest-neighbour distance).
  const pick = await b.evalJs(`(() => { const ms = NOVA_FOX3.sub.monsters.filter(m => m.alive && m.realmId === "nova" && m.kind === "surface");
    let best = null;
    for (const m of ms) { const bx = m.gx*2+1, bz = m.gy*2+1;
      const nn = Math.min(...ms.filter(o => o !== m).map(o => Math.hypot(o.gx*2+1 - bx, o.gy*2+1 - bz)));
      if (!best || nn > best.nn) best = { id: m.id, hp: m.hp, bx, bz, nn: +nn.toFixed(1) }; }
    return best; })()`);
  log("D2 isolated monster:", JSON.stringify(pick));
  const before = await b.evalJs(MUSIC);
  log("D2 pre-fight:", JSON.stringify(before));
  await b.evalJs(`NOVA_FOX3.teleportTo(${pick.bx}, ${pick.bz + 16})`);
  await sleep(600);
  await b.evalJs("NOVA_FOX3.state.yaw = 0;");
  await b.keyDown("w", "KeyW");
  let tBattle = null;
  const tA = Date.now();
  while (Date.now() - tA < 40000) {
    const m = await b.evalJs(MUSIC);
    if (m.battleOn) { tBattle = Date.now(); break; }
    await sleep(80);
  }
  log("D2 battleOn rise:", tBattle !== null);
  if (!tBattle) { log("RESULT F-GAME-30 FAIL battleOn never rose"); }
  else {
    const swapSamples = [];
    let tFightTrack = null;
    const tF = Date.now();
    while (Date.now() - tF < 12000) {
      const m = await b.evalJs(MUSIC);
      swapSamples.push({ t: +(((Date.now() - tBattle) / 1000)).toFixed(2), state: m.state, trackId: m.trackId, pendingSwap: m.pendingSwap, battleOn: m.battleOn });
      if (m.trackId === "11-monster-fight") { tFightTrack = Date.now(); break; }
      await sleep(80);
    }
    await b.keyUp("w", "KeyW");
    const FIGHT_BAR = 240 / 92, NOVA_BAR = 240 / 79;
    const boundIn = NOVA_BAR + FIGHT_BAR + 0.3;
    const trackLat = tFightTrack ? +(((tFightTrack - tBattle) / 1000)).toFixed(2) : null;
    const fullEst = trackLat !== null ? +(trackLat + FIGHT_BAR).toFixed(2) : null;
    log(`D2 F30 entry: trackChangeLatencyS=${trackLat} fullLevelEstS=${fullEst} (trackChange + fight bar ${FIGHT_BAR.toFixed(3)}) boundS=${boundIn.toFixed(3)} swapSamples=${JSON.stringify(swapSamples.filter((_, i) => i % 5 === 0))}`);
    // Kill the target monster (re-positioning strikes).
    let killed = false;
    const tK = Date.now();
    while (Date.now() - tK < 40000) {
      const mm = await b.evalJs(`(() => { const m = NOVA_FOX3.sub.monsters.find(x => x.id === ${pick.id}); if (!m) return null;
        const st = NOVA_FOX3.state; const bx = m.gx*2+1, bz = m.gy*2+1;
        return { alive: m.alive, hp: m.hp, bx, bz, d: Math.hypot(bx - st.pos.x, bz - st.pos.z) }; })()`);
      if (!mm || !mm.alive) { killed = true; break; }
      if (mm.d > 3) { await b.evalJs(`NOVA_FOX3.teleportTo(${mm.bx}, ${mm.bz + 2})`); await b.evalJs("NOVA_FOX3.state.yaw = 0;"); await sleep(250); }
      await b.key("f", "KeyF", 70);
      await sleep(240);
    }
    log("D2 target killed:", killed);
    let tFall = null, tRestoreTrack = null;
    const rs = [];
    const tR = Date.now();
    while (Date.now() - tR < 25000) {
      const m = await b.evalJs(MUSIC);
      rs.push({ t: +(((Date.now() - tR) / 1000)).toFixed(2), battleOn: m.battleOn, state: m.state, trackId: m.trackId, pending: !!m.pendingSwap, ins: m.ins, outs: m.outs });
      if (!m.battleOn && tFall === null) tFall = Date.now();
      if (tFall && m.state === "BASE" && m.trackId === "01-nova-prime" && !m.pendingSwap) { tRestoreTrack = Date.now(); break; }
      await sleep(80);
    }
    const restoreLat = (tFall && tRestoreTrack) ? +(((tRestoreTrack - tFall) / 1000)).toFixed(2) : null;
    const restoreFullEst = restoreLat !== null ? +(restoreLat + FIGHT_BAR).toFixed(2) : null;
    const boundOutStrict = FIGHT_BAR + FIGHT_BAR + 0.3;
    const after = await b.evalJs(MUSIC);
    const insDelta = after.ins - before.ins, outsDelta = after.outs - before.outs;
    log(`D2 F30 exit: battleFall=${!!tFall} restoreTrackLatencyS=${restoreLat} restoreFullEstS=${restoreFullEst} boundInS=${boundIn.toFixed(3)} strictOutBoundS=${boundOutStrict.toFixed(3)} insDelta=${insDelta} outsDelta=${outsDelta} restoreSamples=${JSON.stringify(rs.filter((_, i) => i % 5 === 0))}`);
    const pass30 = fullEst !== null && fullEst <= boundIn && restoreFullEst !== null && restoreFullEst <= boundIn && insDelta === 1 && outsDelta === 1;
    log(`RESULT F-GAME-30 ${pass30 ? "PASS" : "FAIL"} entryFullEstS=${fullEst} boundS=${boundIn.toFixed(3)} restoreFullEstS=${restoreFullEst} restoreWithinStrictOutBound=${restoreFullEst !== null && restoreFullEst <= boundOutStrict} insDelta=${insDelta} outsDelta=${outsDelta} killed=${killed}`);
  }
  log("D2 errors:", JSON.stringify(b.errors.slice(0, 3)));
} catch (e) { log("D2 ERROR", e.message); }
b.close(); process.exit(0);
