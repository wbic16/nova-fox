// EE1609 VERIFIER — Nova Fox demo126 (EE1603 consumer build), falsifiable loop first pass.
// Verification only: drives the real client (headless Chromium, CDP, harness idiom),
// observes client state + rendered pixels + the WebAudio graph. No game files modified.
import { writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import { launch, bootGame, sleep } from "./cdp-base.mjs";
import { decodePng, regionAvg } from "./png.mjs";

const here = dirname(fileURLToPath(import.meta.url));
const gameDir = process.argv[2];
const OUT = { boot: null, warm: {}, whistler: {}, sandpower: {}, melt: {}, errors: [] };
const log = (...a) => console.log(...a);
const ctx = await launch(9473, gameDir);
const { evalJs, waitFor, shot, key } = ctx;

async function shotAnalyzed(name, regions) {
  const png = await shot();
  writeFileSync(join(here, name), png);
  const img = decodePng(png);
  const res = { name, w: img.w, h: img.h, regions: {} };
  for (const [rn, r] of Object.entries(regions)) res.regions[rn] = regionAvg(img, r[0], r[1], r[2], r[3]);
  return { img, res };
}
function eyeCounts(img) {
  // central box where a faced monster's head sits; split left/right of screen centre
  const box = { x0: 400, x1: 880, y0: 80, y1: 460 };
  let L = 0, R = 0, Lw = 0, Rw = 0, minx = 1e9, maxx = -1, miny = 1e9, maxy = -1;
  for (let y = box.y0; y < box.y1; y++) for (let x = box.x0; x < box.x1; x++) {
    const k = (y * img.w + x) * 4; const r = img.data[k], g = img.data[k + 1], b = img.data[k + 2];
    const eye = g > 175 && b > 175 && r > 140 && Math.abs(g - b) < 45 && b >= r - 15;
    if (eye) { if (x < 640) L++; else R++; if (x < minx) minx = x; if (x > maxx) maxx = x; if (y < miny) miny = y; if (y > maxy) maxy = y; }
    const white = r > 205 && g > 205 && b > 205 && Math.max(r, g, b) - Math.min(r, g, b) < 28;
    if (white) { if (x < 640) Lw++; else Rw++; }
  }
  return { leftEye: L, rightEye: R, leftWhite: Lw, rightWhite: Rw, eyeBox: maxx >= 0 ? { minx, maxx, miny, maxy } : null };
}

try {
  OUT.boot = await bootGame(ctx);
  log("BOOT", JSON.stringify(OUT.boot));
  // unlock audio with a real key event (the game's own gesture listeners)
  await key("w", "KeyW", 60);
  await sleep(400);
  OUT.boot.audio = await evalJs("NOVA_FOX3.audioState()");
  OUT.boot.sandSkill0 = await evalJs("NOVA_FOX3.sandSkill()");
  log("AUDIO", JSON.stringify(OUT.boot.audio), "SKILL0", JSON.stringify(OUT.boot.sandSkill0));

  // ---------- scan sand candidates through the tree's own world.js against the live sub ----------
  const scan = await evalJs(`(async () => {
    const W = await import('./world.js');
    const sub = NOVA_FOX3.sub; const out = [];
    for (let x=-70;x<90;x++) for (let z=-70;z<90;z++) {
      if (!W.isSandBearingAt(sub,'nova',x,z)) continue;
      const h = W.heightAt('nova',x,z);
      let sandN=0; for (let dx=-2;dx<=2;dx++) for (let dz=-2;dz<=2;dz++) if (W.isSandBearingAt(sub,'nova',x+dx,z+dz)) sandN++;
      let lowN=Infinity; for (const [dx,dz] of [[1,0],[-1,0],[0,1],[0,-1]]) lowN=Math.min(lowN, W.heightAt('nova',x+dx,z+dz));
      out.push({x,z,h,sandN,drop:h-lowN,dist:Math.hypot(x-8,z-8)});
    }
    const flat = out.filter(c=>c.sandN>=20).sort((a,b)=>a.dist-b.dist).slice(0,6);
    const slope = out.filter(c=>c.drop>=1 && c.sandN>=10 && c.dist>10).sort((a,b)=>a.dist-b.dist).slice(0,8);
    return { total: out.length, flat, slope, warmTint: W.warmTintFor('nova'), mult1: W.thermalWarmMultiplier('nova',1) };
  })()`);
  OUT.warm.scan = scan;
  log("SCAN", JSON.stringify(scan));

  // ================= F-GAME-77 WARM SAND =================
  const wc = scan.flat[0];
  OUT.warm.cell = wc;
  // baseline: stand on a NON-sand cell 6 blocks west of the patch, look at the patch centre, pitch down
  const tTele = Date.now();
  await evalJs(`NOVA_FOX3.teleportTo(${wc.x}, ${wc.z})`);
  OUT.warm.teleportDoneMs = Date.now() - tTele;
  await evalJs(`(() => { const st=NOVA_FOX3.state; st.pitch=-1.05; st.yaw=${Math.atan2(-1, 0)}; })()`); // face -x? yaw set below properly
  // face forward (+z view is yaw=pi?) — set yaw so camera looks toward +x: forward=(-sin yaw,-cos yaw); want (1,0): yaw=-pi/2
  await evalJs(`(() => { const st=NOVA_FOX3.state; st.yaw=-Math.PI/2; st.pitch=-1.05; })()`);
  const groundReg = { ground: [440, 470, 840, 720], sky: [440, 40, 840, 200] };
  const warmShots = [];
  let toastAt = null, brightAt = null, baseAvg = null;
  const t0 = Date.now();
  for (let i = 0; i < 14; i++) {
    const t = Date.now() - t0;
    const { res } = await shotAnalyzed(`warm-${i}.png`, groundReg);
    const g = res.regions.ground; const lum = (g.r + g.g + g.b) / 3;
    if (baseAvg === null) baseAvg = lum;
    if (brightAt === null && baseAvg && lum > baseAvg * 1.05) brightAt = t;
    warmShots.push({ t, ground: g, sky: res.regions.sky, lum: +lum.toFixed(2) });
    if (toastAt === null) {
      const seen = await evalJs(`(() => { const s=NOVA_FOX3.narration.state(); return { ended: s.ended, speaking: s.speaking, pending: s.pending, bodyHas: document.body.innerText.includes('warming under your paws') }; })()`);
      if (seen.bodyHas || (seen.ended || []).includes("BEAT-warmsand") || seen.speaking === "BEAT-warmsand" || (seen.pending || []).includes("BEAT-warmsand")) toastAt = { t, seen };
    }
    await sleep(120);
  }
  OUT.warm.shots = warmShots;
  OUT.warm.toastAt = toastAt;
  OUT.warm.brightAtMs = brightAt;
  OUT.warm.foxPos = await evalJs("NOVA_FOX3.foxPos()");
  log("WARM", JSON.stringify({ cell: wc, toastAt, brightAt, first: warmShots[0], last: warmShots[warmShots.length - 1] }));

  // ---- pre-skill melt refusal (F-GAME-89 gate leg): Backslash before any defeat ----
  const fluxBeforeRefusal = await evalJs("NOVA_FOX3.sandSkill()");
  const meltBeforeRefusal = await evalJs("NOVA_FOX3.meltState()");
  await key("\\", "Backslash", 90);
  await sleep(700);
  OUT.melt.refusalLeg = { skillBefore: fluxBeforeRefusal, meltBefore: meltBeforeRefusal,
    meltAfter: await evalJs("NOVA_FOX3.meltState()"), skillAfter: await evalJs("NOVA_FOX3.sandSkill()") };
  log("REFUSAL", JSON.stringify(OUT.melt.refusalLeg));

  // ================= F-GAME-90 THE WHISTLER =================
  await evalJs("NOVA_FOX3.teleportTo(8, 8)");
  await sleep(600);
  const foxCell = await evalJs("(() => { const st=NOVA_FOX3.state; return {cx: Math.floor(st.pos.x/2), cz: Math.floor(st.pos.z/2), x: st.pos.x, z: st.pos.z}; })()");
  const spawn = await evalJs(`(() => { const m = NOVA_FOX3.sub.spawnMonster('nova', ${foxCell.cx + 3}, ${foxCell.cz}, 'flicker'); return { id: m.id, gx: m.gx, gy: m.gy, hp: m.hp }; })()`);
  OUT.whistler.spawn = spawn;
  log("FLICKER SPAWN", JSON.stringify(spawn), "foxCell", JSON.stringify(foxCell));
  const aimAt = async (id) => evalJs(`(() => { const st=NOVA_FOX3.state; const m=NOVA_FOX3.sub.monsters.find(mm=>mm.id===${id});
    if (!m) return null; const wx=m.gx*2+1, wz=m.gy*2+1; const dx=wx-st.pos.x, dz=wz-st.pos.z;
    st.yaw=Math.atan2(-dx,-dz); st.pitch=-0.05; return {wx,wz,dist:Math.hypot(dx,dz), engaged: !!m.engaged, aggro: !!m.aggro, phase: m.phase, alive: m.alive, gx: m.gx, gy: m.gy}; })()`);
  const audioMark = await evalJs("window.__audioLog ? window.__audioLog.length : -1");
  const whistle0 = await evalJs("NOVA_FOX3.sfxStats()");
  const burst = [];
  let engagedAt = null, whistleStatsAt = null;
  const w0 = Date.now();
  for (let i = 0; i < 22; i++) {
    const t = Date.now() - w0;
    const aim = await aimAt(spawn.id);
    if (aim && aim.dist < 3.2) { // step back to keep the head framed
      await evalJs(`NOVA_FOX3.teleportTo(${Math.floor(aim.wx - 6)}, ${Math.floor(aim.wz)})`);
      await aimAt(spawn.id);
    }
    const { img } = await shotAnalyzed(`flicker-${i}.png`, {});
    const ec = eyeCounts(img);
    const stats = await evalJs("NOVA_FOX3.sfxStats()");
    if (engagedAt === null && aim && aim.engaged) engagedAt = t;
    if (whistleStatsAt === null && (stats.whistles || 0) > (whistle0.whistles || 0)) whistleStatsAt = { t, whistles: stats.whistles };
    burst.push({ t, aim, eyes: ec, whistles: stats.whistles || 0, opacity: await evalJs(`NOVA_FOX3.monsterOpacity(${spawn.id})`) });
    await sleep(60);
  }
  OUT.whistler.burst = burst;
  OUT.whistler.engagedAtMs = engagedAt;
  OUT.whistler.whistleStatsAt = whistleStatsAt;
  OUT.whistler.audioLog = await evalJs(`window.__audioLog ? window.__audioLog.slice(${audioMark}) : null`);
  OUT.whistler.sfxStats = await evalJs("NOVA_FOX3.sfxStats()");
  log("WHISTLER burst summary", JSON.stringify(burst.map(b => ({ t: b.t, d: b.aim && +b.aim.dist.toFixed(1), eng: b.aim && b.aim.engaged, ph: b.aim && b.aim.phase, L: b.eyes.leftEye, R: b.eyes.rightEye, wh: b.whistles, op: b.opacity }))));
  log("WHISTLER audio", JSON.stringify(OUT.whistler.audioLog));

  // ---- grin after disengage: teleport far, find disengage time, return to viewing distance ----
  const grin = { steps: [] };
  await evalJs("NOVA_FOX3.teleportTo(70, 70)");
  let disAt = null; const d0 = Date.now();
  while (Date.now() - d0 < 20000) {
    const m = await evalJs(`(() => { const m=NOVA_FOX3.sub.monsters.find(mm=>mm.id===${spawn.id}); return m ? {engaged: !!m.engaged, aggro: !!m.aggro, alive: m.alive, gx: m.gx, gy: m.gy} : null; })()`);
    if (m && !m.engaged && !m.aggro && engagedAt !== null) { disAt = Date.now(); grin.monsterAtDis = m; break; }
    await sleep(200);
  }
  grin.disengagedAtMs = disAt ? disAt - w0 : null;
  if (disAt) {
    // stand 7 blocks from the monster, face it, shoot at +~0.9s and +~3.4s after disengage
    const place = await evalJs(`(() => { const m=NOVA_FOX3.sub.monsters.find(mm=>mm.id===${spawn.id}); const wx=m.gx*2+1, wz=m.gy*2+1;
      NOVA_FOX3.teleportTo(Math.floor(wx-7), Math.floor(wz)); return {wx, wz}; })()`);
    await aimAt(spawn.id);
    const wait1 = Math.max(0, 900 - (Date.now() - disAt)); await sleep(wait1);
    await aimAt(spawn.id);
    let s = await shotAnalyzed("grin-early.png", {}); grin.steps.push({ atMs: Date.now() - disAt, eyes: eyeCounts(s.img), place });
    const wait2 = Math.max(0, 3400 - (Date.now() - disAt)); await sleep(wait2);
    await aimAt(spawn.id);
    s = await shotAnalyzed("grin-late.png", {}); grin.steps.push({ atMs: Date.now() - disAt, eyes: eyeCounts(s.img) });
  }
  OUT.whistler.grin = grin;
  log("GRIN", JSON.stringify(grin));

  // ================= F-GAME-89 SAND POWER: real strike kill (the wisp, the teaching fight) =================
  const sp0 = await evalJs("NOVA_FOX3.sandSkill()");
  const wisp = await evalJs("(() => { const st=NOVA_FOX3.state; const m=NOVA_FOX3.sub.monsters.find(mm=>mm.id===st.wispId); return m ? {id:m.id, gx:m.gx, gy:m.gy, hp:m.hp, alive:m.alive} : null; })()");
  OUT.sandpower.before = { skill: sp0, wisp };
  let killed = null;
  if (wisp && wisp.alive) {
    const k0 = Date.now();
    while (Date.now() - k0 < 45000) {
      const aim = await evalJs(`(() => { const st=NOVA_FOX3.state; const m=NOVA_FOX3.sub.monsters.find(mm=>mm.id===${wisp.id});
        if (!m || !m.alive) return {dead:true};
        const wx=m.gx*2+1, wz=m.gy*2+1; const dx=wx-st.pos.x, dz=wz-st.pos.z; const dist=Math.hypot(dx,dz);
        st.yaw=Math.atan2(-dx,-dz); st.pitch=0.1;
        return {dist, hp:m.hp, alive:m.alive, foxHp: st.hp}; })()`);
      if (aim.dead) { killed = { ms: Date.now() - k0 }; break; }
      if (aim.dist > 4.2) await evalJs(`NOVA_FOX3.teleportTo(${Math.floor((wisp.gx * 2 + 1) - 3)}, ${wisp.gy * 2})`);
      await key("f", "KeyF", 80);
      await sleep(350);
      const now = await evalJs(`(() => { const m=NOVA_FOX3.sub.monsters.find(mm=>mm.id===${wisp.id}); return m ? {alive:m.alive, hp:m.hp} : {alive:false}; })()`);
      if (!now.alive) { killed = { ms: Date.now() - k0 }; break; }
    }
  }
  await sleep(800);
  OUT.sandpower.killed = killed;
  OUT.sandpower.after = await evalJs("NOVA_FOX3.sandSkill()");
  OUT.sandpower.eco = await evalJs("NOVA_FOX3.ecoState()");
  OUT.sandpower.narration = await evalJs("(() => { const s=NOVA_FOX3.narration.state(); return {ended: s.ended, speaking: s.speaking, pending: s.pending}; })()");
  OUT.sandpower.bodyHasSandPower = await evalJs("document.body.innerText.includes('Sand Power')");
  OUT.sandpower.board = await evalJs("(() => { try { const b=NOVA_FOX3.boardData(); return JSON.stringify(b).slice(0,2000); } catch(e){ return 'ERR '+e.message; } })()");
  log("SANDPOWER", JSON.stringify(OUT.sandpower));

  // ================= F-GAME-78 THE MELT =================
  const meltResults = [];
  for (const cand of scan.slope.slice(0, 4)) {
    if ((await evalJs("NOVA_FOX3.sandSkill()")).flux < 5) break;
    await evalJs(`NOVA_FOX3.teleportTo(${cand.x}, ${cand.z})`);
    await sleep(900); // settle on the ground
    const before = await evalJs(`(() => { const st=NOVA_FOX3.state; const fx=Math.floor(st.pos.x), fz=Math.floor(st.pos.z);
      return { fox: {x: st.pos.x, y: st.pos.y, z: st.pos.z}, cell: {x: fx, z: fz},
        groundHere: NOVA_FOX3.sub.groundHeightAt('nova', fx, fz),
        groundN: [[1,0],[-1,0],[0,1],[0,-1]].map(([dx,dz])=>NOVA_FOX3.sub.groundHeightAt('nova', fx+dx, fz+dz)),
        melt: NOVA_FOX3.meltState(), flux: NOVA_FOX3.sandSkill().flux, onGround: st.onGround }; })()`);
    await key("\\", "Backslash", 90);
    await sleep(1500);
    const after = await evalJs(`(() => { const st=NOVA_FOX3.state; const fx=Math.floor(st.pos.x), fz=Math.floor(st.pos.z);
      return { fox: {x: st.pos.x, y: st.pos.y, z: st.pos.z}, cell: {x: fx, z: fz},
        groundHere: NOVA_FOX3.sub.groundHeightAt('nova', fx, fz),
        melt: NOVA_FOX3.meltState(), flux: NOVA_FOX3.sandSkill().flux, onGround: st.onGround }; })()`);
    meltResults.push({ cand, before, after });
    log("MELT try", JSON.stringify({ cand, beforeGround: before.groundHere, afterGround: after.groundHere, beforeY: before.fox.y, afterY: after.fox.y, cells: after.melt.cells, events: after.melt.events, fluxB: before.flux, fluxA: after.flux }));
    if (after.melt.events > 0 && after.melt.cells.length) break;
  }
  OUT.melt.attempts = meltResults;
  OUT.melt.narration = await evalJs("(() => { const s=NOVA_FOX3.narration.state(); return {ended: s.ended, speaking: s.speaking}; })()");
  OUT.errors = ctx.consoleErrors;
  writeFileSync(join(here, "verify-output.json"), JSON.stringify(OUT, null, 1));
  log("DONE");
} catch (e) {
  OUT.fatal = e.message;
  try { writeFileSync(join(here, "verify-output.json"), JSON.stringify(OUT, null, 1)); } catch (e2) {}
  console.error("FATAL", e);
} finally { ctx.kill(); }
