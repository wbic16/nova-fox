import { Subspace } from "/home/wbic16/nf-tune2/builds/demo73/world.js";
const s = new Subspace();
s.getScroll("nova", 0, 0); s.getScroll("nova", 1, 0); s.getScroll("nova", 2, 0);
s.monsters.length = 0;
const m = s.spawnMonster("nova", 12, 12, "surface");
s.tick({ realmId: "nova", bx: 25, bz: 25 });
console.log("engaged", m.engaged, "speed", s.monsterSpeed());
s.strikeMonster(m);
console.log("aggro", m.aggro, m.aggroTicks, "hp", m.hp);
let fx = 42;
for (let i = 0; i < 9; i++) {
  fx += 2;
  s.tick({ realmId: "nova", bx: fx * 2 + 1, bz: 25 });
  console.log(i + 1, "fox", fx, "m", m.gx, m.gy, "dist", fx - m.gx, "beyond", m.beyondTicks, "engaged", m.engaged, "aggro", m.aggro, "reengage", m.reengageTicks, "heading", m.heading);
}
