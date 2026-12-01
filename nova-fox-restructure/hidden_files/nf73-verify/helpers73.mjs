// Shared played-path helpers for the demo73 verifier probes.
import { sleep } from "./rig73.mjs";

// Aim expression: face the fox at monster id's current position
// (yaw + pitch from the live surface height at its column).
export const AIM = (id) => `(() => { const m = NOVA_FOX3.sub.monsters.find(x => x.id === ${id}); if (!m) return null;
  const st = NOVA_FOX3.state; const bx = m.gx*2+1, bz = m.gy*2+1;
  const dx = bx - st.pos.x, dz = bz - st.pos.z; const hd = Math.hypot(dx, dz);
  st.yaw = Math.atan2(-dx, -dz);
  const surfY = NOVA_FOX3.surfaceY(m.gx*2, m.gy*2);
  st.pitch = Math.max(-1.2, Math.min(1.2, Math.atan2((surfY + 0.95) - (st.pos.y + 1.62), Math.max(1, hd))));
  return { bx, bz, hd: +hd.toFixed(1), hp: m.hp, alive: m.alive }; })()`;

// Kill one monster by id with real F-key strikes, re-positioning and
// re-aiming between strikes. Returns true if it died.
export async function killMonster(b, id, log, maxMs = 30000) {
  const t0 = Date.now();
  while (Date.now() - t0 < maxMs) {
    const a = await b.evalJs(AIM(id));
    if (!a || !a.alive) return true;
    if (a.hd > 3) {
      await b.evalJs(`(() => { const m = NOVA_FOX3.sub.monsters.find(x => x.id === ${id}); if (m) NOVA_FOX3.teleportTo(m.gx*2+1, m.gy*2+3); return true; })()`);
      await sleep(220);
      await b.evalJs(AIM(id));
    }
    await b.key("f", "KeyF", 60);
    await sleep(170);
  }
  const a = await b.evalJs(AIM(id));
  return !a || !a.alive;
}

// Kill every alive non-wisp monster in the current realm within radius
// blocks of (cx,cz). Returns the list of killed monster ids.
export async function clearMonstersNear(b, cx, cz, radius, log, maxMs = 180000) {
  const killed = [];
  const t0 = Date.now();
  const LIST = `(() => { const st = NOVA_FOX3.state;
    return NOVA_FOX3.sub.monsters.filter(m => m.alive && m.realmId === st.realm && m.kind !== "wisp" && m.kind !== "guardian")
      .map(m => ({ id: m.id, kind: m.kind, hp: m.hp, bx: m.gx*2+1, bz: m.gy*2+1, d: Math.hypot(m.gx*2+1 - ${cx}, m.gy*2+1 - ${cz}) }))
      .filter(m => m.d <= ${radius}).sort((a, c) => a.d - c.d); })()`;
  while (Date.now() - t0 < maxMs) {
    const list = await b.evalJs(LIST);
    if (!list.length) break;
    const t = list[0];
    const dead = await killMonster(b, t.id, log);
    const fox = await b.evalJs("({ hp: NOVA_FOX3.state.hp, dead: NOVA_FOX3.state.dead })");
    if (log) log(`clear: monster ${t.id} (${t.kind}, hp was ${t.hp}) at (${t.bx},${t.bz}) dead=${dead} foxHp=${fox.hp} foxDead=${fox.dead}`);
    if (dead) killed.push(t.id); else break;
  }
  return killed;
}

// Nearest alive non-wisp monster distance (blocks) in the current realm.
export const NEAREST = `(() => { const st = NOVA_FOX3.state;
  let best = null;
  for (const m of NOVA_FOX3.sub.monsters) { if (!m.alive || m.realmId !== st.realm || m.kind === "wisp") continue;
    const d = Math.hypot(m.gx*2+1 - st.pos.x, m.gy*2+1 - st.pos.z);
    if (best === null || d < best) best = d; }
  return best === null ? null : +best.toFixed(1); })()`;
