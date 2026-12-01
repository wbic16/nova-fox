// Probe73-D4: F-GAME-30 only, in a gated quiet field at the remote
// Nova spot. Baseline ins/outs are read while battle is off; the fox
// then runs at the nearest remaining monster (>=80 blocks away),
// battleOn rises on approach, the bar-contract swap is sampled, the
// monster is killed with aimed strikes, and the restore is sampled
// while the fox runs away from the nearest other monster.
import { boot, sleep, startPlay, MUSIC, POS } from "./rig73.mjs";
import { killMonster } from "./helpers73.mjs";
const log = (...a) => console.log(...a);
const b = await boot({ port: 9642 });
const SPOT = { x: 216, z: -120 };
const NEAREST_NG = `(() => { const st = NOVA_FOX3.state;
  let best = null;
  for (const m of NOVA_FOX3.sub.monsters) { if (!m.alive || m.realmId !== st.realm || m.kind === "wisp" || m.kind === "guardian") continue;
    const d = Math.hypot(m.gx*2+1 - st.pos.x, m.gy*2+1 - st.pos.z);
    if (!best || d < best.d) best = { id: m.id, d: +d.toFixed(1), kind: m.kind, bx: m.gx*2+1, bz: m.gy*2+1 }; }
  return best; })()`;
try {
  await startPlay(b, log);
  await sleep(600);
  await b.evalJs(`NOVA_FOX3.teleportTo(${SPOT.x}, ${SPOT.z})`); await sleep(700);
  // Gate quiet.
  {
    const t0 = Date.now();
    while (Date.now() - t0 < 240000) {
      if (await b.evalJs("NOVA_FOX3.state.dead")) { await sleep(1500); continue; }
      await b.evalJs(`NOVA_FOX3.teleportTo(${SPOT.x}, ${SPOT.z})`); await sleep(350);
      const on = await b.evalJs("NOVA_FOX3.battleState().on");
      const near = await b.evalJs(NEAREST_NG);
      if (!on && near && near.d >= 80) { log(`D4 gate quiet: nearest=${near.d} id=${near.id}`); break; }
      if (!near) break;
      const ok = await killMonster(b, near.id, log, 30000);
      log(`D4 gate kill id=${near.id} d=${near.d} ok=${ok}`);
      if (!ok) await sleep(800);
    }
  }
  await b.evalJs(`NOVA_FOX3.teleportTo(${SPOT.x}, ${SPOT.z})`); await sleep(600);
  await b.waitFor("!NOVA_FOX3.battleState().on", 15000, "battle off");
  await sleep(600);
  const before = await b.evalJs(MUSIC);
  const target = await b.evalJs(NEAREST_NG);
  log("D4 baseline:", JSON.stringify(before), "target:", JSON.stringify(target));
  // Run at the target, updating yaw toward its live position.
  await b.keyDown("Shift", "ShiftLeft"); await b.keyDown("w", "KeyW");
  let tBattle = null;
  const tA = Date.now();
  let lastYaw = 0;
  while (Date.now() - tA < 60000) {
    const m = await b.evalJs(MUSIC);
    if (m.battleOn) { tBattle = Date.now(); break; }
    if (Date.now() - lastYaw > 800) {
      lastYaw = Date.now();
      await b.evalJs(`(() => { const st = NOVA_FOX3.state; const mm = NOVA_FOX3.sub.monsters.find(x => x.id === ${target.id});
        if (mm) st.yaw = Math.atan2(-(mm.gx*2+1 - st.pos.x), -(mm.gy*2+1 - st.pos.z)); return true; })()`);
    }
    await sleep(80);
  }
  await b.keyUp("w", "KeyW"); await b.keyUp("Shift", "ShiftLeft");
  log("D4 battleOn rise:", tBattle !== null, "after", tBattle ? ((tBattle - tA) / 1000).toFixed(1) + "s approach" : null);
  if (!tBattle) { log("RESULT F-GAME-30 FAIL battleOn never rose"); b.close(); process.exit(0); }
  let tFightTrack = null, tFightState = null;
  const swapSamples = [];
  const tF = Date.now();
  while (Date.now() - tF < 12000) {
    const m = await b.evalJs(MUSIC);
    swapSamples.push({ t: +(((Date.now() - tBattle) / 1000)).toFixed(2), state: m.state, trackId: m.trackId, pendingSwap: m.pendingSwap, battleOn: m.battleOn, ins: m.ins, outs: m.outs });
    if (m.state === "FIGHT" && tFightState === null) tFightState = Date.now();
    if (m.trackId === "11-monster-fight") { tFightTrack = Date.now(); break; }
    await sleep(80);
  }
  const FIGHT_BAR = 240 / 92, NOVA_BAR = 240 / 79;
  const boundIn = NOVA_BAR + FIGHT_BAR + 0.3;
  const trackLat = tFightTrack ? +(((tFightTrack - tBattle) / 1000)).toFixed(2) : null;
  const fullEst = trackLat !== null ? +(trackLat + FIGHT_BAR).toFixed(2) : null;
  log(`D4 F30 entry: stateFIGHTatS=${tFightState ? ((tFightState - tBattle) / 1000).toFixed(2) : null} trackChangeLatencyS=${trackLat} fullLevelEstS=${fullEst} boundS=${boundIn.toFixed(3)} (nova bar ${NOVA_BAR.toFixed(3)} + fight bar ${FIGHT_BAR.toFixed(3)} + 0.3) swapSamples=${JSON.stringify(swapSamples.filter((_, i) => i % 5 === 0))}`);
  const killed = await killMonster(b, target.id, log, 30000);
  log("D4 target killed:", killed);
  // Restore: run away from nearest while sampling; tFall = last fall edge.
  await b.keyDown("Shift", "ShiftLeft");
  let tFall = null, tRestoreTrack = null, running = false;
  const rs = [];
  const tR = Date.now();
  let lastYawSet = 0;
  while (Date.now() - tR < 30000) {
    const m = await b.evalJs(MUSIC);
    rs.push({ t: +(((Date.now() - tR) / 1000)).toFixed(2), battleOn: m.battleOn, state: m.state, trackId: m.trackId, pending: !!m.pendingSwap, ins: m.ins, outs: m.outs });
    if (m.battleOn) { tFall = null; if (!running) { await b.keyDown("w", "KeyW"); running = true; } }
    else if (!tFall) tFall = Date.now();
    if (running && Date.now() - lastYawSet > 900) {
      lastYawSet = Date.now();
      await b.evalJs(`(() => { const st = NOVA_FOX3.state; let best = null;
        for (const mm of NOVA_FOX3.sub.monsters) { if (!mm.alive || mm.realmId !== st.realm || mm.kind === "wisp") continue;
          const dx = mm.gx*2+1 - st.pos.x, dz = mm.gy*2+1 - st.pos.z; const d = Math.hypot(dx, dz);
          if (!best || d < best.d) best = { dx, dz, d }; }
        if (best) st.yaw = Math.atan2(best.dx, best.dz);
        return best ? +best.d.toFixed(1) : null; })()`);
    }
    if (tFall && m.state === "BASE" && m.trackId === "01-nova-prime" && !m.pendingSwap) { tRestoreTrack = Date.now(); break; }
    await sleep(80);
  }
  if (running) await b.keyUp("w", "KeyW");
  await b.keyUp("Shift", "ShiftLeft");
  const restoreLat = (tFall && tRestoreTrack) ? +(((tRestoreTrack - tFall) / 1000)).toFixed(2) : null;
  const restoreFullEst = restoreLat !== null ? +(restoreLat + FIGHT_BAR).toFixed(2) : null;
  const boundOutStrict = FIGHT_BAR + FIGHT_BAR + 0.3;
  const after = await b.evalJs(MUSIC);
  const insDelta = after.ins - before.ins, outsDelta = after.outs - before.outs;
  log(`D4 F30 exit: restoreTrackLatencyS=${restoreLat} restoreFullEstS=${restoreFullEst} boundS=${boundIn.toFixed(3)} strictOutBoundS=${boundOutStrict.toFixed(3)} insDelta=${insDelta} outsDelta=${outsDelta} restoreSamples=${JSON.stringify(rs.filter((_, i) => i % 6 === 0))}`);
  const pass30 = fullEst !== null && fullEst <= boundIn && restoreFullEst !== null && restoreFullEst <= boundIn && insDelta === 1 && outsDelta === 1;
  log(`RESULT F-GAME-30 ${pass30 ? "PASS" : "FAIL"} entryFullEstS=${fullEst} boundS=${boundIn.toFixed(3)} restoreFullEstS=${restoreFullEst} restoreWithinStrictOutBound=${restoreFullEst !== null && restoreFullEst <= boundOutStrict} insDelta=${insDelta} outsDelta=${outsDelta} killed=${killed}`);
  log("D4 errors:", JSON.stringify(b.errors.slice(0, 3)));
} catch (e) { log("D4 ERROR", e.message); }
b.close(); process.exit(0);
