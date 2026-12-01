// EE1609 VERIFIER pass 4 — warm-sand tint A/B/C from a FIXED viewpoint:
//  COLD: fox at (5,4), patch (12,4) in view, never warmed.
//  WARM: fox stands on the patch 2.5 s, returns to the same viewpoint, shot <=~1.2 s later.
//  COOLED: +4 s at the viewpoint (patch cells cool 0.05/120ms tick, inside forget radius 8).
import { writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import { launch, bootGame, sleep } from "./cdp-base.mjs";
import { decodePng, regionAvg } from "./png.mjs";

const here = dirname(fileURLToPath(import.meta.url));
const gameDir = process.argv[2];
const OUT = {};
const ctx = await launch(9479, gameDir);
const { evalJs, shot, key } = ctx;
const REGS = { patch: [400, 250, 560, 340], patchL: [330, 250, 400, 340], groundNear: [320, 380, 480, 480], sky: [100, 60, 300, 140] };
async function snap(name) {
  const png = await shot();
  writeFileSync(join(here, name), png);
  const img = decodePng(png);
  const res = {};
  for (const [k, r] of Object.entries(REGS)) res[k] = regionAvg(img, r[0], r[1], r[2], r[3]);
  return res;
}
try {
  OUT.boot = await bootGame(ctx, 800, 500);
  await key("w", "KeyW", 60);
  await sleep(300);
  await evalJs("(() => { const b=[...document.querySelectorAll('button')].find(x=>x.textContent.includes('explore on my own')); if (b) b.click(); return !!b; })()");
  await sleep(700);
  const aimView = "(() => { const st=NOVA_FOX3.state; st.yaw=-Math.PI/2; st.pitch=-0.38; })()";
  await evalJs("NOVA_FOX3.teleportTo(5, 4)");
  await sleep(1200);
  await evalJs(aimView);
  await sleep(300);
  OUT.cold = await snap("warm4-cold.png");
  OUT.coldFox = await evalJs("NOVA_FOX3.foxPos()");
  // warm the patch
  const tW = Date.now();
  await evalJs("NOVA_FOX3.teleportTo(12, 4)");
  await sleep(2500);
  OUT.toastSeen = await evalJs("document.body.innerText.includes('warming under your paws')");
  await evalJs("NOVA_FOX3.teleportTo(5, 4)");
  await evalJs(aimView);
  OUT.warmDelayMs = Date.now() - tW;
  OUT.warm = await snap("warm4-warm.png");
  // cooled
  await sleep(4000);
  await evalJs(aimView);
  OUT.cooled = await snap("warm4-cooled.png");
  OUT.errors = ctx.consoleErrors;
  writeFileSync(join(here, "verify4-output.json"), JSON.stringify(OUT, null, 1));
  console.log("WARM4", JSON.stringify(OUT));
} catch (e) {
  OUT.fatal = e.message;
  try { writeFileSync(join(here, "verify4-output.json"), JSON.stringify(OUT, null, 1)); } catch (e2) {}
  console.error("FATAL", e);
} finally { ctx.kill(); }
