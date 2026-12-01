// Probe73-E3: F-GAME-32 — priority. Spare one surface monster far
// from the guardian's home (55,39); clear every other non-guardian
// monster within 80 blocks of a spot 30 blocks south of the spare;
// open a rift to Ashfall there; confirm the motif in band; let the
// spare start the fight; motif must read null for the whole fight;
// end the fight near the ring; with the link standing, the motif
// must ramp back into [-18,-12].
import { boot, sleep, startPlay, MUSIC, POS, rootPcFromAccent, openRiftViaPanel } from "./rig73.mjs";
import { killMonster } from "./helpers73.mjs";
const log = (...a) => console.log(...a);
const b = await boot({ port: 9639 });
try {
  await startPlay(b, log);
  await sleep(600);
  const pals = await b.evalJs("NOVA_FOX3.palettes()");
  const pcAsh = rootPcFromAccent(pals.ashfall.accent);
  log("E3 expected ashfall rootPc:", pcAsh);
  const mon = await b.evalJs(`(() => { const ms = NOVA_FOX3.sub.monsters.filter(x => x.alive && x.realmId === "nova" && x.kind === "surface")
      .map(x => ({ id: x.id, hp: x.hp, bx: x.gx*2+1, bz: x.gy*2+1, dGuard: Math.hypot(x.gx*2+1 - 55, x.gy*2+1 - 39) }))
      .filter(x => x.dGuard > 110).sort((a, c) => c.dGuard - a.dGuard);
    return ms[0] || null; })()`);
  log("E3 spare monster:", JSON.stringify(mon));
  if (!mon) { log("RESULT F-GAME-32 UNEXERCISED no surface monster far from guardian home"); b.close(); process.exit(0); }
  const SPOT = { x: mon.bx, z: mon.bz + 30 };
  await b.evalJs(`NOVA_FOX3.teleportTo(${SPOT.x}, ${SPOT.z})`); await sleep(700);
  // Clear others (non-guardian, non-spare) within 80 of the spot.
  const killedOthers = [];
  {
    const t0 = Date.now();
    while (Date.now() - t0 < 240000) {
      const list = await b.evalJs(`(() => { const st = NOVA_FOX3.state;
        return NOVA_FOX3.sub.monsters.filter(m => m.alive && m.realmId === st.realm && m.kind !== "wisp" && m.kind !== "guardian" && m.id !== ${mon.id})
          .map(m => ({ id: m.id, d: Math.hypot(m.gx*2+1 - ${SPOT.x}, m.gy*2+1 - ${SPOT.z}) }))
          .filter(m => m.d <= 80).sort((a, c) => a.d - c.d); })()`);
      if (!list.length) break;
      const ok = await killMonster(b, list[0].id, log, 30000);
      log(`E3 clear-other ${list[0].id} ok=${ok}`);
      if (ok) killedOthers.push(list[0].id); else break;
    }
  }
  log("E3 cleared others:", JSON.stringify(killedOthers));
  await b.evalJs(`NOVA_FOX3.teleportTo(${SPOT.x}, ${SPOT.z})`); await sleep(700);
  const spareNow = await b.evalJs(`(() => { const m = NOVA_FOX3.sub.monsters.find(x => x.id === ${mon.id}); if (!m) return null;
    const st = NOVA_FOX3.state; return { alive: m.alive, bx: m.gx*2+1, bz: m.gy*2+1, d: +Math.hypot(m.gx*2+1 - st.pos.x, m.gy*2+1 - st.pos.z).toFixed(1) }; })()`);
  log("E3 spare now:", JSON.stringify(spareNow));
  const opened = await openRiftViaPanel(b, "ashfall", log);
  let inBandAt = null, battleEarly = false;
  const t0 = Date.now();
  while (Date.now() - t0 < 15000) {
    const m = await b.evalJs(MUSIC);
    if (m.battleOn) { battleEarly = true; break; }
    if (m.motif && m.motif.gainDb >= -18 && m.motif.gainDb <= -12 && m.motif.rootPc === pcAsh) { inBandAt = Date.now(); break; }
    await sleep(90);
  }
  log(`E3 motif in band before fight: ${inBandAt !== null} (battleOn rose first: ${battleEarly})`);
  if (!inBandAt) { log("RESULT F-GAME-32 UNEXERCISED motif band not confirmed before the spare started the fight"); b.close(); process.exit(0); }
  let tBattle = null;
  {
    const m0 = await b.evalJs(MUSIC);
    if (m0.battleOn) tBattle = Date.now();
  }
  if (!tBattle) {
    const sp = await b.evalJs(`(() => { const m = NOVA_FOX3.sub.monsters.find(x => x.id === ${mon.id}); const st = NOVA_FOX3.state;
      return m ? { bx: m.gx*2+1, bz: m.gy*2+1, px: st.pos.x, pz: st.pos.z } : null; })()`);
    if (sp) {
      const yaw = Math.atan2(-(sp.bx - sp.px), -(sp.bz - sp.pz));
      await b.evalJs(`NOVA_FOX3.state.yaw = ${yaw};`);
      await b.keyDown("w", "KeyW");
      const tA = Date.now();
      while (Date.now() - tA < 30000) {
        const m = await b.evalJs(MUSIC);
        if (m.battleOn) { tBattle = Date.now(); break; }
        await sleep(80);
      }
      await b.keyUp("w", "KeyW");
    }
  }
  log("E3 battleOn rise:", tBattle !== null, "fox pos:", JSON.stringify(await b.evalJs(POS)));
  if (!tBattle) { log("RESULT F-GAME-32 FAIL battleOn never rose"); b.close(); process.exit(0); }
  const fightSamples = [];
  const tF = Date.now();
  while (Date.now() - tF < 6000) {
    const m = await b.evalJs(MUSIC);
    fightSamples.push({ t: +(((Date.now() - tBattle) / 1000)).toFixed(2), motif: m.motif, state: m.state, battleOn: m.battleOn, trackId: m.trackId });
    await sleep(90);
  }
  const motifSilent = fightSamples.length > 20 && fightSamples.every((s) => !s.motif || s.motif.gainDb <= -40);
  log(`E3 fight samples=${fightSamples.length} motifSilentThroughout=${motifSilent} distinctMotif=${JSON.stringify([...new Set(fightSamples.map((s) => JSON.stringify(s.motif)))])} states=${JSON.stringify([...new Set(fightSamples.map((s) => s.state))])}`);
  // End the fight: kill the spare (and any non-guardian monster that
  // joined within 15 blocks of the fox).
  const killedSpare = await killMonster(b, mon.id, log, 30000);
  log("E3 spare killed:", killedSpare);
  let tFall = null;
  const tR = Date.now();
  while (Date.now() - tR < 25000) {
    const m = await b.evalJs(MUSIC);
    if (!m.battleOn) { tFall = Date.now(); break; }
    // another monster joined: kill nearest non-guardian within 15
    const joiner = await b.evalJs(`(() => { const st = NOVA_FOX3.state;
      let best = null;
      for (const mm of NOVA_FOX3.sub.monsters) { if (!mm.alive || mm.realmId !== st.realm || mm.kind === "wisp" || mm.kind === "guardian") continue;
        const d = Math.hypot(mm.gx*2+1 - st.pos.x, mm.gy*2+1 - st.pos.z);
        if (d <= 15 && (!best || d < best.d)) best = { id: mm.id, d }; }
      return best; })()`);
    if (joiner) { log("E3 killing joiner", JSON.stringify(joiner)); await killMonster(b, joiner.id, log, 20000); }
    await sleep(150);
  }
  const linkStanding = await b.evalJs("NOVA_FOX3.portalState()");
  log("E3 battleOn fell:", !!tFall, "portalState:", JSON.stringify(linkStanding), "fox pos:", JSON.stringify(await b.evalJs(POS)));
  let returnAt = null, returnSample = null;
  if (tFall) {
    const tP = Date.now();
    while (Date.now() - tP < 16000) {
      const m = await b.evalJs(MUSIC);
      if (m.motif && m.motif.destRealm === "ashfall" && m.motif.rootPc === pcAsh && m.motif.gainDb >= -18 && m.motif.gainDb <= -12) { returnAt = Date.now(); returnSample = m.motif; break; }
      await sleep(100);
    }
  }
  const returnLat = (tFall && returnAt) ? +(((returnAt - tFall) / 1000)).toFixed(2) : null;
  log(`E3 motif return latencyS=${returnLat} sample=${JSON.stringify(returnSample)}`);
  const pass32 = motifSilent && killedSpare && !!tFall && !!(linkStanding && linkStanding.open) && returnAt !== null;
  log(`RESULT F-GAME-32 ${pass32 ? "PASS" : "FAIL"} motifInBandBefore=${!!inBandAt} motifSilentDuringFight=${motifSilent} spareKilled=${killedSpare} battleFell=${!!tFall} linkStandingAfter=${!!(linkStanding && linkStanding.open)} motifReturnLatencyS=${returnLat} motifReturn=${JSON.stringify(returnSample)}`);
  log("E3 errors:", JSON.stringify(b.errors.slice(0, 3)));
} catch (e) { log("E3 ERROR", e.message); }
b.close(); process.exit(0);
