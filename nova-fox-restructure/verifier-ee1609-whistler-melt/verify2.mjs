// EE1609 VERIFIER pass 2 — warm-sand A/B ratio, whistle pitch (scheduled-freq log),
// Whistler blink + grin via CDP screencast frame stream.
import { writeFileSync, mkdirSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import { launch, bootGame, sleep } from "./cdp-base.mjs";
import { decodePng, regionAvg } from "./png.mjs";

const here = dirname(fileURLToPath(import.meta.url));
const framesDir = join(here, "frames2");
mkdirSync(framesDir, { recursive: true });
const gameDir = process.argv[2];
const OUT = { warm: {}, whistler: {} };
const log = (...a) => console.log(...a);
const ctx = await launch(9475, gameDir);
const { evalJs, shot, key, send } = ctx;

const frames = [];
ctx.onEvent((method, params) => {
  if (method === "Page.screencastFrame") {
    const idx = frames.length;
    const file = `f${String(idx).padStart(4, "0")}.jpg`;
    writeFileSync(join(framesDir, file), Buffer.from(params.data, "base64"));
    frames.push({ idx, file, ts: params.metadata.timestamp, wall: Date.now() });
    send("Page.screencastFrameAck", { sessionId: params.sessionId }).catch(() => {});
  }
});

try {
  OUT.boot = await bootGame(ctx, 800, 500);
  await key("w", "KeyW", 60);
  await sleep(300);
  OUT.boot.audio = await evalJs("NOVA_FOX3.audioState()");
  OUT.boot.narrationAtBoot = await evalJs("(() => { const s=NOVA_FOX3.narration.state(); return {ended:s.ended, speaking:s.speaking, pending:s.pending}; })()");
  OUT.boot.sandNearSpawn = await evalJs(`(async () => {
    const W = await import('./world.js'); const sub=NOVA_FOX3.sub; const out=[];
    for (let x=4;x<=13;x++) for (let z=4;z<=13;z++) if (W.isSandBearingAt(sub,'nova',x,z)) out.push({x,z,d:+Math.hypot(x+0.5-8.5,z+0.5-8.5).toFixed(2)});
    return out; })()`);
  log("BOOT2", JSON.stringify(OUT.boot));

  // ================= WARM SAND A/B (near vs far ground in the same frames) =================
  const cell = { x: 18, z: 5 };
  const tTele = Date.now();
  await evalJs(`NOVA_FOX3.teleportTo(${cell.x}, ${cell.z})`);
  await evalJs("(() => { const st=NOVA_FOX3.state; st.yaw=-Math.PI/2; st.pitch=-0.62; })()");
  const warmSeries = [];
  let beatAt = null;
  for (let i = 0; i < 9; i++) {
    const t = Date.now() - tTele;
    const png = await shot();
    writeFileSync(join(here, `warm2-${i}.png`), png);
    const img = decodePng(png);
    const near = regionAvg(img, 300, 385, 500, 490);
    const far = regionAvg(img, 300, 250, 500, 325);
    const lum = (c) => (c.r + c.g + c.b) / 3;
    warmSeries.push({ t, near, far, nearLum: +lum(near).toFixed(2), farLum: +lum(far).toFixed(2), ratio: +(lum(near) / lum(far)).toFixed(4) });
    const nar = await evalJs("(() => { const s=NOVA_FOX3.narration.state(); return {ended:s.ended, speaking:s.speaking, pending:s.pending, toast: document.body.innerText.includes('warming under your paws')}; })()");
    if (beatAt === null && (nar.toast || (nar.ended || []).includes("BEAT-warmsand") || nar.speaking === "BEAT-warmsand")) beatAt = { t, nar };
    // re-pin view (physics may settle the fox)
    await evalJs("(() => { const st=NOVA_FOX3.state; st.yaw=-Math.PI/2; st.pitch=-0.62; })()");
    await sleep(150);
  }
  OUT.warm = { cell, series: warmSeries, beatAt, narrationEnd: await evalJs("(() => { const s=NOVA_FOX3.narration.state(); return {ended:s.ended}; })()") };
  log("WARM2", JSON.stringify(OUT.warm));

  // ================= WHISTLER (screencast) =================
  await evalJs("NOVA_FOX3.teleportTo(8, 8)");
  await sleep(500);
  const audioMark = await evalJs("window.__audioLog.length");
  const spawn = await evalJs("(() => { const m=NOVA_FOX3.sub.spawnMonster('nova', 7, 4, 'flicker'); return {id:m.id, gx:m.gx, gy:m.gy, hp:m.hp}; })()");
  OUT.whistler.spawn = spawn;
  const aim = async () => evalJs(`(() => { const st=NOVA_FOX3.state; const m=NOVA_FOX3.sub.monsters.find(mm=>mm.id===${spawn.id});
    if (!m) return null; const wx=m.gx*2+1, wz=m.gy*2+1; const dx=wx-st.pos.x, dz=wz-st.pos.z;
    st.yaw=Math.atan2(-dx,-dz); st.pitch=-0.02;
    return {wx, wz, dist:+Math.hypot(dx,dz).toFixed(2), engaged:!!m.engaged, aggro:!!m.aggro, phase:m.phase, alive:m.alive, gx:m.gx, gy:m.gy, hp:m.hp, foxHp: st.hp}; })()`);
  await send("Page.startScreencast", { format: "jpeg", quality: 55, maxWidth: 800, maxHeight: 500, everyNthFrame: 1 });
  const castStartWall = Date.now();
  const samples = [];
  let sawEngaged = false;
  // encounter phase: ~26 s, keep the monster 2.2–4.5 blocks off
  while (Date.now() - castStartWall < 26000) {
    const a = await aim();
    if (a) {
      if (a.engaged) sawEngaged = true;
      samples.push({ wall: Date.now(), phase: "encounter", ...a, opacity: await evalJs(`NOVA_FOX3.monsterOpacity(${spawn.id})`), whistles: (await evalJs("NOVA_FOX3.sfxStats()")).whistles || 0 });
      if (a.dist < 2.1) { await evalJs(`NOVA_FOX3.teleportTo(${Math.floor(a.wx - 6)}, ${Math.floor(a.wz)})`); await aim(); }
    }
    await sleep(240);
  }
  // disengage phase
  let tDis = null;
  await evalJs("NOVA_FOX3.teleportTo(70, 70)");
  const dStart = Date.now();
  while (Date.now() - dStart < 20000) {
    const a = await evalJs(`(() => { const m=NOVA_FOX3.sub.monsters.find(mm=>mm.id===${spawn.id}); return m ? {engaged:!!m.engaged, aggro:!!m.aggro, alive:m.alive, gx:m.gx, gy:m.gy} : null; })()`);
    samples.push({ wall: Date.now(), phase: "away", ...a });
    if (sawEngaged && a && !a.engaged && !a.aggro) { tDis = Date.now(); break; }
    await sleep(120);
  }
  OUT.whistler.tDisWall = tDis;
  if (tDis) {
    const a0 = await evalJs(`(() => { const m=NOVA_FOX3.sub.monsters.find(mm=>mm.id===${spawn.id}); return {wx:m.gx*2+1, wz:m.gy*2+1}; })()`);
    await evalJs(`NOVA_FOX3.teleportTo(${Math.floor(a0.wx - 6)}, ${Math.floor(a0.wz)})`);
    const rStart = Date.now();
    while (Date.now() - rStart < 7000) {
      const a = await aim();
      samples.push({ wall: Date.now(), phase: "return", ...(a || {}) });
      await sleep(240);
    }
  }
  await send("Page.stopScreencast");
  OUT.whistler.samples = samples;
  OUT.whistler.sawEngaged = sawEngaged;
  OUT.whistler.audioLog = await evalJs(`window.__audioLog.slice(${audioMark})`);
  OUT.whistler.sfxStats = await evalJs("NOVA_FOX3.sfxStats()");
  OUT.whistler.frames = frames;
  OUT.errors = ctx.consoleErrors;
  writeFileSync(join(here, "verify2-output.json"), JSON.stringify(OUT, null, 1));
  log("WHISTLER2 frames", frames.length, "sawEngaged", sawEngaged, "tDis", tDis, "sfx", JSON.stringify(OUT.whistler.sfxStats));
  log("DONE2");
} catch (e) {
  OUT.fatal = e.message;
  try { writeFileSync(join(here, "verify2-output.json"), JSON.stringify(OUT, null, 1)); } catch (e2) {}
  console.error("FATAL", e);
} finally { ctx.kill(); }
