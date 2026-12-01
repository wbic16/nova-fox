// Probe73-B9: F-GAME-28 fold leg only. Gate quiet at the remote spot,
// establish the Ashfall rift, confirm the motif in band, walk (yaw
// away from the ring) to ~25 blocks from the ring inside the leash,
// then sprint: the fold should land ~1s into the sprint, with the
// motif present in band immediately before it.
import { boot, sleep, startPlay, MUSIC, POS, rootPcFromAccent, openRiftViaPanel } from "./rig73.mjs";
import { killMonster } from "./helpers73.mjs";
const log = (...a) => console.log(...a);
const b = await boot({ port: 9641 });
const SPOT = { x: 216, z: -120 };
const NEAREST_NG = `(() => { const st = NOVA_FOX3.state;
  let best = null;
  for (const m of NOVA_FOX3.sub.monsters) { if (!m.alive || m.realmId !== st.realm || m.kind === "wisp" || m.kind === "guardian") continue;
    const d = Math.hypot(m.gx*2+1 - st.pos.x, m.gy*2+1 - st.pos.z);
    if (!best || d < best.d) best = { id: m.id, d: +d.toFixed(1), kind: m.kind }; }
  return best; })()`;
const RINGDIST = `(() => { const L = NOVA_FOX3.state.riftLink; if (!L) return null;
  const st = NOVA_FOX3.state; return +Math.hypot(st.pos.x - L.a.x, st.pos.z - L.a.z).toFixed(1); })()`;
async function gateQuiet(label, maxMs = 240000) {
  const t0 = Date.now();
  let kills = 0;
  while (Date.now() - t0 < maxMs) {
    if (await b.evalJs("NOVA_FOX3.state.dead")) { await sleep(1500); continue; }
    await b.evalJs(`NOVA_FOX3.teleportTo(${SPOT.x}, ${SPOT.z})`);
    await sleep(350);
    const on = await b.evalJs("NOVA_FOX3.battleState().on");
    const near = await b.evalJs(NEAREST_NG);
    if (!on && near && near.d >= 80) { log(`B9 gate ${label}: quiet nearest=${near.d} kills=${kills}`); return true; }
    if (!near) return true;
    const ok = await killMonster(b, near.id, log, 30000);
    log(`B9 gate ${label}: kill id=${near.id} d=${near.d} ok=${ok}`);
    if (ok) kills++; else await sleep(800);
  }
  log(`B9 gate ${label}: TIMEOUT`);
  return false;
}
try {
  await startPlay(b, log);
  await sleep(600);
  const pals = await b.evalJs("NOVA_FOX3.palettes()");
  const pcAsh = rootPcFromAccent(pals.ashfall.accent);
  log("B9 expected ashfall rootPc:", pcAsh);
  await gateQuiet("fold");
  await b.evalJs(`NOVA_FOX3.teleportTo(${SPOT.x}, ${SPOT.z})`); await sleep(400);
  const opened = await openRiftViaPanel(b, "ashfall", log);
  let inBand = false;
  const tW = Date.now();
  while (Date.now() - tW < 12000) { const m = await b.evalJs(MUSIC); if (m.motif && m.motif.gainDb >= -18 && m.motif.gainDb <= -12 && m.motif.rootPc === pcAsh && !m.battleOn) { inBand = true; break; } await sleep(120); }
  log("B9 in band:", inBand, "ringDist:", await b.evalJs(RINGDIST));
  const ring = await b.evalJs(`(() => { const L = NOVA_FOX3.state.riftLink; return L ? { ax: L.a.x, az: L.a.z } : null; })()`);
  const fox0 = await b.evalJs(POS);
  const yawAway = Math.atan2(-(fox0.x - ring.ax), -(fox0.z - ring.az));
  await b.evalJs(`NOVA_FOX3.state.yaw = ${yawAway};`);
  // Positioning walk (walk speed) to ~25 blocks from the ring.
  await b.keyDown("w", "KeyW");
  const tP = Date.now();
  while (Date.now() - tP < 15000) {
    const d = await b.evalJs(RINGDIST);
    if (d !== null && d >= 24) break;
    await sleep(120);
  }
  await b.keyUp("w", "KeyW");
  const preSprint = await b.evalJs(MUSIC);
  log(`B9 positioned: ringDist=${await b.evalJs(RINGDIST)} music=${JSON.stringify(preSprint)}`);
  // Sprint to the fold.
  let tFold = null;
  const foldSamples = [];
  await b.keyDown("Shift", "ShiftLeft"); await b.keyDown("w", "KeyW");
  const tWalk = Date.now();
  while (Date.now() - tWalk < 25000) {
    const open = await b.evalJs("NOVA_FOX3.portalState().open");
    const m = await b.evalJs(MUSIC);
    foldSamples.push({ t: +(((Date.now() - tWalk) / 1000)).toFixed(2), open, motif: m.motif, battleOn: m.battleOn, realm: m.realm, transit: m.transit });
    if (!open && tFold === null) { tFold = Date.now(); log("B9 fold at sprint t=" + ((tFold - tWalk) / 1000).toFixed(2)); }
    if (tFold && Date.now() - tFold > 3500) break;
    await sleep(90);
  }
  await b.keyUp("w", "KeyW"); await b.keyUp("Shift", "ShiftLeft");
  const preFold = foldSamples.filter((s) => tFold && (tWalk + s.t * 1000) < tFold).slice(-3);
  let settleLat = null;
  if (tFold) {
    const after = foldSamples.filter((s) => (tWalk + s.t * 1000) >= tFold);
    const settled = after.find((s) => !s.motif || s.motif.gainDb <= -40);
    if (settled) settleLat = +(settled.t - (tFold - tWalk) / 1000).toFixed(2);
  }
  const preFoldPresent = preFold.length > 0 && !!preFold[preFold.length - 1].motif && preFold[preFold.length - 1].motif.gainDb >= -18 && preFold[preFold.length - 1].motif.gainDb <= -12;
  const preFoldBattle = preFold.some((s) => s.battleOn);
  const stayedNova = foldSamples.every((s) => s.realm === "nova" && !s.transit);
  const pass = opened && inBand && tFold !== null && settleLat !== null && settleLat <= 2.0 && preFoldPresent && !preFoldBattle && stayedNova;
  log(`B9 fold samples: ${JSON.stringify(foldSamples)}`);
  log(`RESULT F-GAME-28-fold ${pass ? "PASS" : "FAIL"} settleLatencyS=${settleLat} boundS=2.0 motifPresentBeforeFold=${preFoldPresent} battleBeforeFold=${preFoldBattle} stayedNovaNoTransit=${stayedNova} preSprintMotif=${JSON.stringify(preSprint.motif)}`);
  log("B9 errors:", JSON.stringify(b.errors.slice(0, 3)));
} catch (e) { log("B9 ERROR", e.message); }
b.close(); process.exit(0);
