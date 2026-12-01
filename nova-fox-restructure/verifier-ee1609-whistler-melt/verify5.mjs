// EE1609 VERIFIER pass 5 — (a) warm-sand tint ramp via screencast (cold frame at
// teleport, cap ~480 ms later, same viewpoint); (b) Whistler blink phase-bin test:
// fox re-pinned to ~3 blocks every 150 ms, screencast clock calibrated against
// performance.now() in a single eval; (c) grin area pre-engagement vs engaged.
import { writeFileSync, mkdirSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import { launch, bootGame, sleep } from "./cdp-base.mjs";

const here = dirname(fileURLToPath(import.meta.url));
const framesDir = join(here, "frames5");
mkdirSync(framesDir, { recursive: true });
const gameDir = process.argv[2];
const OUT = { warm: {}, whistler: {} };
const log = (...a) => console.log(...a);
const ctx = await launch(9481, gameDir);
const { evalJs, key, send } = ctx;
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
  await evalJs("(() => { const b=[...document.querySelectorAll('button')].find(x=>x.textContent.includes('explore on my own')); if (b) b.click(); return !!b; })()");
  await sleep(700);
  await send("Page.startScreencast", { format: "jpeg", quality: 60, maxWidth: 800, maxHeight: 500, everyNthFrame: 1 });
  OUT.clock = await evalJs("(() => ({ wall: Date.now(), perf: performance.now() }))()");
  // ---- warm ramp ----
  const wMark = frames.length;
  OUT.warm.teleportWall = Date.now();
  await evalJs("NOVA_FOX3.teleportTo(12, 4)");
  await evalJs("(() => { const st=NOVA_FOX3.state; st.yaw=-Math.PI/2; st.pitch=-0.9; })()");
  OUT.warm.teleportPerf = await evalJs("performance.now()");
  await sleep(5000);
  await evalJs("(() => { const st=NOVA_FOX3.state; st.yaw=-Math.PI/2; st.pitch=-0.9; })()");
  OUT.warm.toastSeen = await evalJs("document.body.innerText.includes('warming under your paws')");
  OUT.warm.frameRange = [wMark, frames.length];
  // ---- cooling watch from (17,4) looking west ----
  OUT.warm.coolTeleportWall = Date.now();
  await evalJs("NOVA_FOX3.teleportTo(17, 4)");
  await evalJs("(() => { const st=NOVA_FOX3.state; st.yaw=Math.PI/2; st.pitch=-0.9; })()");
  await sleep(5000);
  OUT.warm.frameRangeCool = [OUT.warm.frameRange[1], frames.length];
  log("WARM5", JSON.stringify(OUT.warm), "clock", JSON.stringify(OUT.clock));

  // ---- whistler blink/grin ----
  await evalJs("NOVA_FOX3.teleportTo(8, 8)");
  await sleep(400);
  const spawn = await evalJs("(() => { const m=NOVA_FOX3.sub.spawnMonster('nova', 7, 4, 'flicker'); return {id:m.id, gx:m.gx, gy:m.gy}; })()");
  OUT.whistler.spawn = spawn;
  OUT.whistler.frameStart = frames.length;
  const samples = [];
  const c0 = Date.now();
  while (Date.now() - c0 < 42000) {
    const a = await evalJs(`(() => { const st=NOVA_FOX3.state; const m=NOVA_FOX3.sub.monsters.find(mm=>mm.id===${spawn.id});
      if (!m) return null; const wx=m.gx*2+1, wz=m.gy*2+1;
      // pin the fox 3.2 blocks west of the monster, face it
      NOVA_FOX3.teleportTo(Math.floor(wx-3.2), Math.floor(wz));
      const dx=wx-st.pos.x, dz=wz-st.pos.z; st.yaw=Math.atan2(-dx,-dz); st.pitch=-0.02;
      return { dist:+Math.hypot(dx,dz).toFixed(2), engaged:!!m.engaged, aggro:!!m.aggro, alive:m.alive, gx:m.gx, gy:m.gy, perf: performance.now(), foxHp: st.hp, intro: document.body.innerText.includes('THE GLIMMER') || document.body.innerText.includes('GLIMMER') }; })()`);
    samples.push({ wall: Date.now(), ...(a || {}) });
    await sleep(150);
  }
  await send("Page.stopScreencast");
  OUT.whistler.samples = samples;
  OUT.whistler.frames = frames;
  OUT.whistler.sfxStats = await evalJs("NOVA_FOX3.sfxStats()");
  OUT.errors = ctx.consoleErrors;
  writeFileSync(join(here, "verify5-output.json"), JSON.stringify(OUT, null, 1));
  log("WHISTLER5 frames", frames.length, "sfx", JSON.stringify(OUT.whistler.sfxStats));
  log("DONE5");
} catch (e) {
  OUT.fatal = e.message;
  try { writeFileSync(join(here, "verify5-output.json"), JSON.stringify(OUT, null, 1)); } catch (e2) {}
  console.error("FATAL", e);
} finally { ctx.kill(); }
