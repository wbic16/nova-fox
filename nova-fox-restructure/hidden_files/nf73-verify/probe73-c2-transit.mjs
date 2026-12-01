// Probe73-C2: F-GAME-29 + F-GAME-3 spot, with the Arrival-area monster
// packs cleared first (probe73-c showed FIGHT preempting TRANSIT/BASE
// at both mouths — design §3 priority acting on real fights).
import { boot, sleep, startPlay, MUSIC, POS } from "./rig73.mjs";
import { clearMonstersNear } from "./helpers73.mjs";
const log = (...a) => console.log(...a);
const b = await boot({ port: 9631 });
const ALONG = `(() => { const st = NOVA_FOX3.state; if (!st.transit || !st.riftLink || !st.riftLink.tunnel) return null;
  const tun = st.riftLink.tunnel; const end = tun.ends.a.realmId === st.realm ? tun.ends.a : tun.ends.b;
  return +(((st.pos.x - (end.mx + 0.5)) * end.dx + (st.pos.z - (end.mz + 0.5)) * end.dz)).toFixed(2); })()`;
async function tune() {
  await b.key("1", "Digit1"); await b.key("4", "Digit4"); await b.key("9", "Digit9");
  await sleep(700);
  return b.evalJs("NOVA_FOX3.portalState()");
}
try {
  await startPlay(b, log);
  await b.evalJs("NOVA_FOX3.teleportTo(8, 8)"); await sleep(600);
  const killedNova = await clearMonstersNear(b, 8, 8, 48, log);
  log("C2 cleared nova arrival pack:", JSON.stringify(killedNova));
  await b.evalJs("NOVA_FOX3.teleportTo(8, 8)"); await sleep(600);
  // wait for any residual battle to end
  await b.waitFor("!NOVA_FOX3.battleState().on", 15000, "battle off in nova");
  await sleep(800);
  const portal = await tune();
  log("C2 portal after tune:", JSON.stringify(portal));
  // F-GAME-3 pulsation: live ring mesh scale over 3s
  const scales = [];
  const tS = Date.now();
  while (Date.now() - tS < 3000) {
    const s = await b.evalJs("(() => { const r = NOVA_FOX3.state.rift; return r && r.mesh ? +r.mesh.scale.x.toFixed(4) : null; })()");
    if (s !== null) scales.push(s);
    await sleep(90);
  }
  const scMin = Math.min(...scales), scMax = Math.max(...scales);
  log(`C2 ring scale samples=${scales.length} min=${scMin} max=${scMax} range=${(scMax - scMin).toFixed(4)} first=${JSON.stringify(scales.slice(0, 8))}`);

  // ---------- crossing ----------
  await b.keyDown("w", "KeyW");
  const samples = [];
  let tArr = null, crossed = null;
  const t0 = Date.now();
  while (Date.now() - t0 < 90000) {
    const m = await b.evalJs(MUSIC);
    const al = await b.evalJs(ALONG);
    samples.push({ t: +(((Date.now() - t0) / 1000)).toFixed(2), state: m.state, trackId: m.trackId, transit: m.transit, realm: m.realm, along: al, battleOn: m.battleOn });
    if (m.realm !== "nova" && tArr === null) { tArr = Date.now(); crossed = m.realm; }
    if (tArr && Date.now() - tArr > 15000) break;
    await sleep(100);
  }
  await b.keyUp("w", "KeyW");
  const transitSamples = samples.filter((s) => s.transit);
  const transitBad = transitSamples.filter((s) => !(s.state === "TRANSIT" && s.trackId === "12-rift-traversal"));
  const alongs = transitSamples.map((s) => s.along).filter((a) => a !== null);
  let arrivalLat = null;
  if (tArr) {
    const after = samples.filter((s) => (t0 + s.t * 1000) >= tArr);
    const hit = after.find((s) => s.state === "BASE" && s.trackId === "02-ashfall-haven" && !s.transit);
    if (hit) arrivalLat = +(hit.t - (tArr - t0) / 1000).toFixed(2);
    log("C2 post-arrival samples:", JSON.stringify(after.slice(0, 14)));
  }
  log(`C2 transit samples=${transitSamples.length} bad=${JSON.stringify(transitBad)} alongMax=${alongs.length ? Math.max(...alongs) : null} crossed=${crossed} arrivalLatencyS=${arrivalLat}`);
  const pass29a = crossed === "ashfall" && transitBad.length === 0 && arrivalLat !== null && arrivalLat <= 3.0;
  log(`RESULT F-GAME-29-crossing ${pass29a ? "PASS" : "FAIL"} transitSamples=${transitSamples.length} badCount=${transitBad.length} arrivalLatencyS=${arrivalLat} boundS=3.0`);

  // ---------- abort leg: clear Ashfall arrival pack first ----------
  await b.waitFor("NOVA_FOX3.state.onGround", 10000, "grounded ashfall");
  await b.evalJs("NOVA_FOX3.teleportTo(8, 8)"); await sleep(600);
  const killedAsh = await clearMonstersNear(b, 8, 8, 48, log);
  log("C2 cleared ashfall arrival pack:", JSON.stringify(killedAsh));
  await b.evalJs("NOVA_FOX3.teleportTo(8, 8)"); await sleep(600);
  await b.waitFor("!NOVA_FOX3.battleState().on", 15000, "battle off in ashfall");
  await sleep(800);
  const portal2 = await tune();
  log("C2 second portal (from ashfall):", JSON.stringify(portal2));
  await b.keyDown("w", "KeyW");
  const entered = await b.waitFor("NOVA_FOX3.inTransit()", 30000, "second entry transit");
  await sleep(1200);
  const alongIn = await b.evalJs(ALONG);
  const midMusic = await b.evalJs(MUSIC);
  await b.keyUp("w", "KeyW");
  await sleep(200);
  await b.keyDown("s", "KeyS");
  let tEnd = null;
  const tA = Date.now();
  while (Date.now() - tA < 20000) {
    if (!(await b.evalJs("NOVA_FOX3.inTransit()"))) { tEnd = Date.now(); break; }
    await sleep(80);
  }
  await b.keyUp("s", "KeyS");
  const realmAfter = await b.evalJs("NOVA_FOX3.state.realm");
  let abortLat = null, abortSamples = [];
  if (tEnd) {
    const tP = Date.now();
    while (Date.now() - tP < 8000) {
      const m = await b.evalJs(MUSIC);
      abortSamples.push({ t: +(((Date.now() - tEnd) / 1000)).toFixed(2), state: m.state, trackId: m.trackId, battleOn: m.battleOn });
      if (m.state === "BASE" && m.trackId === "02-ashfall-haven" && !m.transit) { abortLat = +(((Date.now() - tEnd) / 1000)).toFixed(2); break; }
      await sleep(80);
    }
  }
  log(`C2 abort: entered=${entered} alongIn=${alongIn} midMusic=${JSON.stringify(midMusic)} realmAfter=${realmAfter} abortLatencyS=${abortLat} abortSamples=${JSON.stringify(abortSamples.slice(0, 8))}`);
  const pass29b = entered && realmAfter === "ashfall" && abortLat !== null && abortLat <= 1.7;
  log(`RESULT F-GAME-29-abort ${pass29b ? "PASS" : "FAIL"} abortLatencyS=${abortLat} boundS=1.7`);
  log(`RESULT F-GAME-29 ${pass29a && pass29b ? "PASS" : "FAIL"} crossing=${pass29a} abort=${pass29b}`);
  const passG3 = crossed === "ashfall" && entered && realmAfter === "ashfall" && scales.length > 10 && scMax - scMin >= 0.04 && alongs.length >= 3 && Math.max(...alongs) >= 2;
  log(`RESULT F-GAME-3-spot ${passG3 ? "PASS" : "FAIL"} crossed=${crossed} abortLeavesOrigin=${realmAfter === "ashfall"} ringScaleRange=${(scMax - scMin).toFixed(4)} (min ${scMin} max ${scMax}) boreAlongSamples=${alongs.length} maxAlong=${alongs.length ? Math.max(...alongs) : null}`);
  log("C2 errors:", JSON.stringify(b.errors.slice(0, 3)));
} catch (e) { log("C2 ERROR", e.message); }
b.close(); process.exit(0);
