// EE1609 VERIFIER pass 3 — guide dismissed (its own button), then:
//  warm-sand tint ratio + beat timing; Whistler blink (eye area vs the client's
//  own 3600 ms blink-cycle phase) and grin hold via screencast frames.
import { writeFileSync, mkdirSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import { launch, bootGame, sleep } from "./cdp-base.mjs";
import { decodePng, regionAvg } from "./png.mjs";

const here = dirname(fileURLToPath(import.meta.url));
const framesDir = join(here, "frames3");
mkdirSync(framesDir, { recursive: true });
const gameDir = process.argv[2];
const OUT = { warm: {}, whistler: {} };
const log = (...a) => console.log(...a);
const ctx = await launch(9477, gameDir);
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
  // dismiss the guide through its own button, as a player would
  OUT.guideDismiss = await evalJs(`(() => {
    const b = [...document.querySelectorAll('button')].find(x => x.textContent.includes('explore on my own'));
    if (b) { b.click(); return 'clicked'; } return 'not-found';
  })()`);
  await sleep(800);
  OUT.guideAfter = await evalJs("(() => { const g=document.getElementById('guide'); return { display: g ? g.style.display : null, current: NOVA_FOX3.guideCurrent() ? NOVA_FOX3.guideCurrent().id : null }; })()");
  log("GUIDE", JSON.stringify(OUT.guideDismiss), JSON.stringify(OUT.guideAfter));

  // ================= WARM SAND =================
  const cell = { x: 12, z: 4 };
  const nar0 = await evalJs("(() => { const s=NOVA_FOX3.narration.state(); return {ended:s.ended, speaking:s.speaking}; })()");
  const tTele = Date.now();
  await evalJs(`NOVA_FOX3.teleportTo(${cell.x}, ${cell.z})`);
  await evalJs("(() => { const st=NOVA_FOX3.state; st.yaw=-Math.PI/2; st.pitch=-0.9; })()");
  const series = []; let beatAt = null;
  for (let i = 0; i < 10; i++) {
    const t = Date.now() - tTele;
    const nar = await evalJs("(() => { const s=NOVA_FOX3.narration.state(); return {ended:s.ended, speaking:s.speaking, pending:s.pending, toast: document.body.innerText.includes('warming under your paws')}; })()");
    if (beatAt === null && (nar.toast || (nar.ended || []).includes("BEAT-warmsand") || nar.speaking === "BEAT-warmsand" || (nar.pending || []).includes("BEAT-warmsand"))) beatAt = { t, nar };
    const png = await shot();
    writeFileSync(join(here, `warm3-${i}.png`), png);
    const img = decodePng(png);
    const near = regionAvg(img, 320, 350, 480, 470);
    const far = regionAvg(img, 320, 185, 480, 245);
    const lum = (c) => (c.r + c.g + c.b) / 3;
    series.push({ t, near, far, nearLum: +lum(near).toFixed(2), farLum: +lum(far).toFixed(2), ratio: +(lum(near) / lum(far)).toFixed(4) });
    await evalJs("(() => { const st=NOVA_FOX3.state; st.yaw=-Math.PI/2; st.pitch=-0.9; })()");
    await sleep(120);
  }
  OUT.warm = { cell, nar0, series, beatAt, foxPos: await evalJs("NOVA_FOX3.foxPos()") };
  log("WARM3", JSON.stringify(OUT.warm));

  // ================= WHISTLER =================
  await evalJs("NOVA_FOX3.teleportTo(8, 8)");
  await sleep(500);
  const spawn = await evalJs("(() => { const m=NOVA_FOX3.sub.spawnMonster('nova', 7, 4, 'flicker'); return {id:m.id, gx:m.gx, gy:m.gy, hp:m.hp}; })()");
  OUT.whistler.spawn = spawn;
  const aim = async () => evalJs(`(() => { const st=NOVA_FOX3.state; const m=NOVA_FOX3.sub.monsters.find(mm=>mm.id===${spawn.id});
    if (!m) return null; const wx=m.gx*2+1, wz=m.gy*2+1; const dx=wx-st.pos.x, dz=wz-st.pos.z;
    st.yaw=Math.atan2(-dx,-dz); st.pitch=-0.02;
    return {wx, wz, dist:+Math.hypot(dx,dz).toFixed(2), engaged:!!m.engaged, aggro:!!m.aggro, phase:m.phase, alive:m.alive, gx:m.gx, gy:m.gy, foxHp: st.hp, perfNow: performance.now()}; })()`);
  await send("Page.startScreencast", { format: "jpeg", quality: 60, maxWidth: 800, maxHeight: 500, everyNthFrame: 1 });
  const samples = [];
  let sawEngaged = false;
  const c0 = Date.now();
  while (Date.now() - c0 < 30000) {
    const a = await aim();
    if (a) {
      if (a.engaged) sawEngaged = true;
      samples.push({ wall: Date.now(), seg: "encounter", ...a, opacity: await evalJs(`NOVA_FOX3.monsterOpacity(${spawn.id})`) });
      if (a.dist < 2.1) { await evalJs(`NOVA_FOX3.teleportTo(${Math.floor(a.wx - 6)}, ${Math.floor(a.wz)})`); await aim(); }
      if (a.dist > 5) { await evalJs(`NOVA_FOX3.teleportTo(${Math.floor(a.wx - 4)}, ${Math.floor(a.wz)})`); await aim(); }
    }
    await sleep(220);
  }
  // disengage, then watch from ~11 blocks (outside the observed re-close distance)
  let tDis = null;
  await evalJs("NOVA_FOX3.teleportTo(70, 70)");
  const d0 = Date.now();
  while (Date.now() - d0 < 20000) {
    const a = await evalJs(`(() => { const m=NOVA_FOX3.sub.monsters.find(mm=>mm.id===${spawn.id}); return m ? {engaged:!!m.engaged, aggro:!!m.aggro, alive:m.alive, gx:m.gx, gy:m.gy, perfNow: performance.now()} : null; })()`);
    samples.push({ wall: Date.now(), seg: "away", ...(a || {}) });
    if (sawEngaged && a && !a.engaged && !a.aggro) { tDis = Date.now(); break; }
    await sleep(100);
  }
  OUT.whistler.tDisWall = tDis;
  if (tDis) {
    const a0 = await evalJs(`(() => { const m=NOVA_FOX3.sub.monsters.find(mm=>mm.id===${spawn.id}); return {wx:m.gx*2+1, wz:m.gy*2+1}; })()`);
    await evalJs(`NOVA_FOX3.teleportTo(${Math.floor(a0.wx - 11)}, ${Math.floor(a0.wz)})`);
    OUT.whistler.returnAtWall = Date.now();
    const r0 = Date.now();
    while (Date.now() - r0 < 8000) {
      const a = await aim();
      samples.push({ wall: Date.now(), seg: "return", ...(a || {}) });
      await sleep(200);
    }
  }
  await send("Page.stopScreencast");
  OUT.whistler.samples = samples;
  OUT.whistler.sawEngaged = sawEngaged;
  OUT.whistler.frames = frames;
  OUT.whistler.sfxStats = await evalJs("NOVA_FOX3.sfxStats()");
  OUT.errors = ctx.consoleErrors;
  writeFileSync(join(here, "verify3-output.json"), JSON.stringify(OUT, null, 1));
  log("WHISTLER3 frames", frames.length, "engaged", sawEngaged, "tDis", tDis);
  log("DONE3");
} catch (e) {
  OUT.fatal = e.message;
  try { writeFileSync(join(here, "verify3-output.json"), JSON.stringify(OUT, null, 1)); } catch (e2) {}
  console.error("FATAL", e);
} finally { ctx.kill(); }
