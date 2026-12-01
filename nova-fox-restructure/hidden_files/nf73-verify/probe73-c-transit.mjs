// Probe73-C: F-GAME-29 (transit plays traversal track; arrival restores
// destination BASE within 3.0s; step back out mid-bore restores origin
// BASE within 1.7s of endTransit) + F-GAME-3 spot (carved bore crossing,
// step-back abort, pulsation proxy at the mouth).
import { boot, sleep, startPlay, MUSIC, POS } from "./rig73.mjs";
const log = (...a) => console.log(...a);
const b = await boot({ port: 9625 });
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
  await b.evalJs("NOVA_FOX3.teleportTo(8, 8)"); await sleep(500);
  const portal = await tune();
  log("C portal after tune 1-4-9:", JSON.stringify(portal));
  // pulsation proxy: mouth luminance series (demo72 verifier method)
  const lums = [];
  for (let i = 0; i < 7; i++) { const s = await b.screenshot(); const st = await b.shotStats(s); lums.push(st.meanLum); await sleep(260); }
  const lumRange = +(Math.max(...lums) - Math.min(...lums)).toFixed(2);
  log("C portal mouth luminance series:", JSON.stringify(lums), "range:", lumRange);

  // ---------- crossing leg ----------
  await b.keyDown("w", "KeyW");
  const samples = [];
  let tArr = null, crossed = null;
  const t0 = Date.now();
  while (Date.now() - t0 < 90000) {
    const m = await b.evalJs(MUSIC);
    const al = await b.evalJs(ALONG);
    samples.push({ t: +(((Date.now() - t0) / 1000)).toFixed(2), state: m.state, trackId: m.trackId, transit: m.transit, realm: m.realm, along: al, pending: !!m.pendingSwap });
    if (m.realm !== "nova" && tArr === null) { tArr = Date.now(); crossed = m.realm; }
    if (tArr && Date.now() - tArr > 4000) break;
    await sleep(100);
  }
  await b.keyUp("w", "KeyW");
  const transitSamples = samples.filter((s) => s.transit);
  const transitOk = transitSamples.length >= 3 && transitSamples.every((s) => s.state === "TRANSIT" && s.trackId === "12-rift-traversal");
  const transitBad = transitSamples.filter((s) => !(s.state === "TRANSIT" && s.trackId === "12-rift-traversal"));
  const alongs = transitSamples.map((s) => s.along).filter((a) => a !== null);
  let arrivalLat = null, arrivalMusic = null;
  if (tArr) {
    const after = samples.filter((s) => (t0 + s.t * 1000) >= tArr);
    const hit = after.find((s) => s.state === "BASE" && s.trackId === "02-ashfall-haven" && !s.transit);
    if (hit) { arrivalLat = +(hit.t - (tArr - t0) / 1000).toFixed(2); arrivalMusic = hit; }
  }
  log(`C transit samples=${transitSamples.length} allTraversal=${transitOk} bad=${JSON.stringify(transitBad.slice(0, 4))}`);
  log(`C along series: ${JSON.stringify(alongs.filter((_, i) => i % 4 === 0))} maxAlong=${alongs.length ? Math.max(...alongs) : null}`);
  log(`C arrival: crossed=${crossed} arrivalLatencyS=${arrivalLat} boundS=3.0 music=${JSON.stringify(arrivalMusic)}`);
  const pass29a = crossed === "ashfall" && transitOk && arrivalLat !== null && arrivalLat <= 3.0;
  log(`RESULT F-GAME-29-crossing ${pass29a ? "PASS" : "FAIL"} transitOk=${transitOk} arrivalLatencyS=${arrivalLat}`);

  // ---------- abort leg (from Ashfall, step back out mid-bore) ----------
  await b.waitFor("NOVA_FOX3.state.onGround", 10000, "grounded ashfall");
  await b.evalJs("NOVA_FOX3.teleportTo(8, 8)"); await sleep(500);
  const portal2 = await tune();
  log("C second portal (from ashfall):", JSON.stringify(portal2));
  await b.keyDown("w", "KeyW");
  const entered = await b.waitFor("NOVA_FOX3.inTransit()", 30000, "second entry transit");
  await sleep(1200);
  const alongIn = await b.evalJs(ALONG);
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
  let abortLat = null, abortMusic = null;
  if (tEnd) {
    const tP = Date.now();
    while (Date.now() - tP < 6000) {
      const m = await b.evalJs(MUSIC);
      if (m.state === "BASE" && m.trackId === "02-ashfall-haven" && !m.transit) { abortLat = +(((Date.now() - tEnd) / 1000)).toFixed(2); abortMusic = m; break; }
      await sleep(80);
    }
  }
  log(`C abort: entered=${entered} alongIn=${alongIn} tEndFound=${!!tEnd} realmAfter=${realmAfter} abortLatencyS=${abortLat} boundS=1.7 music=${JSON.stringify(abortMusic)}`);
  const pass29b = entered && realmAfter === "ashfall" && abortLat !== null && abortLat <= 1.7;
  log(`RESULT F-GAME-29-abort ${pass29b ? "PASS" : "FAIL"} abortLatencyS=${abortLat}`);
  log(`RESULT F-GAME-29 ${pass29a && pass29b ? "PASS" : "FAIL"} crossing=${pass29a} abort=${pass29b}`);

  // ---------- F-GAME-3 spot ----------
  const boreEvidence = alongs.length >= 3 && Math.max(...alongs) >= 2;
  const passG3 = crossed === "ashfall" && entered && realmAfter === "ashfall" && lumRange > 0.5 && boreEvidence;
  log(`RESULT F-GAME-3-spot ${passG3 ? "PASS" : "FAIL"} crossed=${crossed} abortLeavesOrigin=${realmAfter === "ashfall"} lumRange=${lumRange} boreAlongSamples=${alongs.length} maxAlong=${alongs.length ? Math.max(...alongs) : null} (pulsation = mouth-luminance proxy, as demo72)`);
  log("C errors:", JSON.stringify(b.errors.slice(0, 3)));
} catch (e) { log("C ERROR", e.message); }
b.close(); process.exit(0);
