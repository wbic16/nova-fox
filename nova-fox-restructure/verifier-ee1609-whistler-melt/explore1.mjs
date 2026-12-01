// Exploration: boot, find sand in nova, spawn flicker, screenshots + audio log.
import { writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import { launch, bootGame, sleep } from "./cdp-base.mjs";
import { decodePng, regionAvg } from "./png.mjs";

const here = dirname(fileURLToPath(import.meta.url));
const gameDir = process.argv[2]; // builds/demo126 on hub
const ctx = await launch(9471, gameDir);
const { evalJs, waitFor, shot } = ctx;
try {
  const boot = await bootGame(ctx);
  console.log("BOOT", JSON.stringify(boot));
  console.log("pos", JSON.stringify(await evalJs("NOVA_FOX3.foxPos()")));
  console.log("bindings", JSON.stringify(await evalJs("NOVA_FOX3.bindings()")));
  // scan for sand in nova via the tree's own world.js pure functions against the live sub
  const scan = await evalJs(`(async () => {
    const W = await import('./world.js');
    const sub = NOVA_FOX3.sub; const out = [];
    for (let x=-40;x<80;x++) for (let z=-40;z<80;z++) {
      if (W.isSandBearingAt(sub,'nova',x,z)) out.push({x,z,h:W.heightAt('nova',x,z)});
      if (out.length>=400) break;
    }
    return {count: out.length, first: out.slice(0,20), warmTint: W.warmTintFor('nova'), mult1: W.thermalWarmMultiplier('nova',1), mult0: W.thermalWarmMultiplier('nova',0),
      whistleHz: [0,1,2,3,4].map(i=>W.whistleNoteHz(i)), gain0: W.whistleGainAt(0), gainFar: W.whistleGainAt(999)};
  })()`);
  console.log("SANDSCAN", JSON.stringify(scan));
  // spawn flicker experiment
  const sp = await evalJs(`(() => {
    const st = NOVA_FOX3.state; const fx = Math.floor(st.pos.x), fz = Math.floor(st.pos.z);
    const m = NOVA_FOX3.sub.spawnMonster('nova', fx+4, fz, 'flicker');
    return {id: m.id, gx: m.gx, gy: m.gy, hp: m.hp, fox:{x:st.pos.x,z:st.pos.z}};
  })()`);
  console.log("FLICKER", JSON.stringify(sp));
  await sleep(1500);
  console.log("monstersNear", JSON.stringify(await evalJs("NOVA_FOX3.monstersNear()")));
  console.log("sfxStats", JSON.stringify(await evalJs("NOVA_FOX3.sfxStats()")));
  const audio = await evalJs("window.__audioLog ? window.__audioLog.slice(-80) : null");
  console.log("AUDIOLOG", JSON.stringify(audio));
  // face the flicker and screenshot burst
  await evalJs(`(() => { const st=NOVA_FOX3.state; const m=NOVA_FOX3.sub.monsters.find(mm=>mm.id===${sp.id});
    const dx=(m.gx*2+1)-st.pos.x, dz=(m.gy*2+1)-st.pos.z; st.yaw=Math.atan2(-dx,-dz); st.pitch=0; return {dx,dz,yaw:st.yaw}; })()`);
  for (let i=0;i<4;i++){
    const png = await shot();
    const f = join(here, `explore-flicker-${i}.png`); writeFileSync(f, png);
    const img = decodePng(png);
    // eye-coloured pixels: high G,B, R notably lower or near-white-cyan (232,255,255)
    let cyan=0, white=0;
    for (let y=0;y<img.h;y++) for(let x=0;x<img.w;x++){ const k=(y*img.w+x)*4; const r=img.data[k],g=img.data[k+1],b=img.data[k+2];
      if (g>200&&b>200&&r>180) white++; if (b>180&&g>180&&b>=r&&r<200) cyan++; }
    console.log(`SHOT${i}`, img.w, img.h, "brightcyanwhite", white, "cyan", cyan, "centerAvg", JSON.stringify(regionAvg(img, 540,300,740,500)));
    await sleep(400);
  }
  console.log("monstersNear2", JSON.stringify(await evalJs("NOVA_FOX3.monstersNear()")));
  console.log("hp", await evalJs("NOVA_FOX3.state.hp"), "audioState", JSON.stringify(await evalJs("NOVA_FOX3.audioState()")));
  console.log("CONSOLE_ERRORS", JSON.stringify(ctx.consoleErrors.slice(0,5)));
} finally { ctx.kill(); }
