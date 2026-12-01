// Probe73-B5: F-GAME-27 + F-GAME-28 at a pack-cleared spot in Nova.
// (B/B2/B4 showed a stationary or kiting fox is reached by converging
// engaged monsters within seconds anywhere uncleared — F-GAME-33's
// known aggression, not part of demo73. Clearing is the played path
// a player would take: kill the local pack with real strikes first.)
import { boot, sleep, startPlay, MUSIC, POS, rootPcFromAccent, openRiftViaPanel } from "./rig73.mjs";
import { clearMonstersNear } from "./helpers73.mjs";
const log = (...a) => console.log(...a);
const b = await boot({ port: 9633 });
const SPOT = { x: 216, z: -120 };
function bandWindow(samples, pc, dest, minDur) {
  for (let i = 0; i < samples.length; i++) {
    const s = samples[i];
    if (s.motif && s.motif.gainDb >= -18 && s.motif.gainDb <= -12 && s.motif.rootPc === pc && s.motif.destRealm === dest && s.state === "BASE" && !s.battleOn) {
      let j = i;
      while (j < samples.length) {
        const q = samples[j];
        if (!(q.motif && q.motif.gainDb >= -18 && q.motif.gainDb <= -12 && q.motif.rootPc === pc && q.motif.destRealm === dest && q.state === "BASE" && !q.battleOn)) break;
        j++;
      }
      if (samples[j - 1].t - s.t >= minDur) return { start: s.t, end: samples[j - 1].t, count: j - i };
    }
  }
  return null;
}
try {
  await startPlay(b, log);
  await sleep(600);
  const pals = await b.evalJs("NOVA_FOX3.palettes()");
  const pcAsh = rootPcFromAccent(pals.ashfall.accent);
  const pcOrc = rootPcFromAccent(pals.orchid.accent);
  log(`B5 expected rootPc ashfall=${pcAsh} orchid=${pcOrc}`);
  await b.evalJs(`NOVA_FOX3.teleportTo(${SPOT.x}, ${SPOT.z})`); await sleep(700);
  const killed = await clearMonstersNear(b, SPOT.x, SPOT.z, 80, log);
  log("B5 cleared spot pack:", JSON.stringify(killed));
  await b.evalJs(`NOVA_FOX3.teleportTo(${SPOT.x}, ${SPOT.z})`); await sleep(700);
  await b.waitFor("!NOVA_FOX3.battleState().on", 20000, "battle off at spot");
  await sleep(800);

  // ---------- F-GAME-27 ----------
  const opened = await openRiftViaPanel(b, "ashfall", log);
  const tOpen = Date.now();
  const samples = [];
  while (Date.now() - tOpen < 14000) {
    const m = await b.evalJs(MUSIC);
    samples.push({ t: +(((Date.now() - tOpen) / 1000)).toFixed(2), motif: m.motif, state: m.state, battleOn: m.battleOn });
    await sleep(100);
  }
  const firstInBand = samples.find((s) => s.motif && s.motif.gainDb >= -18 && s.motif.gainDb <= -12);
  const win = bandWindow(samples, pcAsh, "ashfall", 6);
  const overdone = samples.some((s) => s.motif && s.motif.gainDb > -12);
  const wrongRoot = samples.some((s) => s.motif && s.motif.rootPc !== pcAsh);
  const battleSamples = samples.filter((s) => s.battleOn).length;
  log(`B5 F27 samples=${samples.length} firstInBand=${JSON.stringify(firstInBand)} window=${JSON.stringify(win)} overdone=${overdone} wrongRoot=${wrongRoot} battleSamples=${battleSamples} gains=${JSON.stringify(samples.map((s) => (s.motif ? s.motif.gainDb : null)).filter((_, i) => i % 9 === 0))}`);
  const pass27 = opened && !!win && !overdone && !wrongRoot;
  log(`RESULT F-GAME-27 ${pass27 ? "PASS" : "FAIL"} opened=${opened} firstInBandAtS=${firstInBand && firstInBand.t} holdWindow=${JSON.stringify(win)} overdone=${overdone} wrongRoot=${wrongRoot} battleSamples=${battleSamples} expectedRootPc=${pcAsh}`);

  // ---------- F-GAME-28 fold ----------
  let tFold = null;
  const foldSamples = [];
  await b.keyDown("Shift", "ShiftLeft"); await b.keyDown("w", "KeyW");
  const tWalk = Date.now();
  while (Date.now() - tWalk < 40000) {
    const open = await b.evalJs("NOVA_FOX3.portalState().open");
    const m = await b.evalJs(MUSIC);
    foldSamples.push({ t: +(((Date.now() - tWalk) / 1000)).toFixed(2), open, motif: m.motif, battleOn: m.battleOn });
    if (!open && tFold === null) { tFold = Date.now(); log("B5 fold at walk t=" + ((tFold - tWalk) / 1000).toFixed(2)); }
    if (tFold && Date.now() - tFold > 3500) break;
    await sleep(110);
  }
  await b.keyUp("w", "KeyW"); await b.keyUp("Shift", "ShiftLeft");
  const preFold = foldSamples.filter((s) => tFold && (tWalk + s.t * 1000) < tFold).slice(-3);
  let settleLat = null;
  if (tFold) {
    const after = foldSamples.filter((s) => (tWalk + s.t * 1000) >= tFold);
    const settled = after.find((s) => !s.motif || s.motif.gainDb <= -40);
    if (settled) settleLat = +(settled.t - (tFold - tWalk) / 1000).toFixed(2);
  }
  const preFoldPresent = preFold.length > 0 && !!preFold[preFold.length - 1].motif && preFold[preFold.length - 1].motif.gainDb >= -18;
  const pass28a = tFold !== null && settleLat !== null && settleLat <= 2.0 && preFoldPresent;
  log(`B5 F28 fold: preFold=${JSON.stringify(preFold)} settleLatencyS=${settleLat} boundS=2.0`);
  log(`RESULT F-GAME-28-fold ${pass28a ? "PASS" : "FAIL"} settleLatencyS=${settleLat} motifPresentBeforeFold=${preFoldPresent}`);

  // ---------- F-GAME-28 retarget ----------
  await b.evalJs(`NOVA_FOX3.teleportTo(${SPOT.x}, ${SPOT.z})`); await sleep(700);
  const opened2 = await openRiftViaPanel(b, "ashfall", log);
  let inBand = false;
  const tW = Date.now();
  while (Date.now() - tW < 12000) { const m = await b.evalJs(MUSIC); if (m.motif && m.motif.gainDb >= -18 && m.motif.gainDb <= -12 && m.motif.rootPc === pcAsh && !m.battleOn) { inBand = true; break; } await sleep(120); }
  log("B5 retarget precondition ashfall in band:", inBand);
  const tRe = Date.now();
  const opened3 = await openRiftViaPanel(b, "orchid", log);
  const reSamples = [];
  while (Date.now() - tRe < 14000) {
    const m = await b.evalJs(MUSIC);
    reSamples.push({ t: +(((Date.now() - tRe) / 1000)).toFixed(2), motif: m.motif, state: m.state, battleOn: m.battleOn });
    await sleep(80);
  }
  const roots = reSamples.map((s) => (s.motif ? s.motif.rootPc : null));
  const lastAsh = roots.lastIndexOf(pcAsh);
  const firstOrc = roots.indexOf(pcOrc);
  const interleaved = lastAsh !== -1 && firstOrc !== -1 && firstOrc < lastAsh;
  const transitions = [];
  let prev = undefined;
  for (const s of reSamples) { const key = s.motif ? `${s.motif.destRealm}:${s.motif.rootPc}:${s.motif.gainDb}` : "null"; if (key !== prev) { transitions.push({ t: s.t, key }); prev = key; } }
  const winOrc = bandWindow(reSamples.filter((s) => s.t >= 4), pcOrc, "orchid", 4);
  const reBattle = reSamples.filter((s) => s.battleOn).length;
  log(`B5 F28 retarget: samples=${reSamples.length} lastAshIdx=${lastAsh} firstOrcIdx=${firstOrc} interleaved=${interleaved} orchidWindow=${JSON.stringify(winOrc)} battleSamples=${reBattle} transitions=${JSON.stringify(transitions.slice(0, 16))}`);
  const pass28b = opened2 && inBand && opened3 && !interleaved && !!winOrc;
  log(`RESULT F-GAME-28-retarget ${pass28b ? "PASS" : "FAIL"} inBandBefore=${inBand} interleaved=${interleaved} orchidWindow=${JSON.stringify(winOrc)} battleSamples=${reBattle} expectedOrchidPc=${pcOrc}`);
  log(`RESULT F-GAME-28 ${pass28a && pass28b ? "PASS" : "FAIL"} fold=${pass28a} retarget=${pass28b}`);
  log("B5 errors:", JSON.stringify(b.errors.slice(0, 3)));
} catch (e) { log("B5 ERROR", e.message); }
b.close(); process.exit(0);
