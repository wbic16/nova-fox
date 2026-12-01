// Probe73-C3: F-GAME-29 abort leg only, with Ashfall's Arrival pack
// cleared by the re-positioning helper.
import { boot, sleep, startPlay, MUSIC } from "./rig73.mjs";
import { clearMonstersNear } from "./helpers73.mjs";
const log = (...a) => console.log(...a);
const b = await boot({ port: 9632 });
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
  // cross to Ashfall (packs on the Nova side don't matter for this leg)
  await b.evalJs("NOVA_FOX3.teleportTo(8, 8)"); await sleep(500);
  await tune();
  await b.keyDown("w", "KeyW");
  const crossed = await b.waitFor("NOVA_FOX3.state.realm === 'ashfall'", 60000, "cross ashfall");
  await b.keyUp("w", "KeyW");
  log("C3 crossed:", crossed);
  await b.waitFor("NOVA_FOX3.state.onGround", 10000, "grounded ashfall");
  await b.evalJs("NOVA_FOX3.teleportTo(8, 8)"); await sleep(600);
  const killed = await clearMonstersNear(b, 8, 8, 55, log);
  log("C3 cleared ashfall pack:", JSON.stringify(killed));
  await b.evalJs("NOVA_FOX3.teleportTo(8, 8)"); await sleep(600);
  await b.waitFor("!NOVA_FOX3.battleState().on", 20000, "battle off ashfall");
  await sleep(1000);
  log("C3 pre-abort music:", JSON.stringify(await b.evalJs(MUSIC)));
  const portal2 = await tune();
  log("C3 portal (from ashfall):", JSON.stringify(portal2));
  await b.keyDown("w", "KeyW");
  const entered = await b.waitFor("NOVA_FOX3.inTransit()", 30000, "transit entry");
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
  let abortLat = null; const abortSamples = [];
  if (tEnd) {
    const tP = Date.now();
    while (Date.now() - tP < 8000) {
      const m = await b.evalJs(MUSIC);
      abortSamples.push({ t: +(((Date.now() - tEnd) / 1000)).toFixed(2), state: m.state, trackId: m.trackId, battleOn: m.battleOn, transit: m.transit });
      if (m.state === "BASE" && m.trackId === "02-ashfall-haven" && !m.transit) { abortLat = +(((Date.now() - tEnd) / 1000)).toFixed(2); break; }
      await sleep(80);
    }
  }
  log(`C3 abort: entered=${entered} alongIn=${alongIn} midMusic=${JSON.stringify(midMusic)} realmAfter=${realmAfter} abortLatencyS=${abortLat} samples=${JSON.stringify(abortSamples.slice(0, 10))}`);
  const pass = entered && realmAfter === "ashfall" && abortLat !== null && abortLat <= 1.7;
  log(`RESULT F-GAME-29-abort ${pass ? "PASS" : "FAIL"} abortLatencyS=${abortLat} boundS=1.7 midTransitMusic=${JSON.stringify(midMusic)}`);
  log("C3 errors:", JSON.stringify(b.errors.slice(0, 3)));
} catch (e) { log("C3 ERROR", e.message); }
b.close(); process.exit(0);
