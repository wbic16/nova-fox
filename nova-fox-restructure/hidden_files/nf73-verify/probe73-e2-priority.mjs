// Probe73-E2: F-GAME-32 — priority. At a spot in Nova: spare the
// nearest monster, clear every other monster within 80 blocks, open a
// rift to Ashfall, confirm the motif in band, then let the spared
// monster start the fight; motif must read null for the whole fight;
// kill the fight's monsters near the ring; with the link standing the
// motif must ramp back into [-18,-12].
import { boot, sleep, startPlay, MUSIC, POS, rootPcFromAccent, openRiftViaPanel } from "./rig73.mjs";
import { clearMonstersNear } from "./helpers73.mjs";
const log = (...a) => console.log(...a);
const b = await boot({ port: 9635 });
try {
  await startPlay(b, log);
  await sleep(600);
  const pals = await b.evalJs("NOVA_FOX3.palettes()");
  const pcAsh = rootPcFromAccent(pals.ashfall.accent);
  log("E2 expected ashfall rootPc:", pcAsh);
  // Choose the fight monster: a surface monster in Nova; spot = 24
  // blocks south of its current position.
  const mon = await b.evalJs(`(() => { const m = NOVA_FOX3.sub.monsters.find(x => x.alive && x.realmId === "nova" && x.kind === "surface" && x.gx > 20);
    return m ? { id: m.id, hp: m.hp, bx: m.gx*2+1, bz: m.gy*2+1 } : null; })()`);
  log("E2 spare monster:", JSON.stringify(mon));
  const SPOT = { x: mon.bx, z: mon.bz + 24 };
  await b.evalJs(`NOVA_FOX3.teleportTo(${SPOT.x}, ${SPOT.z})`); await sleep(700);
  // Clear everything within 80 of the spot EXCEPT the spare: clear by
  // hand — repeatedly kill the nearest non-spare monster in radius.
  const killedOthers = [];
  {
    const t0 = Date.now();
    while (Date.now() - t0 < 180000) {
      const list = await b.evalJs(`(() => { const st = NOVA_FOX3.state;
        return NOVA_FOX3.sub.monsters.filter(m => m.alive && m.realmId === st.realm && m.kind !== "wisp" && m.id !== ${mon.id})
          .map(m => ({ id: m.id, bx: m.gx*2+1, bz: m.gy*2+1, d: Math.hypot(m.gx*2+1 - ${SPOT.x}, m.gy*2+1 - ${SPOT.z}) }))
          .filter(m => m.d <= 80).sort((a, c) => a.d - c.d); })()`);
      if (!list.length) break;
      const t = list[0];
      // kill target t with re-positioning strikes
      let dead = false;
      const tK = Date.now();
      while (Date.now() - tK < 30000) {
        const mm = await b.evalJs(`(() => { const m = NOVA_FOX3.sub.monsters.find(x => x.id === ${t.id}); if (!m) return null;
          const st = NOVA_FOX3.state; const bx = m.gx*2+1, bz = m.gy*2+1;
          return { alive: m.alive, bx, bz, d: Math.hypot(bx - st.pos.x, bz - st.pos.z) }; })()`);
        if (!mm || !mm.alive) { dead = true; break; }
        if (mm.d > 3) { await b.evalJs(`NOVA_FOX3.teleportTo(${mm.bx}, ${mm.bz + 2})`); await b.evalJs("NOVA_FOX3.state.yaw = 0;"); await sleep(250); }
        await b.key("f", "KeyF", 70);
        await sleep(240);
      }
      log(`E2 clear-other monster ${t.id} dead=${dead}`);
      if (dead) killedOthers.push(t.id); else break;
    }
  }
  log("E2 cleared others:", JSON.stringify(killedOthers));
  await b.evalJs(`NOVA_FOX3.teleportTo(${SPOT.x}, ${SPOT.z})`); await sleep(700);
  const spareNow = await b.evalJs(`(() => { const m = NOVA_FOX3.sub.monsters.find(x => x.id === ${mon.id}); if (!m) return null;
    const st = NOVA_FOX3.state; return { alive: m.alive, bx: m.gx*2+1, bz: m.gy*2+1, d: +Math.hypot(m.gx*2+1 - st.pos.x, m.gy*2+1 - st.pos.z).toFixed(1) }; })()`);
  log("E2 spare now:", JSON.stringify(spareNow));
  const opened = await openRiftViaPanel(b, "ashfall", log);
  // Confirm motif in band before the fight (spare is converging).
  let inBandAt = null, battleEarly = false;
  const t0 = Date.now();
  while (Date.now() - t0 < 15000) {
    const m = await b.evalJs(MUSIC);
    if (m.battleOn) { battleEarly = true; break; }
    if (m.motif && m.motif.gainDb >= -18 && m.motif.gainDb <= -12 && m.motif.rootPc === pcAsh) { inBandAt = Date.now(); break; }
    await sleep(90);
  }
  log(`E2 motif in band before fight: ${inBandAt !== null} (battleOn rose first: ${battleEarly})`);
  if (!inBandAt) { log("RESULT F-GAME-32 UNEXERCISED motif band not confirmed before fight started (spare converged too fast)"); b.close(); process.exit(0); }
  // If the spare hasn't started the fight yet, walk toward it.
  let tBattle = null;
  {
    const m0 = await b.evalJs(MUSIC);
    if (m0.battleOn) tBattle = Date.now();
  }
  if (!tBattle) {
    const sp = await b.evalJs(`(() => { const m = NOVA_FOX3.sub.monsters.find(x => x.id === ${mon.id}); const st = NOVA_FOX3.state;
      return { bx: m.gx*2+1, bz: m.gy*2+1, px: st.pos.x, pz: st.pos.z }; })()`);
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
  log("E2 battleOn rise:", tBattle !== null, "fox pos:", JSON.stringify(await b.evalJs(POS)));
  if (!tBattle) { log("RESULT F-GAME-32 FAIL battleOn never rose"); b.close(); process.exit(0); }
  // Fight span: 6s of motif sampling.
  const fightSamples = [];
  const tF = Date.now();
  while (Date.now() - tF < 6000) {
    const m = await b.evalJs(MUSIC);
    fightSamples.push({ t: +(((Date.now() - tBattle) / 1000)).toFixed(2), motif: m.motif, state: m.state, battleOn: m.battleOn, trackId: m.trackId });
    await sleep(90);
  }
  const motifSilent = fightSamples.length > 20 && fightSamples.every((s) => !s.motif || s.motif.gainDb <= -40);
  log(`E2 fight samples=${fightSamples.length} motifSilentThroughout=${motifSilent} distinctMotif=${JSON.stringify([...new Set(fightSamples.map((s) => JSON.stringify(s.motif)))])} states=${JSON.stringify([...new Set(fightSamples.map((s) => s.state))])}`);
  // End the fight: kill monsters within 15 blocks of the fox, keeping
  // every kill target within 30 blocks of the ring spot.
  const fox = await b.evalJs(POS);
  const killedFight = await clearMonstersNear(b, Math.round(fox.x), Math.round(fox.z), 15, log, 90000);
  log("E2 killed in fight area:", JSON.stringify(killedFight));
  let tFall = null;
  const tR = Date.now();
  while (Date.now() - tR < 20000) {
    const m = await b.evalJs(MUSIC);
    if (!m.battleOn) { tFall = Date.now(); break; }
    await sleep(80);
  }
  const linkStanding = await b.evalJs("NOVA_FOX3.portalState()");
  log("E2 battleOn fell:", !!tFall, "portalState:", JSON.stringify(linkStanding), "fox pos:", JSON.stringify(await b.evalJs(POS)));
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
  log(`E2 motif return latencyS=${returnLat} sample=${JSON.stringify(returnSample)}`);
  const pass32 = motifSilent && !!tFall && !!(linkStanding && linkStanding.open) && returnAt !== null;
  log(`RESULT F-GAME-32 ${pass32 ? "PASS" : "FAIL"} motifInBandBefore=${!!inBandAt} motifSilentDuringFight=${motifSilent} battleFell=${!!tFall} linkStandingAfter=${!!(linkStanding && linkStanding.open)} motifReturnLatencyS=${returnLat} motifReturn=${JSON.stringify(returnSample)}`);
  log("E2 errors:", JSON.stringify(b.errors.slice(0, 3)));
} catch (e) { log("E2 ERROR", e.message); }
b.close(); process.exit(0);
