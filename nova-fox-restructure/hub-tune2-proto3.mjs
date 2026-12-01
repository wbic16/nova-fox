import { Subspace } from "/home/wbic16/nf-tune2/builds/demo73/world.js";
for (const gy of [8, 16, 20, 24, 28]) {
  const s = new Subspace();
  s.getScroll("nova", 0, 0); s.getScroll("nova", 1, 0); s.getScroll("nova", 2, 0);
  s.monsters.length = 0;
  const m = s.spawnMonster("nova", 12, gy, "surface");
  s.tick({ realmId: "nova", bx: 25, bz: gy * 2 + 1 });
  s.strikeMonster(m);
  let fx = 42, brokeAt = -1, beyondAt9 = -1;
  for (let i = 1; i <= 12; i++) {
    fx += 2;
    s.tick({ realmId: "nova", bx: fx * 2 + 1, bz: gy * 2 + 1 });
    if (i === 9) beyondAt9 = m.beyondTicks;
    if (!m.engaged && brokeAt < 0) brokeAt = i;
  }
  console.log(`gy=${gy} beyond@9=${beyondAt9} brokeAt=${brokeAt} m=${m.gx},${m.gy} engaged=${m.engaged}`);
}
