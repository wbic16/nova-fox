// Probe73-B3 diagnostic: at the B2 spot, open a rift and watch exactly
// what drives battleOn / motif loss — nearest-monster distances included.
import { boot, sleep, startPlay, MUSIC, POS, openRiftViaPanel } from "./rig73.mjs";
const log = (...a) => console.log(...a);
const b = await boot({ port: 9629 });
const NEAR = `(() => { const st = NOVA_FOX3.state;
  const ms = NOVA_FOX3.sub.monsters.filter(m => m.alive && m.realmId === st.realm && m.kind !== "wisp")
    .map(m => { const px = m.gx*2+1, pz = m.gy*2+1; return { id: m.id, kind: m.kind, engaged: !!m.engaged, aggro: !!m.aggro, d: +Math.hypot(px - st.pos.x, pz - st.pos.z).toFixed(1) }; })
    .sort((a, c) => a.d - c.d);
  return ms.slice(0, 4); })()`;
try {
  await startPlay(b, log);
  await sleep(600);
  await b.evalJs("NOVA_FOX3.teleportTo(216, -120)");
  await sleep(700);
  log("diag spot pos:", JSON.stringify(await b.evalJs(POS)), "near:", JSON.stringify(await b.evalJs(NEAR)));
  const opened = await openRiftViaPanel(b, "ashfall", log);
  const t0 = Date.now();
  while (Date.now() - t0 < 16000) {
    const m = await b.evalJs(MUSIC);
    const near = await b.evalJs(NEAR);
    log(`diag t=${(((Date.now() - t0) / 1000)).toFixed(2)} state=${m.state} track=${m.trackId} motif=${JSON.stringify(m.motif)} battleOn=${m.battleOn} ins=${m.ins} near=${JSON.stringify(near)}`);
    await sleep(400);
  }
  log("diag portal:", JSON.stringify(await b.evalJs("NOVA_FOX3.portalState()")));
} catch (e) { log("B3 ERROR", e.message); }
b.close(); process.exit(0);
