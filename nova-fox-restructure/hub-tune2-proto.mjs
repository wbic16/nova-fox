import { Subspace, facingErrorRad, angleWrap, MONSTER_TURN_RAD_PER_TICK } from "/home/wbic16/nf-tune2/builds/demo73/world.js";
// Orbit prototype: fox orbits centre cell (30,30) at radius R cells,
// angular step = run tangential per tick (4.42 blocks = 2.21 cells) / radius-in-cells... 
// Spec geometry: sword range 5.2 blocks = 2.6 cells; orbit sweep 48.7 deg/tick.
for (const R of [2.6, 3, 4, 5.2]) {
  const s = new Subspace();
  s.getScroll("nova", 0, 0); s.getScroll("nova", 1, 0); s.getScroll("nova", 0, 1); s.getScroll("nova", 1, 1);
  s.monsters.length = 0;
  const m = s.spawnMonster("nova", 30, 30, "surface");
  m.engaged = true; m.heading = 0;
  const sweep = (48.7 * Math.PI / 180); // per spec at 5.2 blocks; for other R use v/r with v=2.21 cells/tick
  const sw = 2.21 / R;
  let prev = m.heading, maxDelta = 0, errs = [];
  for (let k = 1; k <= 12; k++) {
    const th = sw * k;
    const fx = 30 + R * Math.cos(th), fy = 30 + R * Math.sin(th);
    m.gx = 30; m.gy = 30; // held at centre: heading state is what is measured
    s.tick({ realmId: "nova", bx: fx * 2, bz: fy * 2 });
    const d = Math.abs(angleWrap(m.heading - prev)); prev = m.heading;
    if (d > maxDelta) maxDelta = d;
    errs.push(Math.round(facingErrorRad(m, Math.floor(fx), Math.floor(fy)) * 180 / Math.PI));
  }
  const t3 = errs.slice(2); // ticks 3..12 (index 2..11)
  console.log(`R=${R} sweep=${(sw*180/Math.PI).toFixed(1)} maxDelta=${(maxDelta*180/Math.PI).toFixed(1)} errs=${errs.join(",")} ticks3-12>45: ${t3.filter(e=>e>45).length}/10`);
}
