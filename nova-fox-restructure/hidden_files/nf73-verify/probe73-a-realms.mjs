// Probe73-A: F-GAME-26 — each realm plays its own loop; Trust Fall silent.
// Travel is the played path: realms panel (M) -> click destination row ->
// hold W through the bore. Usage: node probe73-a-realms.mjs <port> <dest1,dest2,...>
// Also spot-checks F-GAME-7 live applied palettes for the four realms the
// demo72 verifier checked, when visited.
import { boot, sleep, startPlay, MUSIC, POS } from "./rig73.mjs";
const log = (...a) => console.log(...a);
const port = +(process.argv[2] || 9622);
const dests = (process.argv[3] || "ashfall").split(",");
const EXPECT_TRACK = {
  nova: "01-nova-prime", ashfall: "02-ashfall-haven", "ni-knight": "03-ni-knight",
  logos: "04-logos-prime", elven: "05-elven-path", orchid: "06-orchid-flow",
  halycon: "07-halycon-vector", delta: "08-delta-wood", willow: "09-best-willow",
  plain: "10-plain-view", trust: null,
};
const EXPECT_PAL = {
  nova: { fog: 0x020202, hemiSky: 0x7c7c7c },
  ashfall: { fog: 0x1b1b02, hemiSky: 0x7cd0d0 },
  "ni-knight": { fog: 0x1b1b05, hemiSky: 0x7cd0d0 },
  logos: { fog: 0x1b1b08, hemiSky: 0x7cd0d0 },
};
const b = await boot({ port });
const results = {};
async function livePal(id) {
  if (!EXPECT_PAL[id]) return null;
  const pn = await b.evalJs("NOVA_FOX3.paletteNow()");
  const vs = await b.evalJs("NOVA_FOX3.viewState()");
  const ok = pn.realm === id && pn.applied === id && pn.fog === EXPECT_PAL[id].fog && pn.tableFog === EXPECT_PAL[id].fog && vs.fog === EXPECT_PAL[id].fog && vs.hemi === EXPECT_PAL[id].hemiSky;
  log(`A livePal ${id}: paletteNow=${JSON.stringify(pn)} viewFog=${vs.fog} viewHemi=${vs.hemi} ok=${ok}`);
  return ok;
}
async function checkMusic(dest, tArr, label) {
  const want = EXPECT_TRACK[dest];
  const t0 = Date.now();
  let matchAt = null, last = null, sawFight = false;
  while (Date.now() - t0 < 15000) {
    const m = await b.evalJs(MUSIC);
    last = m;
    if (m.state === "FIGHT") sawFight = true;
    if (m.state === "BASE" && m.trackId === want && !m.pendingSwap) { matchAt = Date.now(); break; }
    await sleep(120);
  }
  const lat = matchAt ? +(((matchAt - tArr) / 1000)).toFixed(2) : null;
  const pass = matchAt !== null && lat <= 3.0;
  log(`RESULT F-GAME-26-${label} ${pass ? "PASS" : "FAIL"} realm=${dest} wantTrack=${want} latencyS=${lat} boundS=3.0 sawFight=${sawFight} last=${JSON.stringify(last)}`);
  results[dest] = pass;
  return pass;
}
async function cross(dest) {
  await b.evalJs("NOVA_FOX3.teleportTo(8, 8)"); await sleep(500);
  await b.key("m", "KeyM"); await sleep(800);
  const row = await b.evalJs(`(() => { const el = document.querySelector('[data-portal="${dest}"]'); if (!el) return null;
    const r = el.getBoundingClientRect(); return { x: r.left + r.width/2, y: r.top + r.height/2, w: r.width, h: r.height }; })()`);
  log(`A panel row ${dest}:`, JSON.stringify(row));
  if (!row) { log(`RESULT F-GAME-26-${dest} FAIL no panel row`); results[dest] = false; return false; }
  await b.mouseClick(row.x, row.y); await sleep(900);
  log(`A portal to ${dest}:`, JSON.stringify(await b.evalJs("NOVA_FOX3.portalState()")));
  await b.keyDown("w", "KeyW");
  // poll for arrival to timestamp it tightly
  let tArr = null;
  const t0 = Date.now();
  while (Date.now() - t0 < 60000) {
    const r = await b.evalJs("NOVA_FOX3.state.realm");
    if (r === dest) { tArr = Date.now(); break; }
    await sleep(150);
  }
  await b.keyUp("w", "KeyW");
  log(`A crossed to ${dest}:`, tArr !== null, JSON.stringify(await b.evalJs(POS)));
  if (!tArr) { log(`RESULT F-GAME-26-${dest} FAIL crossing timed out`); results[dest] = false; return false; }
  await b.waitFor("NOVA_FOX3.state.onGround", 10000, "grounded " + dest);
  await checkMusic(dest, tArr, dest);
  await livePal(dest);
  return true;
}
try {
  await startPlay(b, log);
  await sleep(500);
  // Nova is the spawn realm: check its loop from spawn (tArr = now-3s window check separately)
  const m0 = await b.evalJs(MUSIC);
  const novaOk = m0.state === "BASE" && m0.trackId === "01-nova-prime";
  log(`RESULT F-GAME-26-nova-spawn ${novaOk ? "PASS" : "FAIL"} music=${JSON.stringify(m0)}`);
  results.nova = novaOk;
  await livePal("nova");
  for (const d of dests) { await cross(d); }
  log("A SUMMARY F-GAME-26:", JSON.stringify(results));
  log("A errors:", JSON.stringify(b.errors.slice(0, 3)));
} catch (e) { log("A ERROR", e.message); log("A SUMMARY F-GAME-26 partial:", JSON.stringify(results)); }
b.close(); process.exit(0);
